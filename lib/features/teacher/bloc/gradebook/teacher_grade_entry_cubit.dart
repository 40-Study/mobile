import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/grade_rules.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';

export '../common/teacher_load_state.dart';

/// Mã BE khi sổ đã chốt: mọi sửa điểm/cột trả 409.
const teacherGradesFinalizedCode = 'GRADES_FINALIZED';

/// Dữ liệu màn nhập điểm một cột.
class TeacherGradeEntryData {
  const TeacherGradeEntryData({
    required this.students,
    required this.column,
    this.locked = false,
    this.drafts = const {},
  });

  /// Học sinh của sổ (đủ sĩ số, kể cả đã rời lớp).
  final List<Map<String, dynamic>> students;

  /// Cột mới nhất từ BE (giữ cột cũ nếu BE không còn trả cột này).
  final Map<String, dynamic> column;

  /// BE is_finalized: khoá nhập.
  final bool locked;

  /// Nháp chưa lưu cần giữ lại sau lần lưu dở (studentId → text).
  final Map<String, String> drafts;
}

/// Lỗi lưu cần khoá nút lưu: [partial] = bulk đã ghi nhưng PUT lỗi (đã tải
/// lại); [uncertain] = không rõ lô đã ghi chưa (mạng/5xx).
enum TeacherGradeSaveIssue { partial, uncertain }

enum TeacherGradeSaveOutcome { skipped, saved, partial, uncertain, failed }

@immutable
class TeacherGradeEntryState extends Equatable {
  const TeacherGradeEntryState({
    this.load = const TeacherLoadState(),
    this.saving = false,
    this.uncertain = false,
    this.issue,
    this.failure,
    this.lockedByServer = false,
  });

  final TeacherLoadState<TeacherGradeEntryData> load;
  final bool saving;

  /// Khoá lưu tới khi tải lại xong (tránh insert lần 2).
  final bool uncertain;
  final TeacherGradeSaveIssue? issue;

  /// Lỗi lưu thường (hiện câu theo mã BE).
  final Failure? failure;

  /// Lưu bị BE từ chối vì sổ đã chốt → khoá ngay, không chờ tải lại.
  final bool lockedByServer;

  bool get locked => lockedByServer || (load.data?.locked ?? false);

  TeacherGradeEntryState copyWith({
    TeacherLoadState<TeacherGradeEntryData>? load,
    bool? saving,
    bool? uncertain,
    TeacherGradeSaveIssue? Function()? issue,
    Failure? Function()? failure,
    bool? lockedByServer,
  }) => TeacherGradeEntryState(
    load: load ?? this.load,
    saving: saving ?? this.saving,
    uncertain: uncertain ?? this.uncertain,
    issue: issue == null ? this.issue : issue(),
    failure: failure == null ? this.failure : failure(),
    lockedByServer: lockedByServer ?? this.lockedByServer,
  );

  @override
  List<Object?> get props => [
    load,
    saving,
    uncertain,
    issue,
    failure,
    lockedByServer,
  ];
}

/// Nhập điểm cả lớp cho một cột: điểm mới gửi một lô (bulk), điểm đã có
/// gửi PUT từng dòng. Lưu xong / lưu dở thì tải lại sổ.
class TeacherGradeEntryCubit extends Cubit<TeacherGradeEntryState> {
  TeacherGradeEntryCubit({
    required TeacherGradebookRepository gradebook,
    required this.classId,
    required Map<String, dynamic> column,
  }) : _repo = gradebook,
       _column = column,
       super(const TeacherGradeEntryState());

  final TeacherGradebookRepository _repo;
  final String classId;
  Map<String, dynamic> _column;
  Map<String, String> _pendingDrafts = const {};
  int _seq = 0;

  /// Cột đang nhập (cập nhật theo BE sau mỗi lần tải).
  Map<String, dynamic> get column => _column;

  Future<void> load() => _load(keepData: false);

  /// Tải lại giữ dữ liệu; cũng là nút Thử lại sau lỗi "không rõ đã lưu".
  Future<void> refresh() => _load(keepData: true);

