import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/search/parent_search_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/data/search_history_storage.dart';

export 'parent_search_state.dart';

/// Tìm lớp / bài tập / khoá gợi ý / đơn học phí của các con đã liên kết.
///
/// Backend không có API tìm kiếm phạm vi phụ huynh → tải dữ liệu các con một
/// lần (lần gõ đầu) rồi lọc phía client. Gõ phím debounce 300ms; kết quả cũ
/// bị bỏ nếu query đã đổi (stale-check theo `_seq`).
class ParentSearchCubit extends Cubit<ParentSearchState> {
  ParentSearchCubit({
    required ParentLearningRepository learning,
    required ParentPaymentRepository payment,
    required List<FamilyScopeChild> children,
    String? userId,
    SearchHistoryStorage? history,
    this.debounce = const Duration(milliseconds: 300),
  }) : _learning = learning,
       _payment = payment,
       _children = List.unmodifiable(children),
       _userId = userId,
       _history = history ?? SearchHistoryStorage(),
       super(const ParentSearchState());

  final ParentLearningRepository _learning;
  final ParentPaymentRepository _payment;
  final List<FamilyScopeChild> _children;
  final String? _userId;
  final SearchHistoryStorage _history;
  final Duration debounce;

  Timer? _debounceTimer;
  int _seq = 0;
  Future<_SearchIndex>? _index;

  /// Nạp "Gần đây" của đúng tài khoản.
  Future<void> started() async {
    final saved = await _history.load(_userId);
    if (isClosed) return;
    emit(state.copyWith(recent: saved.valueOrNull ?? const []));
  }

