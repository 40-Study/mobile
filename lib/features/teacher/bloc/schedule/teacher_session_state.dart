import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';

/// State chi tiết buổi: dữ liệu tải + id buổi (đổi sau khi tạo buổi thật)
/// + lệnh đang chạy (huỷ buổi / tạo buổi từ lịch).
@immutable
class TeacherSessionState extends Equatable {
  const TeacherSessionState({
    this.load = const TeacherLoadState<TeacherSessionData>(),
    this.sessionId,
    this.saving = false,
    this.actionFailure,
  });

  final TeacherLoadState<TeacherSessionData> load;

  /// null = buổi chiếu từ lịch lặp, chưa có buổi thật.
  final String? sessionId;
  final bool saving;

  /// Lỗi lệnh gần nhất (hiện "cập nhật thất bại").
  final Failure? actionFailure;

  TeacherSessionState copyWith({
    TeacherLoadState<TeacherSessionData>? load,
    String? Function()? sessionId,
    bool? saving,
    Failure? Function()? actionFailure,
  }) => TeacherSessionState(
    load: load ?? this.load,
    sessionId: sessionId == null ? this.sessionId : sessionId(),
    saving: saving ?? this.saving,
    actionFailure: actionFailure == null ? this.actionFailure : actionFailure(),
  );

  @override
  List<Object?> get props => [load, sessionId, saving, actionFailure];
}
