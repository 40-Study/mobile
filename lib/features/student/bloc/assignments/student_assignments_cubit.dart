import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';

enum StudentAssignmentsStatus { initial, loading, success, failure }

@immutable
class StudentAssignmentsState extends Equatable {
  const StudentAssignmentsState({
    this.status = StudentAssignmentsStatus.initial,
    this.items = const [],
    this.failure,
  });

  final StudentAssignmentsStatus status;

  /// Toàn bộ bài tập, đã sắp xếp theo [compareStudentAssignments].
  final List<StudentAssignment> items;

  /// Lỗi lần tải gần nhất; có thể đi kèm items cũ khi refresh lỗi.
  final Failure? failure;

  List<StudentAssignment> byStatus(StudentAssignmentStatus s, DateTime now) =>
      items.where((a) => a.statusAt(now) == s).toList();

  StudentAssignmentsState copyWith({
    StudentAssignmentsStatus? status,
    List<StudentAssignment>? items,
    Failure? Function()? failure,
  }) => StudentAssignmentsState(
    status: status ?? this.status,
    items: items != null ? List.of(items) : this.items,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, items, failure];
}

class StudentAssignmentsCubit extends Cubit<StudentAssignmentsState> {
  StudentAssignmentsCubit(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const StudentAssignmentsState());

  final StudentRepository _repository;
  final DateTime Function() _clock;

  // Tăng mỗi lần gọi → bỏ response cũ về muộn
  int _request = 0;

  DateTime get now => _clock();

  Future<void> load() async {
    final request = ++_request;
    // Refresh giữ list cũ; lần đầu mới hiện loading
    if (state.items.isEmpty) {
      emit(state.copyWith(status: StudentAssignmentsStatus.loading));
    }
    final result = await _repository.getMyAssignments();
    if (isClosed || request != _request) return;

    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          status: state.items.isEmpty
              ? StudentAssignmentsStatus.failure
              : StudentAssignmentsStatus.success,
          failure: () => failure,
        ),
      );
      return;
    }
    final current = now;
    final items = [...?result.valueOrNull]
      ..sort((a, b) => compareStudentAssignments(a, b, current));
    emit(
      state.copyWith(
        status: StudentAssignmentsStatus.success,
        items: items,
        failure: () => null,
      ),
    );
  }
}
