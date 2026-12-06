import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Số trên menu shell giáo viên; lỗi tải thì về 0 (ẩn badge).
@immutable
class TeacherShellBadgesState extends Equatable {
  const TeacherShellBadgesState({this.pendingAbsence = 0, this.todoBadge = 0});

  /// Đơn xin vắng chờ duyệt.
  final int pendingAbsence;

  /// `badge_count` cá nhân của /todo/count.
  final int todoBadge;

  TeacherShellBadgesState copyWith({int? pendingAbsence, int? todoBadge}) =>
      TeacherShellBadgesState(
        pendingAbsence: pendingAbsence ?? this.pendingAbsence,
        todoBadge: todoBadge ?? this.todoBadge,
      );

  @override
  List<Object?> get props => [pendingAbsence, todoBadge];
}
