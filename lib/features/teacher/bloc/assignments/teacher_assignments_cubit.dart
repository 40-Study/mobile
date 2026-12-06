import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';

export '../common/teacher_load_state.dart';

@immutable
class TeacherAssignmentsState extends Equatable {
  const TeacherAssignmentsState({
    this.load = const TeacherLoadState(),
    this.todoBadge = 0,
  });

  final TeacherLoadState<TeacherAssignmentsOverview> load;

  /// Số việc bài tập (badge_count) trên nút "Việc bài tập".
  final int todoBadge;

  TeacherAssignmentsState copyWith({
    TeacherLoadState<TeacherAssignmentsOverview>? load,
    int? todoBadge,
  }) => TeacherAssignmentsState(
    load: load ?? this.load,
    todoBadge: todoBadge ?? this.todoBadge,
  );

  @override
  List<Object?> get props => [load, todoBadge];
}

/// Bài tập mọi lớp (☰ › Bài tập) + badge "Việc bài tập".
class TeacherAssignmentsCubit extends Cubit<TeacherAssignmentsState> {
  TeacherAssignmentsCubit({
    required TeacherAssignmentRepository assignments,
    this.organizationId,
    int todoBadge = 0,
  }) : _repo = assignments,
       super(TeacherAssignmentsState(todoBadge: todoBadge));

  final TeacherAssignmentRepository _repo;
  final String? organizationId;
  int _seq = 0;

  Future<void> load() => _load(keepData: false);

  /// Tải lại sau khi quay về từ màn con / kéo làm mới (giữ danh sách).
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
    final result = await _repo.allAssignments(organizationId: organizationId);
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

  /// Màn Việc bài tập báo số mới (scope me) → badge khớp ngay.
  void todoCountsChanged(TeacherTodoCount counts) {
    if (isClosed) return;
    emit(state.copyWith(todoBadge: counts.badgeCount));
  }
}
