import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/repository/student_records_repository.dart';

enum StudentGradesStatus { initial, loading, success, failure }

@immutable
class StudentGradesState extends Equatable {
  const StudentGradesState({
    this.status = StudentGradesStatus.initial,
    this.items = const [],
    this.failure,
  });
  final StudentGradesStatus status;
  final List<StudentGrade> items;
  final Failure? failure;

  StudentGradesState copyWith({
    StudentGradesStatus? status,
    List<StudentGrade>? items,
    Failure? Function()? failure,
  }) => StudentGradesState(
    status: status ?? this.status,
    items: items == null ? this.items : List.unmodifiable(items),
    failure: failure == null ? this.failure : failure(),
  );

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [status, items, failure];
}

class StudentGradesCubit extends Cubit<StudentGradesState> {
  StudentGradesCubit(this._repository, {String? classId})
    : _classId = classId,
      super(const StudentGradesState());
  final StudentRecordsRepository _repository;
  final String? _classId;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    emit(
      state.copyWith(status: StudentGradesStatus.loading, failure: () => null),
    );
    final result = await _repository.getMyGrades(classId: _classId);
    if (isClosed || request != _request) return;
    result.when(
      success: (items) => emit(
        state.copyWith(
          status: StudentGradesStatus.success,
          items: items,
          failure: () => null,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: StudentGradesStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }
}
