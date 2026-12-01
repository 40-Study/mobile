import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/repository/student_repository.dart';

class ScheduleBloc extends Bloc<ScheduleEvent, ScheduleState> {
  ScheduleBloc(this._repository) : super(const ScheduleInitial()) {
    on<ScheduleStarted>(_onStarted);
    on<ScheduleDateSelected>(_onDateSelected);
    on<ScheduleMonthChanged>(_onMonthChanged);
    on<ScheduleNoteSaved>(_onNoteSaved);
    on<ScheduleNoteDeleted>(_onNoteDeleted);
    on<ScheduleClassCourseRequested>(_onClassCourseRequested);
    on<ScheduleClassCourseNavigationHandled>(_onNavigationHandled);
  }

  final StudentRepository _repository;

  /// Tăng mỗi lần chọn ngày; chỉ response của lần chọn mới nhất được áp dụng.
  int _dayRequest = 0;

  /// Tăng mỗi lần (re)start; response tải lại cũ hơn bị bỏ qua.
  int _startRequest = 0;

  /// Tăng mỗi lần đổi tháng; chỉ response tháng mới nhất được áp dụng.
  int _monthRequest = 0;

  Future<void> _onStarted(
    ScheduleStarted event,
    Emitter<ScheduleState> emit,
  ) async {
    // Refresh vô hiệu mọi request ngày/tháng đang chờ
    final request = ++_startRequest;
    _dayRequest++;
    _monthRequest++;
    emit(const ScheduleInProgress());

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentMonth = DateTime(now.year, now.month);

    // Load today's schedule and event dates
    final scheduleResult = await _repository.getTodaySchedule();
    final eventDatesResult = await _repository.getEventDates(currentMonth);
    if (request != _startRequest) return;

    scheduleResult.when(
      success: (items) {
        final eventDates = eventDatesResult.when(
          success: (dates) => dates,
          failure: (_) => <DateTime>{},
        );

        emit(ScheduleSuccess(
          currentMonth: currentMonth,
          selectedDate: today,
          eventDates: eventDates,
          selectedDateItems: items,
        ));
      },
      failure: (error) {
        emit(ScheduleFailure(error.message ?? 'Loi khong xac dinh'));
      },
    );
  }

  Future<void> _onDateSelected(
    ScheduleDateSelected event,
    Emitter<ScheduleState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ScheduleSuccess) return;

    final selectedDate = DateTime(
      event.date.year,
      event.date.month,
      event.date.day,
    );

    final request = ++_dayRequest;

    // Show loading
    emit(currentState.copyWith(
      selectedDate: selectedDate,
      isLoadingDay: true,
    ));

    // Load schedule for selected date
    final result = await _repository.getScheduleByDate(selectedDate);
    if (request != _dayRequest) return;

    // Get fresh state after async
    final freshState = state;
    if (freshState is! ScheduleSuccess) return;

    result.when(
      success: (items) {
        emit(freshState.copyWith(
          selectedDate: selectedDate,
          selectedDateItems: items,
          isLoadingDay: false,
        ));
      },
      failure: (error) {
        emit(freshState.copyWith(
          selectedDate: selectedDate,
          selectedDateItems: const [],
          isLoadingDay: false,
        ));
      },
    );
  }

  Future<void> _onMonthChanged(
    ScheduleMonthChanged event,
    Emitter<ScheduleState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ScheduleSuccess) return;

    final newMonth = DateTime(event.month.year, event.month.month);
    final request = ++_monthRequest;

    // Fetch event dates from API
    final result = await _repository.getEventDates(newMonth);
    if (request != _monthRequest) return;
    final eventDates = result.when(
      success: (dates) => dates,
      failure: (_) => <DateTime>{},
    );

    // Merge vào state hiện tại để không hoàn tác ngày đã chọn trong lúc chờ
    final freshState = state;
    if (freshState is! ScheduleSuccess) return;
    emit(freshState.copyWith(
      currentMonth: newMonth,
      eventDates: eventDates,
    ));
  }

  void _onNoteSaved(
    ScheduleNoteSaved event,
    Emitter<ScheduleState> emit,
  ) {
    final currentState = state;
    if (currentState is! ScheduleSuccess) return;

    final key = ScheduleSuccess.dateKey(event.date);
    final updatedNotes = Map<String, String>.from(currentState.dailyNotes);

    if (event.note.trim().isEmpty) {
      updatedNotes.remove(key);
    } else {
      updatedNotes[key] = event.note.trim();
    }

    emit(currentState.copyWith(dailyNotes: updatedNotes));
  }

  void _onNoteDeleted(
    ScheduleNoteDeleted event,
    Emitter<ScheduleState> emit,
  ) {
    final currentState = state;
    if (currentState is! ScheduleSuccess) return;

    final key = ScheduleSuccess.dateKey(event.date);
    final updatedNotes = Map<String, String>.from(currentState.dailyNotes)
      ..remove(key);

    emit(currentState.copyWith(dailyNotes: updatedNotes));
  }

  Future<void> _onClassCourseRequested(
    ScheduleClassCourseRequested event,
    Emitter<ScheduleState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ScheduleSuccess) return;

    emit(currentState.copyWith(
      classCourseNavigation: const ScheduleClassCourseNavigationLoading(),
    ));

    final classResult = await _repository.getCourseIdFromClass(event.classId);
    final courseId = classResult.valueOrNull;

    if (courseId == null) {
      emit(currentState.copyWith(
        classCourseNavigation: const ScheduleClassCourseNavigationError('course_not_found'),
      ));
      return;
    }

    final enrollmentsResult = await _repository.getActiveEnrollments();
    final enrollments = enrollmentsResult.valueOrNull ?? [];
    final enrollment = enrollments.where((e) => e.courseId == courseId).firstOrNull;

    if (enrollment != null) {
      emit(currentState.copyWith(
        classCourseNavigation: ScheduleClassCourseNavigationSuccess(enrollment),
      ));
    } else {
      emit(currentState.copyWith(
        classCourseNavigation: const ScheduleClassCourseNavigationError('not_enrolled'),
      ));
    }
  }

  void _onNavigationHandled(
    ScheduleClassCourseNavigationHandled event,
    Emitter<ScheduleState> emit,
  ) {
    final currentState = state;
    if (currentState is ScheduleSuccess) {
      emit(currentState.copyWith(clearNavigation: true));
    }
  }
}
