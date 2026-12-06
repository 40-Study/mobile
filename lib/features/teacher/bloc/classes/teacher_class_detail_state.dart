import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// State chi tiết lớp: dữ liệu lớp + phòng Dạy ngay đang mở.
@immutable
class TeacherClassDetailState extends Equatable {
  const TeacherClassDetailState({
    this.load = const TeacherLoadState<TeacherClassData>(),
    this.openLiveId,
    this.joining = false,
  });

  /// `data.json['_assignment_write']` = quyền ghi bài tập.
  final TeacherLoadState<TeacherClassData> load;

  /// Phòng live của buổi Dạy ngay đang mở (GET lớp không trả buổi đang chạy).
  final String? openLiveId;

  /// Đang vào phòng live (khoá nút Dạy ngay).
  final bool joining;

  TeacherClassData? get detail => load.data;

  TeacherClassDetailState copyWith({
    TeacherLoadState<TeacherClassData>? load,
    String? Function()? openLiveId,
    bool? joining,
  }) => TeacherClassDetailState(
    load: load ?? this.load,
    openLiveId: openLiveId == null ? this.openLiveId : openLiveId(),
    joining: joining ?? this.joining,
  );

  @override
  List<Object?> get props => [load, openLiveId, joining];
}
