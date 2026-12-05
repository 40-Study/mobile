import 'package:equatable/equatable.dart';

sealed class ScheduleEvent extends Equatable {
  const ScheduleEvent();

  @override
  List<Object?> get props => [];
}

final class ScheduleStarted extends ScheduleEvent {
  const ScheduleStarted({this.date});

  /// Ngày mở sẵn (vd thông báo nhắc lịch riêng); null = hôm nay.
  final DateTime? date;

  @override
  List<Object?> get props => [date];
}

/// Lịch riêng vừa thêm/sửa/xoá: chọn [date] và tải lại ngày + chấm tháng.
final class SchedulePersonalEventsChanged extends ScheduleEvent {
  const SchedulePersonalEventsChanged(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class ScheduleDateSelected extends ScheduleEvent {
  const ScheduleDateSelected(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class ScheduleMonthChanged extends ScheduleEvent {
  const ScheduleMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

final class ScheduleNoteSaved extends ScheduleEvent {
  const ScheduleNoteSaved({required this.date, required this.note});

  final DateTime date;
  final String note;

  @override
  List<Object?> get props => [date, note];
}

final class ScheduleNoteDeleted extends ScheduleEvent {
  const ScheduleNoteDeleted(this.date);

  final DateTime date;

  @override
  List<Object?> get props => [date];
}

final class ScheduleClassCourseRequested extends ScheduleEvent {
  const ScheduleClassCourseRequested(this.classId);

  final String classId;

  @override
  List<Object?> get props => [classId];
}

final class ScheduleClassCourseNavigationHandled extends ScheduleEvent {
  const ScheduleClassCourseNavigationHandled();
}
