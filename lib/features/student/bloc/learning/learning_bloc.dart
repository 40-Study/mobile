import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/bloc/learning/learning_event.dart';
import 'package:study/features/student/bloc/learning/learning_state.dart';
import 'package:study/features/student/repository/student_repository.dart';

class LearningBloc extends Bloc<LearningEvent, LearningState> {
  LearningBloc(this._repository) : super(const LearningInitial()) {
    on<LearningStarted>(_onStarted);
    on<LearningRefreshed>(_onRefreshed);
    on<LearningFilterChanged>(_onFilterChanged);
    on<LearningSearchChanged>(_onSearchChanged);
  }

  final StudentRepository _repository;

  /// Tăng mỗi lần tải; chỉ kết quả của lần tải mới nhất được áp dụng.
  int _loadGeneration = 0;

  Future<void> _onStarted(
    LearningStarted event,
    Emitter<LearningState> emit,
  ) async {
    emit(const LearningInProgress());
    await _loadData(emit);
  }

  Future<void> _onRefreshed(
    LearningRefreshed event,
    Emitter<LearningState> emit,
  ) async {
    var currentState = state;
    if (currentState is LearningSuccess && currentState.refreshFailed) {
      // Xoá cờ lỗi cũ để lần lỗi tiếp theo vẫn được báo lại
      currentState = currentState.copyWith(refreshFailed: false);
      emit(currentState);
    }
    await _loadData(
      emit,
      preserveFilter: currentState is LearningSuccess ? currentState : null,
    );
  }

  Future<void> _loadData(
    Emitter<LearningState> emit, {
    LearningSuccess? preserveFilter,
  }) async {
    final generation = ++_loadGeneration;
    final enrollmentsResult = await _repository.getActiveEnrollments();
    final coursesResult = await _repository.getAllCourses();
    if (generation != _loadGeneration) return;
    // Filter/search có thể đã đổi trong lúc chờ: lấy theo state hiện tại
    final latest = state;
    final current = latest is LearningSuccess ? latest : preserveFilter;

    enrollmentsResult.when(
      success: (enrollments) {
        final courses = coursesResult.when(
          success: (c) => c,
          failure: (_) => <CourseModel>[],
        );

        emit(
          LearningSuccess(
            enrollments: enrollments,
            recommendedCourses: courses,
            filter: current?.filter ?? EnrollmentFilter.all,
            searchQuery: current?.searchQuery ?? '',
          ),
        );
      },
      failure: (error) {
        // Refresh lỗi: giữ danh sách đang hiển thị, chỉ đánh dấu lỗi
        if (preserveFilter != null && current != null) {
          emit(current.copyWith(refreshFailed: true));
          return;
        }
        emit(LearningFailure(error.message ?? 'Loi khong xac dinh'));
      },
    );
  }

  void _onFilterChanged(
    LearningFilterChanged event,
    Emitter<LearningState> emit,
  ) {
    final currentState = state;
    if (currentState is LearningSuccess) {
      emit(currentState.copyWith(filter: event.filter));
    }
  }

  void _onSearchChanged(
    LearningSearchChanged event,
    Emitter<LearningState> emit,
  ) {
    final currentState = state;
    if (currentState is LearningSuccess) {
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }
}
