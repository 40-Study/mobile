import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show ValueChanged, immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';

export '../common/teacher_load_state.dart';

@immutable
class TeacherAssignmentTodoState extends Equatable {
  const TeacherAssignmentTodoState({
    this.load = const TeacherLoadState(),
    this.scope = TeacherTodoScope.me,
    this.orgAllowed,
    this.busy = false,
  });

  final TeacherLoadState<TeacherAssignmentTodo> load;
  final TeacherTodoScope scope;

  /// null = chưa hỏi; chỉ true khi BE trả 200 cho scope=org (chủ tổ chức).
  final bool? orgAllowed;

  /// Đang chạy một việc nhanh (gia hạn, chốt, nhắc, chấm lại).
  final bool busy;

  TeacherAssignmentTodoState copyWith({
    TeacherLoadState<TeacherAssignmentTodo>? load,
    TeacherTodoScope? scope,
    bool? Function()? orgAllowed,
    bool? busy,
  }) => TeacherAssignmentTodoState(
    load: load ?? this.load,
    scope: scope ?? this.scope,
    orgAllowed: orgAllowed == null ? this.orgAllowed : orgAllowed(),
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [load, scope, orgAllowed, busy];
}

/// Việc bài tập: tải theo phạm vi (Của tôi / Cả tổ chức), việc nhanh chống
/// bấm trùng; xong (kể cả lỗi "đã xử lý") thì tải lại. Mỗi lần tải scope me
/// báo [onCounts] để badge menu/Hôm nay khớp ngay.
class TeacherAssignmentTodoCubit extends Cubit<TeacherAssignmentTodoState> {
  TeacherAssignmentTodoCubit({
    required TeacherAssignmentTodoRepository todo,
    this.organizationId,
    this.onCounts,
  }) : _repo = todo,
       super(const TeacherAssignmentTodoState());

  final TeacherAssignmentTodoRepository _repo;

  /// Tổ chức đang chọn; null = cá nhân (không hỏi scope=org).
  final String? organizationId;
  final ValueChanged<TeacherTodoCount>? onCounts;
  int _seq = 0;

  Future<void> load() => _load(keepData: false);

  Future<void> refresh() => _load(keepData: true);

  /// Đổi phạm vi rồi tải lại (giữ danh sách cũ trong lúc tải).
  Future<void> setScope(TeacherTodoScope scope) {
    if (isClosed) return Future.value();
    emit(state.copyWith(scope: scope));

    return refresh();
  }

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
    final result = await _fetch();
    if (isClosed || seq != _seq) return;
    emit(
      state.copyWith(
        load: result.when(
          success: (data) => TeacherLoadState(
            status: TeacherLoadStatus.success,
            data: data,
            hasData: true,
          ),
          failure: (failure) => state.load.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => failure,
          ),
        ),
      ),
    );
  }

  Future<ApiResult<TeacherAssignmentTodo>> _fetch() async {
    var allowed = state.orgAllowed;
    if (allowed == null) {
      // BE trả 403 cho người không phải chủ → ẩn "Cả tổ chức"
      allowed =
          organizationId != null &&
          ((await _repo.todoCount(
                scope: TeacherTodoScope.org,
              )).valueOrNull?.orgBadgeCount !=
              null);
      if (isClosed) return const Result.failure(UnknownFailure());
      emit(state.copyWith(orgAllowed: () => allowed));
    }
    if (allowed != true && state.scope != TeacherTodoScope.me) {
      emit(state.copyWith(scope: TeacherTodoScope.me));
    }
    final scope = state.scope;
    final result = await _repo.todo(scope: scope);
    if (isClosed) return result;
    final failure = result.errorOrNull;
    // Mất quyền chủ tổ chức giữa chừng → quay về "Của tôi"
    if (scope == TeacherTodoScope.org &&
        failure is ServerFailure &&
        failure.statusCode == 403) {
      emit(state.copyWith(orgAllowed: () => false, scope: TeacherTodoScope.me));
      final mine = await _repo.todo();
      final counts = mine.valueOrNull?.counts;
      if (counts != null) onCounts?.call(counts);

      return mine;
    }
    final todo = result.valueOrNull;
    if (todo != null && todo.scope == TeacherTodoScope.me) {
      onCounts?.call(todo.counts);
    }

    return result;
  }

  /// Chạy việc nhanh; đang có việc khác thì bỏ qua (null). Xong thì tải lại
  /// cả khi lỗi (lỗi kiểu "đã xử lý" nghĩa là dữ liệu đã cũ).
  Future<ApiResult<R>?> _run<R>(Future<ApiResult<R>> Function() action) async {
    if (isClosed || state.busy) return null;
    emit(state.copyWith(busy: true));
    final result = await action();
    if (isClosed) return result;
    emit(state.copyWith(busy: false));
    unawaited(refresh());

    return result;
  }

  Future<ApiResult<void>?> decideExtension(
    String requestId, {
    required bool approve,
    String? note,
  }) => _run(
    () => _repo.decideExtension(requestId, approve: approve, note: note),
  );

  /// Xem trước chốt điểm (dry_run) cho sheet; không khoá màn.
  Future<ApiResult<TeacherFinalizeResult>> previewFinalize(
    String assignmentId,
    TeacherFinalizeMode mode,
  ) => _repo.finalizeGrades(assignmentId, mode: mode, dryRun: true);

  /// Chốt theo danh sách đã xem trước; BE nhận tối đa 500 id, vượt thì để BE
  /// tự chọn theo chế độ.
  Future<ApiResult<TeacherFinalizeResult>?> finalize(
    String assignmentId, {
    required TeacherFinalizeMode mode,
    required List<String> studentIds,
  }) => _run(
    () => _repo.finalizeGrades(
      assignmentId,
      mode: mode,
      dryRun: false,
      studentIds: studentIds.length <= 500 ? studentIds : null,
    ),
  );

  Future<ApiResult<({int reminded, int skipped})>?> remind(
    String assignmentId,
  ) => _run(() => _repo.remind(assignmentId));

  Future<ApiResult<({int marked, bool started, int finalizedGrades})>?> regrade(
    String assignmentId,
  ) => _run(() => _repo.regrade(assignmentId));
}
