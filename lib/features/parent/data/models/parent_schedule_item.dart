import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/theme/achievement_colors.dart';

/// Hình thức buổi học trong lịch "Hôm nay / Tiếp theo".
enum ParentScheduleMode { online, offline }

/// Model cho mục buổi học hôm nay.
class ParentScheduleItem {
  const ParentScheduleItem({
    required this.startTime,
    required this.childName,
    required this.subjectName,
    required this.locationOrLink,
    required this.teacherOrRoom,
    required this.mode,
    required this.statusLabel,
    this.durationMinutes,
    this.lessonTopic,
    this.endTime,
    this.childInitial,
    this.childBadgeColor,
    this.status = ParentSessionStatus.upcoming,
    this.id,
    this.childId,
    this.startAt,
    this.endAt,
    this.classId,
    this.instructorId,
  });

  /// Thời điểm thật của buổi (API); null với item cũ chỉ có giờ.
  final DateTime? startAt;
  final DateTime? endAt;

  /// Trạng thái theo giờ hiện tại khi có [startAt].
  ParentSessionStatus statusAt(DateTime now) {
    final start = startAt;
    if (start == null) return status;
    final end = endAt ?? start.add(Duration(minutes: durationMinutes ?? 90));
    if (!now.isBefore(end)) return ParentSessionStatus.completed;
    if (!now.isBefore(start)) return ParentSessionStatus.inProgress;
    return ParentSessionStatus.upcoming;
  }

  final String? id;
  final String? childId;

  /// `class_id` từ API lịch (dùng tìm giáo viên của lớp).
  final String? classId;
  final String? instructorId;

  /// Giờ bắt đầu dạng "14:00".
  final String startTime;

  /// Giờ kết thúc dạng "15:30" (nếu có).
  final String? endTime;

  final String childName;
  final String? childInitial;
  final Color? childBadgeColor;
  final String subjectName;

  /// Tên chuyên đề/bài học cụ thể.
  final String? lessonTopic;

  /// Online: link học (VD "Trực tuyến trên Google Meet").
  /// Offline: địa điểm (VD "Cơ sở Phan Xích Long").
  final String locationOrLink;

  /// Online: tên giáo viên. Offline: phòng học.
  final String teacherOrRoom;
  final ParentScheduleMode mode;

  /// "Sắp bắt đầu" / "Trực tiếp" / "Đang diễn ra".
  final String statusLabel;

  /// Enum trạng thái chuẩn hóa.
  final ParentSessionStatus status;

  /// Thời lượng tính theo phút (VD 60, 90).
  final int? durationMinutes;

  /// Chuyển đổi sang ParentScheduleSession để dùng chung card hiển thị
  ParentScheduleSession toSession({
    String? fallbackChildName,
    Color? fallbackBadgeColor,
    String? locationLabel,
    // Topic khi API không có lessonTopic (UI truyền câu l10n)
    String? lessonTopicFallback,
  }) {
    final now = DateTime.now();
    final startParts = startTime.split(':');
    final startH = int.tryParse(startParts.first) ?? 9;
    final startM =
        int.tryParse(startParts.length > 1 ? startParts[1] : '0') ?? 0;
    final startDt =
        startAt ?? DateTime(now.year, now.month, now.day, startH, startM);

    final duration =
        durationMinutes ?? (mode == ParentScheduleMode.online ? 60 : 90);
    final endDt = startAt != null
        ? (endAt ?? startDt.add(Duration(minutes: duration)))
        : endTime != null && endTime!.contains(':')
        ? () {
            final endParts = endTime!.split(':');
            return DateTime(
              now.year,
              now.month,
              now.day,
              int.tryParse(endParts.first) ?? startH + 1,
              int.tryParse(endParts.length > 1 ? endParts[1] : '0') ?? startM,
            );
          }()
        : startDt.add(Duration(minutes: duration));

    final name = childName.isEmpty ? (fallbackChildName ?? '') : childName;
    final initial =
        childInitial ?? (name.isNotEmpty ? name[0].toUpperCase() : 'C');
    final badgeColor =
        childBadgeColor ??
        fallbackBadgeColor ??
        (childName == 'Minh' ? AchievementColors.blue : AchievementColors.pink);

    return ParentScheduleSession(
      id: id ?? '${childName}_$startTime',
      childId: childId ?? childName,
      childName: name,
      childInitial: initial,
      childBadgeColor: badgeColor,
      subjectName: subjectName,
      lessonTopic: lessonTopic ?? lessonTopicFallback ?? '',
      startTime: startDt,
      endTime: endDt,
      instructorName: teacherOrRoom.contains('·')
          ? teacherOrRoom.split('·').last.trim()
          : teacherOrRoom,
      instructorId: instructorId,
      status: statusAt(now),
      roomOrPlatform: locationLabel ?? locationOrLink,
      classId: classId,
    );
  }
}
