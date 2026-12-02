import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';

class ParentHomeBloc extends Bloc<ParentHomeEvent, ParentHomeState> {
  ParentHomeBloc(this._repository) : super(const ParentHomeInitial()) {
    on<ParentHomeStarted>(_onStarted);
    on<ParentHomeChildSelected>(_onChildSelected);
    on<ParentHomeRefreshed>(_onRefreshed);
    on<ParentHomeChildrenChanged>(_onChildrenChanged);
    on<ParentHomeSectionRetried>(_onSectionRetried);
  }

  final ParentHomeRepository _repository;
  String? _selectedChildId;
  // Phiên tải theo con đang chọn; response của phiên cũ bị bỏ
  int _loadSeq = 0;

  Future<void> _onStarted(
    ParentHomeStarted event,
    Emitter<ParentHomeState> emit,
  ) async {
    await _initializeDashboard(emit);
  }

  Future<void> _onChildSelected(
    ParentHomeChildSelected event,
    Emitter<ParentHomeState> emit,
  ) async {
    _selectedChildId = event.childId;
    final currentState = state;
    if (currentState is ParentHomeSuccess) {
      final seq = ++_loadSeq;
      emit(
        currentState.copyWith(
          selectedChildId: _selectedChildId,
          clearSelectedChild: _selectedChildId == null,
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
        ),
      );
      await _loadSectionsIndependently(emit, seq);
    } else {
      await _initializeDashboard(emit);
    }
  }

