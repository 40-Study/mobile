import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';

class ParentScheduleBloc
    extends Bloc<ParentScheduleEvent, ParentScheduleState> {
  ParentScheduleBloc(this._repository)
    : super(
        ParentScheduleState(
          selectedDate: DateTime.now(),
          currentMonth: DateTime(DateTime.now().year, DateTime.now().month, 1),
        ),
      ) {
    on<ParentScheduleStarted>(_onStarted);
    on<ParentScheduleChildChanged>(_onChildChanged);
    on<ParentScheduleDateSelected>(_onDateSelected);
    on<ParentScheduleMonthChanged>(_onMonthChanged);
    on<ParentScheduleCalendarModeToggled>(_onCalendarModeToggled);
    on<ParentScheduleRefreshed>(_onRefreshed);
    on<ParentScheduleChildrenChanged>(_onChildrenChanged);
  }

  final ParentScheduleRepository _repository;
  // Mỗi lần tải mới tăng seq → response của con/phiên cũ bị bỏ
  int _loadSeq = 0;
  // Phần data chưa khớp scope hiện tại; request mới phải tải bù phần này
  bool _childrenStale = false;
  bool _dayStale = false;
  bool _monthStale = false;

  Future<void> _onStarted(
    ParentScheduleStarted event,
    Emitter<ParentScheduleState> emit,
  ) async {
    final targetDate = event.initialDate ?? DateTime.now();
    emit(
      state.copyWith(
        status: ParentScheduleStatus.loading,
        selectedChildId: event.childId,
        clearSelectedChild: event.childId == null,
        selectedDate: targetDate,
        currentMonth: DateTime(targetDate.year, targetDate.month, 1),
      ),
    );
    await _load(
      emit,
      children: true,
      day: true,
      month: true,
      resolveChild: false,
    );
  }

  Future<void> _onChildChanged(
    ParentScheduleChildChanged event,
    Emitter<ParentScheduleState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ParentScheduleStatus.loading,
        selectedChildId: event.childId,
        clearSelectedChild: event.childId == null,
      ),
    );
    await _load(emit, day: true, month: true);
  }

  Future<void> _onDateSelected(
    ParentScheduleDateSelected event,
    Emitter<ParentScheduleState> emit,
  ) async {
    final newDate = event.date;
    final isMonthChanged =
        newDate.year != state.currentMonth.year ||
        newDate.month != state.currentMonth.month;
    emit(
      state.copyWith(
        status: ParentScheduleStatus.loading,
        selectedDate: newDate,
        currentMonth: isMonthChanged
            ? DateTime(newDate.year, newDate.month, 1)
            : null,
      ),
    );
    await _load(emit, day: true, month: isMonthChanged);
  }

  Future<void> _onMonthChanged(
    ParentScheduleMonthChanged event,
    Emitter<ParentScheduleState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ParentScheduleStatus.loading,
        currentMonth: DateTime(event.month.year, event.month.month, 1),
      ),
    );
    await _load(emit, month: true);
  }

  // Tải các phần được yêu cầu + phần còn stale do request trước bị thay thế
  Future<void> _load(
    Emitter<ParentScheduleState> emit, {
    bool children = false,
    bool day = false,
    bool month = false,
    bool resolveChild = true,
  }) async {
    final seq = ++_loadSeq;
    // Mỗi lần tải lấy data mới, các call trong lần tải dùng chung response
    _repository.invalidateCache();
    _childrenStale |= children;
    _dayStale |= day;
    _monthStale |= month;
    final loadChildren = _childrenStale;
    final loadDay = _dayStale;
    final loadMonth = _monthStale;
    final date = state.selectedDate;
    final monthStart = state.currentMonth;
    try {
      var childId = state.selectedChildId;
      List<FamilyScopeChild>? childList;
      if (loadChildren) {
        childList = await _repository.getChildren();
        if (seq != _loadSeq) return;
        if (resolveChild) childId = _resolveSelectedChildId(childList);
        // Con đổi → cả lịch ngày lẫn tháng phải theo con mới
        if (childId != state.selectedChildId) {
          _dayStale = _monthStale = true;
        }
      }
      final fetchDay = loadDay || _dayStale;
      final fetchMonth = loadMonth || _monthStale;

      final results = await Future.wait<Object?>([
        fetchDay
            ? _repository.getSessionsForDate(childId: childId, date: date)
            : Future.value(),
        fetchDay
            ? _repository.getSessionCountForWeek(
                childId: childId,
                anchorDate: date,
              )
            : Future.value(),
        fetchDay
            ? _restOfWeek(childId: childId, from: date)
            : Future.value(),
        fetchMonth
            ? _repository.getEventsMapByMonth(
                childId: childId,
                month: monthStart,
              )
            : Future.value(),
      ]);
      if (seq != _loadSeq) return;

      _childrenStale = _dayStale = _monthStale = false;
      emit(
        state.copyWith(
          status: ParentScheduleStatus.success,
          children: childList,
          selectedChildId: childId,
          clearSelectedChild: childId == null,
          sessions: results[0] as List<ParentScheduleSession>?,
          totalSessionsInWeek: results[1] as int?,
          weekSessions: results[2] as List<ParentScheduleSession>?,
          eventsMap: results[3] as Map<DateTime, List<String>>?,
        ),
      );
    } catch (e) {
      if (seq != _loadSeq) return;
      emit(
        state.copyWith(
          status: ParentScheduleStatus.failure,
          errorMessage: _formatErrorMessage(e),
        ),
      );
    }
  }

  // Buổi từ ngày chọn tới hết Chủ nhật; repo cache 1 response/lần tải
  Future<List<ParentScheduleSession>> _restOfWeek({
    required String? childId,
    required DateTime from,
  }) async {
    final start = DateTime(from.year, from.month, from.day);
    final days = DateTime.daysPerWeek - start.weekday + 1;
    final perDay = await Future.wait([
      for (var i = 0; i < days; i++)
        _repository.getSessionsForDate(
          childId: childId,
          date: DateTime(start.year, start.month, start.day + i),
        ),
    ]);
    return [for (final list in perDay) ...list];
  }

  void _onCalendarModeToggled(
    ParentScheduleCalendarModeToggled event,
    Emitter<ParentScheduleState> emit,
  ) {
    emit(state.copyWith(isCalendarExpanded: !state.isCalendarExpanded));
  }

  Future<void> _onRefreshed(
    ParentScheduleRefreshed event,
    Emitter<ParentScheduleState> emit,
  ) => _load(emit, children: true, day: true, month: true);

  Future<void> _onChildrenChanged(
    ParentScheduleChildrenChanged event,
    Emitter<ParentScheduleState> emit,
  ) async {
    // Chưa Started thì để Started tự load, tránh gọi API thừa
    if (state.status == ParentScheduleStatus.initial) return;
    // Clear lịch cũ để không hiện data của con đã gỡ trong lúc reload
    emit(
      state.copyWith(
        status: ParentScheduleStatus.loading,
        sessions: const [],
        weekSessions: const [],
        eventsMap: const {},
        totalSessionsInWeek: 0,
      ),
    );
    await _load(emit, children: true, day: true, month: true);
  }

  // Con đang chọn đã bị gỡ → fallback con đầu tiên; null = tất cả các con
  String? _resolveSelectedChildId(List<FamilyScopeChild> children) {
    final current = state.selectedChildId;
    if (current == null || children.any((c) => c.id == current)) {
      return current;
    }
    return children.firstOrNull?.id;
  }

  // Map lỗi sang loại, câu hiển thị do UI dịch qua l10n
  ParentLoadError _formatErrorMessage(Object error) =>
      ParentLoadError.from(error);
}