  Future<void> _load({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.load.hasData;
    emit(
      state.copyWith(
        load: TeacherLoadState(
          status: TeacherLoadStatus.loading,
          data: keep ? state.load.data : null,
          hasData: keep,
        ),
      ),
    );
    // Ghép sĩ số lớp: học sinh chưa có điểm vẫn có ô nhập
    final result = await _repo.gradebook(classId);
    if (isClosed || seq != _seq) return;
    final book = result.valueOrNull;
    if (book == null) {
      emit(
        state.copyWith(
          load: state.load.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => result.errorOrNull,
          ),
        ),
      );
      return;
    }
    final match = book.columns
        .where((c) => c['id'] == _column['id'])
        .firstOrNull;
    if (match != null) _column = match;
    final data = TeacherGradeEntryData(
      students: book.students,
      column: _column,
      locked: book.locked,
      drafts: _pendingDrafts,
    );
    _pendingDrafts = const {};
    // Tải lại xong: sổ là nguồn đúng → mở khoá lưu, bỏ cờ khoá tạm và câu
    // "không rõ đã lưu" (câu lưu dở vẫn giữ để GV biết phải kiểm lại)
    emit(
      state.copyWith(
        load: TeacherLoadState(
          status: TeacherLoadStatus.success,
          data: data,
          hasData: true,
        ),
        uncertain: false,
        lockedByServer: false,
        issue: state.issue == TeacherGradeSaveIssue.uncertain
            ? () => null
            : null,
      ),
    );
  }

  /// [fresh] = điểm mới (studentId → text), [edited] = điểm sửa (gradeId →
  /// text), [drafts] = text mọi dòng để giữ lại nếu lưu dở. Đang lưu, đang
  /// khoá hoặc không có gì đổi thì bỏ qua.
  Future<TeacherGradeSaveOutcome> save({
    required Map<String, String> fresh,
    required Map<String, String> edited,
    Map<String, String> drafts = const {},
  }) async {
    if (isClosed ||
        state.saving ||
        state.uncertain ||
        state.locked ||
        !state.load.hasData ||
        // Đang tải lại: dòng mới chưa có grade id → chặn để không bulk 2 lần
        state.load.isLoading ||
        (fresh.isEmpty && edited.isEmpty)) {
      return TeacherGradeSaveOutcome.skipped;
    }
    emit(state.copyWith(saving: true, issue: () => null, failure: () => null));
    var inserted = false;
    final values = teacherDraftGrades(fresh, _column);
    if (values.isNotEmpty) {
      final failure = (await _repo.insertGrades(classId, values)).errorOrNull;
      if (failure != null) return _failed(failure, inserted, drafts);
      inserted = true;
    }
    for (final entry in edited.entries) {
      final failure = (await _repo.updateGrade(
        entry.key,
        num.parse(entry.value),
      )).errorOrNull;
      if (failure != null) return _failed(failure, inserted, drafts);
    }
    // Giữ saving tới khi tải lại xong: dòng vừa ghi mới có grade id (PUT)
    await refresh();
    if (!isClosed) emit(state.copyWith(saving: false));

    return TeacherGradeSaveOutcome.saved;
  }

  TeacherGradeSaveOutcome _failed(
    Failure failure,
    bool inserted,
    Map<String, String> drafts,
  ) {
    if (isClosed) return TeacherGradeSaveOutcome.failed;
    if (inserted) {
      // Bulk đã ghi, PUT lỗi → tải lại để không insert lần 2, giữ nháp
      _pendingDrafts = drafts;
      emit(
        state.copyWith(
          saving: false,
          uncertain: true,
          issue: () => TeacherGradeSaveIssue.partial,
        ),
      );
      unawaited(refresh());
      return TeacherGradeSaveOutcome.partial;
    }
    if (_unknown(failure)) {
      // Không rõ lô đã ghi chưa → khoá lưu tới khi GV bấm tải lại; nháp được
      // giữ qua lần tải lại đó
      _pendingDrafts = drafts;
      emit(
        state.copyWith(
          saving: false,
          uncertain: true,
          issue: () => TeacherGradeSaveIssue.uncertain,
        ),
      );
      return TeacherGradeSaveOutcome.uncertain;
    }
    emit(
      state.copyWith(
        saving: false,
        failure: () => failure,
        lockedByServer:
            state.lockedByServer || failure.code == teacherGradesFinalizedCode,
      ),
    );
    return TeacherGradeSaveOutcome.failed;
  }

  // Không có response hoặc 5xx: không biết BE đã ghi chưa
  static bool _unknown(Failure failure) => switch (failure) {
    NetworkFailure() => true,
    ServerFailure(:final statusCode) => statusCode == null || statusCode >= 500,
    _ => false,
  };
}