  /// Gõ phím: debounce rồi tìm.
  void queryChanged(String query) {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) {
      _seq++;
      emit(
        state.copyWith(
          status: ParentSearchStatus.initial,
          query: '',
          hits: const [],
          partial: false,
          failure: () => null,
        ),
      );
      return;
    }
    _debounceTimer = Timer(debounce, () => _search(query));
  }

  /// Enter / chạm dòng gần đây: tìm ngay và lưu vào gần đây.
  Future<void> submitted(String query) async {
    _debounceTimer?.cancel();
    if (query.trim().isEmpty) return;
    await Future.wait([_search(query), _remember(query)]);
  }

  /// Mở một kết quả → lưu query đang tìm vào gần đây.
  Future<void> resultOpened() => _remember(state.query);

  void filterChanged(ParentSearchKind? filter) =>
      emit(state.copyWith(filter: () => filter));

  Future<void> retried() async {
    if (state.query.isEmpty) return;
    await _search(state.query);
  }

  Future<void> recentCleared() async {
    emit(state.copyWith(recent: const []));
    await _history.save(_userId, const []);
  }

  Future<void> _remember(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final next = [
      q,
      ...state.recent.where((r) => r.toLowerCase() != q.toLowerCase()),
    ].take(SearchHistoryStorage.maxItems).toList();
    if (isClosed) return;
    emit(state.copyWith(recent: next));
    await _history.save(_userId, next);
  }

  Future<void> _search(String raw) async {
    final query = raw.trim();
    final seq = ++_seq;
    emit(
      state.copyWith(
        status: ParentSearchStatus.loading,
        query: query,
        failure: () => null,
      ),
    );
    final index = await (_index ??= _loadIndex());
    // Query đã đổi trong lúc chờ → bỏ kết quả cũ
    if (isClosed || seq != _seq) return;
    if (index.failure != null) {
      _index = null; // cho phép Thử lại tải lại
      emit(
        state.copyWith(
          status: ParentSearchStatus.failure,
          hits: const [],
          failure: () => index.failure,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: ParentSearchStatus.success,
        hits: index.match(query),
        partial: index.partial,
      ),
    );
  }

  // Tải song song mọi nguồn; nguồn lỗi chỉ đánh dấu partial
  Future<_SearchIndex> _loadIndex() async {
    if (_children.isEmpty) return const _SearchIndex([]);
    final failures = <Failure>[];
    final hits = <ParentSearchHit>[];

    Future<void> guard(Future<void> Function() load) async {
      try {
        await load();
      } on Failure catch (f) {
        failures.add(f);
      } catch (_) {
        failures.add(const UnknownFailure());
      }
    }

    final classHits = <ParentSearchHit>[];
    final homeworkHits = <String, List<ParentSearchHit>>{};
    final courseHits = <String, List<ParentSearchCourseHit>>{};
    final orderHits = <String, List<ParentSearchHit>>{};
    var sources = 1;

    final tasks = <Future<void>>[
      guard(() async {
        final hubs = await _learning.getAllLearningHubData();
        for (final child in _children) {
          for (final c
              in hubs[child.id]?.classes ?? const <ParentChildClassSummary>[]) {
            if (c.id.isEmpty) continue;
            classHits.add(
              ParentSearchClassHit(c, childId: child.id, childName: child.name),
            );
          }
        }
      }),
    ];
    for (final child in _children) {
      sources += 3;
      tasks
        ..add(
          guard(() async {
            final list = await _learning.getHomeworkList(child.id);
            homeworkHits[child.id] = [
              for (final h in list.items)
                ParentSearchHomeworkHit(
                  h,
                  childId: child.id,
                  childName: child.name,
                ),
            ];
          }),
        )
        ..add(
          guard(() async {
            final list = await _learning.getRecommendedCourses(child.id);
            courseHits[child.id] = [
              for (final c in list)
                ParentSearchCourseHit(
                  c,
                  childId: child.id,
                  childName: child.name,
                ),
            ];
          }),
        )
        ..add(
          guard(() async {
            final result = await _payment.getChildOrders(
              child.id,
              childName: child.name,
            );
            final page = result.valueOrNull;
            if (page == null) {
              failures.add(result.errorOrNull ?? const UnknownFailure());
              return;
            }
            orderHits[child.id] = [
              for (final o in page.orders)
                ParentSearchOrderHit(
                  o,
                  childId: child.id,
                  childName: child.name,
                ),
            ];
          }),
        );
    }
    await Future.wait(tasks);

    if (failures.length >= sources) return _SearchIndex([], failures.first);
    // Giữ thứ tự con như dòng chọn con; khoá trùng giữa các con chỉ giữ 1
    final seenCourses = <String>{};
    hits
      ..addAll(classHits)
      ..addAll([for (final c in _children) ...?homeworkHits[c.id]])
      ..addAll([
        for (final c in _children)
          for (final h in courseHits[c.id] ?? const <ParentSearchCourseHit>[])
            if (seenCourses.add(h.id)) h,
      ])
      ..addAll([for (final c in _children) ...?orderHits[c.id]]);
    return _SearchIndex(hits, null, failures.isNotEmpty);
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}

class _SearchIndex {
  const _SearchIndex(this.hits, [this.failure, this.partial = false]);

  final List<ParentSearchHit> hits;
  final Failure? failure;
  final bool partial;

  List<ParentSearchHit> match(String query) {
    final q = foldVietnamese(query);
    if (q.isEmpty) return const [];
    return [
      for (final h in hits)
        if (_fields(h).any((f) => f != null && foldVietnamese(f).contains(q)))
          h,
    ];
  }

  static List<String?> _fields(ParentSearchHit h) => switch (h) {
    ParentSearchClassHit(:final item) => [item.name, item.teacherName],
    ParentSearchHomeworkHit(:final item) => [item.title, item.subjectName],
    ParentSearchCourseHit(:final item) => [item.title, item.teacherName],
    ParentSearchOrderHit(:final order) => [
      order.orderNumber,
      order.courseTitle,
      order.className,
    ],
  };
}

const _accents = {
  'a': 'àáạảãâầấậẩẫăằắặẳẵ',
  'e': 'èéẹẻẽêềếệểễ',
  'i': 'ìíịỉĩ',
  'o': 'òóọỏõôồốộổỗơờớợởỡ',
  'u': 'ùúụủũưừứựửữ',
  'y': 'ỳýỵỷỹ',
  'd': 'đ',
};

final _foldMap = {
  for (final e in _accents.entries)
    for (final ch in e.value.split('')) ch: e.key,
};

/// Bỏ dấu + lowercase + gộp khoảng trắng để "toan 9a" khớp "Toán 9A".
String foldVietnamese(String input) {
  final buffer = StringBuffer();
  for (final ch in input.toLowerCase().trim().split('')) {
    buffer.write(_foldMap[ch] ?? ch);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
