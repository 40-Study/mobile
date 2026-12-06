import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// State tab Lịch: ngày đang chọn, chế độ Tuần/Tháng, lọc lớp, dữ liệu tải.
@immutable
class TeacherScheduleState extends Equatable {
  const TeacherScheduleState({
    required this.selected,
    this.month = false,
    this.classId,
    this.classes = const [],
    this.load = const TeacherLoadState<TeacherScheduleData>(),
  });

  /// Ngày đang chọn (giờ VN, 00:00).
  final DateTime selected;
  final bool month;

  /// Lọc theo lớp; null = Tất cả lớp.
  final String? classId;

  /// Lớp của lần tải thành công gần nhất (hàng chip không nhấp nháy khi đổi
  /// tuần).
  final List<TeacherClassData> classes;
  final TeacherLoadState<TeacherScheduleData> load;

  DateTime get weekStart => DateTime(
    selected.year,
    selected.month,
    selected.day - selected.weekday + 1,
  );

  /// Khoảng đang xem.
  DateTime get from =>
      month ? DateTime(selected.year, selected.month) : weekStart;

  DateTime get to => month
      ? DateTime(selected.year, selected.month + 1, 0)
      : DateTime(weekStart.year, weekStart.month, weekStart.day + 6);

  TeacherScheduleState copyWith({
    DateTime? selected,
    bool? month,
    String? Function()? classId,
    List<TeacherClassData>? classes,
    TeacherLoadState<TeacherScheduleData>? load,
  }) => TeacherScheduleState(
    selected: selected ?? this.selected,
    month: month ?? this.month,
    classId: classId == null ? this.classId : classId(),
    classes: classes ?? this.classes,
    load: load ?? this.load,
  );

  @override
  List<Object?> get props => [selected, month, classId, classes, load];
}