  Future<void> _onRefreshed(
    ParentHomeRefreshed event,
    Emitter<ParentHomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is ParentHomeSuccess) {
      final seq = ++_loadSeq;
      emit(
        currentState.copyWith(
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
        ),
      );
      // Kéo làm mới cũng sync list con (vd. con vừa accept trên web)
      try {
        final children = await _repository.getChildren();
        if (seq != _loadSeq) return;
        _resolveSelectedChild(children);
        final current = state;
        if (current is ParentHomeSuccess) {
          emit(
            current.copyWith(
              children: children,
              selectedChildId: _selectedChildId,
              clearSelectedChild: _selectedChildId == null,
              clearChildrenSyncFailure: true,
            ),
          );
        }
      } catch (e) {
        if (seq != _loadSeq) return;
        // Lỗi list con: giữ list cũ nhưng lưu Failure để UI báo + retry
        final current = state;
        if (current is ParentHomeSuccess) {
          emit(
            current.copyWith(
              childrenSyncFailure: e is Failure ? e : const UnknownFailure(),
            ),
          );
        }
      }
      if (seq != _loadSeq) return;
      await _loadSectionsIndependently(emit, seq);
    } else {
      await _initializeDashboard(emit);
    }
  }

  Future<void> _onChildrenChanged(
    ParentHomeChildrenChanged event,
    Emitter<ParentHomeState> emit,
  ) async {
    // Chưa Started thì để Started tự load, tránh gọi API thừa
    if (state is ParentHomeInitial) return;
    await _initializeDashboard(emit);
  }

  Future<void> _onSectionRetried(
    ParentHomeSectionRetried event,
    Emitter<ParentHomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ParentHomeSuccess) return;
    // Retry thuộc phiên hiện tại, không mở phiên mới
    final seq = _loadSeq;

    switch (event.section) {
      case ParentHomeSection.alerts:
        emit(
          currentState.copyWith(
            alertsStatus: HomeSectionStatus.loading,
            alertsErrorMessage: null,
          ),
        );
        await _fetchAlerts(emit, seq);
      case ParentHomeSection.schedules:
        emit(
          currentState.copyWith(
            schedulesStatus: HomeSectionStatus.loading,
            schedulesErrorMessage: null,
          ),
        );
        await _fetchSchedules(emit, seq);
      case ParentHomeSection.analytics:
        emit(
          currentState.copyWith(
            analyticsStatus: HomeSectionStatus.loading,
            analyticsErrorMessage: null,
          ),
        );
        await _fetchAnalytics(emit, seq);
    }
  }

  Future<void> _initializeDashboard(Emitter<ParentHomeState> emit) async {
    final seq = ++_loadSeq;
    // Phiên mới (login/đổi con) => bỏ list con cũ trong repo
    _repository.clearCachedChildren();
    emit(const ParentHomeLoading());
    try {
      final children = await _repository.getChildren();
      if (seq != _loadSeq) return;
      _resolveSelectedChild(children);
      emit(
        ParentHomeSuccess(
          children: children,
          selectedChildId: _selectedChildId,
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
        ),
      );
      await _loadSectionsIndependently(emit, seq);
    } catch (e) {
      if (seq != _loadSeq) return;
      emit(ParentHomeFailure(_formatErrorMessage(e)));
    }
  }

  // Con đang chọn đã bị gỡ → fallback con đầu tiên (hoặc null nếu hết con)
  void _resolveSelectedChild(List<FamilyScopeChild> children) {
    if (_selectedChildId != null &&
        !children.any((c) => c.id == _selectedChildId)) {
      _selectedChildId = children.firstOrNull?.id;
    }
  }

  Future<void> _loadSectionsIndependently(
    Emitter<ParentHomeState> emit,
    int seq,
  ) async {
    // Tải song song cả 3 khối, lỗi ở khối nào xử lý riêng ở khối đó
    await Future.wait([
      _fetchAlerts(emit, seq),
      _fetchSchedules(emit, seq),
      _fetchAnalytics(emit, seq),
    ]);
  }

  Future<void> _fetchAlerts(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final alerts = await _loadAlerts();
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            alerts: alerts,
            alertsStatus: HomeSectionStatus.success,
            alertsErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            alertsStatus: HomeSectionStatus.failure,
            alertsErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  // "Cả nhà": gộp cảnh báo từng con; chỉ báo lỗi khi mọi con đều lỗi
  Future<List<ParentAlertItem>> _loadAlerts() async {
    final current = state;
    final children = current is ParentHomeSuccess
        ? current.children
        : const <FamilyScopeChild>[];
    if (_selectedChildId != null || children.length < 2) {
      return _repository.getAlerts(
        childId: _selectedChildId ?? children.firstOrNull?.id,
      );
    }
    (Object, StackTrace)? firstError;
    var failures = 0;
    final lists = await Future.wait(
      children.map((c) async {
        try {
          return await _repository.getAlerts(childId: c.id);
        } catch (e, st) {
          firstError ??= (e, st);
          failures++;
          return const <ParentAlertItem>[];
        }
      }),
    );
    final error = firstError;
    if (error != null && failures == children.length) {
      Error.throwWithStackTrace(error.$1, error.$2);
    }
    return [
      for (var i = 0; i < children.length; i++)
        for (final a in lists[i])
          // Gắn childId để UI ghi tên con trước dòng
          a.childId != null
              ? a
              : ParentAlertItem(
                  tier: a.tier,
                  type: a.type,
                  childId: children[i].id,
                  targetId: a.targetId,
                  childName: a.childName,
                  subjectName: a.subjectName,
                  detail: a.detail,
                  metaText: a.metaText,
                  tagLabel: a.tagLabel,
                  timestamp: a.timestamp,
                  partialNotice: a.partialNotice,
                  overdueNotice: a.overdueNotice,
                ),
    ];
  }

  Future<void> _fetchSchedules(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final schedules = await _repository.getSchedules(
        childId: _selectedChildId,
      );
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            schedules: schedules,
            schedulesStatus: HomeSectionStatus.success,
            schedulesErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            schedulesStatus: HomeSectionStatus.failure,
            schedulesErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  Future<void> _fetchAnalytics(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final analyticsList = await _repository.getAnalyticsList(
        childId: _selectedChildId,
      );
      final singleAnalytics = analyticsList.firstOrNull;
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            analytics: singleAnalytics,
            analyticsList: analyticsList,
            analyticsStatus: HomeSectionStatus.success,
            analyticsErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            analyticsStatus: HomeSectionStatus.failure,
            analyticsErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  // Map lỗi sang loại, câu hiển thị do UI dịch qua l10n
  ParentLoadError _formatErrorMessage(Object error) =>
      ParentLoadError.from(error);
}
