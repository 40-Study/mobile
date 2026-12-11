import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/home/home_event.dart';
import 'package:study/features/student/bloc/home/home_state.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/repository/student_repository.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeInitial()) {
    on<HomeStarted>(_onStarted);
    on<HomeRefreshed>(_onRefreshed);
    on<HomeClassCourseRequested>(_onClassCourseRequested);
    on<HomeClassCourseNavigationHandled>(_onNavigationHandled);
  }

  final StudentRepository _repository;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(const HomeInProgress());
    await _loadData(emit);
  }

  Future<void> _onRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    await _loadData(emit);
  }

  // Số bài hiện ở Trang chủ; còn lại xem ở "Xem tất cả"
  static const homeAssignmentLimit = 5;

  Future<void> _loadData(Emitter<HomeState> emit) async {
    // Fetch all data in parallel
    final (continueLearning, schedule, pending, mine) = await (
      _repository.getContinueLearning(),
      _repository.getTodaySchedule(),
      _repository.getPendingAssignments(),
      _repository.getMyAssignments(),
    ).wait;

    // Check any failure
    if (continueLearning.isFailure || schedule.isFailure || pending.isFailure) {
      final message =
          continueLearning.errorOrNull?.message ??
          schedule.errorOrNull?.message ??
          pending.errorOrNull?.message ??
          'Loi khong xac dinh';
      emit(HomeFailure(message));
      return;
    }

    final home = homeAssignments(
      pending: pending.valueOrNull ?? const [],
      mine: mine.valueOrNull,
      now: DateTime.now(),
    );
    emit(
      HomeSuccess(
        continueLearning: continueLearning.valueOrNull,
        scheduleItems: schedule.valueOrNull ?? [],
        assignments: home.items,
        openAssignmentCount: home.openCount,
      ),
    );
  }

  /// Gộp pending (có tên khoá) với /me/assignments (có bài nộp trên web).
  /// /me lỗi → fallback pending như trước, coi là chưa nộp.
  static ({List<StudentAssignment> items, int openCount}) homeAssignments({
    required List<AssignmentModel> pending,
    required List<StudentAssignment>? mine,
    required DateTime now,
  }) {
    final byId = {for (final p in pending) p.id: p};
    final List<StudentAssignment> items;
    if (mine == null) {
      items = [
        for (final p in pending)
          StudentAssignment(
            id: p.id,
            title: p.title,
            type: p.type == 'quiz' ? 'homework' : p.type,
            dueDate: p.dueDate,
            courseName: p.courseName,
            enrollmentId: p.enrollmentId,
          ),
      ];
    } else {
      items = [
        // "Sắp đến hạn" chỉ giữ bài chưa nộp; bài đã nộp/đã chấm xem ở "Xem tất cả"
        for (final a in mine)
          if (_isOpen(a.statusAt(now)))
            a.withCourse(
              courseName: byId[a.id]?.courseName,
              enrollmentId: byId[a.id]?.enrollmentId,
            ),
      ];
    }
    items.sort((a, b) => compareStudentAssignments(a, b, now));
    final openCount = items.where((a) => _isOpen(a.statusAt(now))).length;
    return (
      items: items.take(homeAssignmentLimit).toList(),
      openCount: openCount,
    );
  }

  static bool _isOpen(StudentAssignmentStatus status) =>
      status == StudentAssignmentStatus.todo ||
      status == StudentAssignmentStatus.overdue;

  Future<void> _onClassCourseRequested(
    HomeClassCourseRequested event,
    Emitter<HomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is! HomeSuccess) return;

    // Emit loading
    emit(
      currentState.copyWith(
        classCourseNavigation: const ClassCourseNavigationLoading(),
      ),
    );

    // Get course from class
    final classResult = await _repository.getCourseIdFromClass(event.classId);
    final courseId = classResult.valueOrNull;

    if (courseId == null) {
      emit(
        currentState.copyWith(
          classCourseNavigation: const ClassCourseNavigationError(
            'course_not_found',
          ),
        ),
      );
      return;
    }

    // Get enrollments
    final enrollmentsResult = await _repository.getActiveEnrollments();
    final enrollments = enrollmentsResult.valueOrNull ?? [];
    final enrollment = enrollments
        .where((e) => e.courseId == courseId)
        .firstOrNull;

    if (enrollment != null) {
      emit(
        currentState.copyWith(
          classCourseNavigation: ClassCourseNavigationSuccess(enrollment),
        ),
      );
    } else {
      emit(
        currentState.copyWith(
          classCourseNavigation: const ClassCourseNavigationError(
            'not_enrolled',
          ),
        ),
      );
    }
  }

  void _onNavigationHandled(
    HomeClassCourseNavigationHandled event,
    Emitter<HomeState> emit,
  ) {
    final currentState = state;
    if (currentState is HomeSuccess) {
      emit(currentState.copyWith(clearNavigation: true));
    }
  }
}
