import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

enum ParentCoursePickerStatus { idle, loading, success, failure }

@immutable
class ParentCoursePickerState extends Equatable {
  const ParentCoursePickerState({
    this.status = ParentCoursePickerStatus.idle,
    this.query = '',
    this.results = const [],
    this.failure,
  });

  final ParentCoursePickerStatus status;
  final String query;
  final List<CourseModel> results;
  final Failure? failure;

  @override
  List<Object?> get props => [status, query, results, failure];
}

/// Tìm khoá để thêm vào đơn mua cho con (debounce, bỏ kết quả cũ).
class ParentCoursePickerCubit extends Cubit<ParentCoursePickerState> {
  ParentCoursePickerCubit(
    this._courses, {
    this.debounce = const Duration(milliseconds: 350),
  }) : super(const ParentCoursePickerState());

  final StudentRepository _courses;
  final Duration debounce;
  Timer? _timer;
  int _seq = 0;

  void queryChanged(String raw) {
    _timer?.cancel();
    final query = raw.trim();
    if (query.isEmpty) {
      _seq++;
      emit(const ParentCoursePickerState());
      return;
    }
    _timer = Timer(debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final seq = ++_seq;
    emit(
      ParentCoursePickerState(
        status: ParentCoursePickerStatus.loading,
        query: query,
        results: state.results,
      ),
    );
    final result = await _courses.searchCourses(query);
    if (isClosed || seq != _seq) return;
    result.when(
      success: (list) => emit(
        ParentCoursePickerState(
          status: ParentCoursePickerStatus.success,
          query: query,
          results: list,
        ),
      ),
      failure: (f) => emit(
        ParentCoursePickerState(
          status: ParentCoursePickerStatus.failure,
          query: query,
          failure: f,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
