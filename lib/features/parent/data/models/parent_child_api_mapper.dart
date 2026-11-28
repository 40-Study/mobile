import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';

/// Map DTO các route mới `/parent/children/:id/*` sang model UI.
/// Chỉ dùng field backend trả; field không có => null để UI ẩn.
abstract final class ParentChildApiMapper {
  static final DateFormat _sessionFormat = DateFormat('HH:mm dd/MM');

  // ===================== CLASS DETAIL =====================

  static ParentClassDetailModel classDetail(
    Map<String, dynamic> json, {
    required String childId,
    required String childName,
    String? scheduleSummary,
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final teacher = ParentJson.map(json['teacher']);
    final teacherName = ParentJson.string(teacher['name']) ?? '';
    final sessions = ParentJson.list(json['sessions']);
    final grades = ParentJson.list(json['grades']);
    final attendance = ParentJson.map(json['attendance']);

    final lessons = <ClassLessonItem>[
      for (var i = 0; i < sessions.length; i++)
        _lesson(sessions[i], index: i, now: today),
    ];
    final countable = lessons
        .where((l) => l.status != ClassLessonStatus.cancelled)
        .toList();
    // Chỉ buổi đã xong mới tính là đã học (không tính đang học/sắp học)
    final completed = countable
        .where(
          (l) =>
              l.status == ClassLessonStatus.completed ||
              l.status == ClassLessonStatus.completedToday,
        )
        .length;

    final attended = ParentJson.integer(attendance['total_sessions']) ?? 0;
    final presentLike =
        (ParentJson.integer(attendance['present']) ?? 0) +
        (ParentJson.integer(attendance['late']) ?? 0);

    return ParentClassDetailModel(
      classId: ParentJson.string(json['id']) ?? '',
      className: ParentJson.string(json['name']) ?? '',
      childName: childName,
      childId: childId,
      semester: '',
      teacherName: teacherName,
      teacherTitle: '',
      teacherInitials: _initials(teacherName),
      scheduleFixed: scheduleSummary ?? '',
      roomOrPlatform: '',
      completedSessions: completed,
      totalSessions: countable.length,
      // Cùng công thức backend: (có mặt + muộn) / số buổi đã điểm danh
      attendanceRatePercent: attended > 0
          ? (presentLike * 100 / attended).round()
          : null,
      averageGrade: _averageGradeOn10(grades),
      gradeCount: grades.length,
      lessons: lessons,
      instructorId: ParentJson.string(teacher['instructor_id']),
    );
  }

  static ClassLessonItem _lesson(
    Map<String, dynamic> json, {
    required int index,
    required DateTime now,
  }) {
    final start = ParentJson.date(json['start_time'])?.toLocal();
    final status = switch (json['status']) {
      'cancelled' => ClassLessonStatus.cancelled,
      'in_progress' => ClassLessonStatus.inProgress,
      'completed' =>
        start != null && DateUtils.isSameDay(start, now)
            ? ClassLessonStatus.completedToday
            : ClassLessonStatus.completed,
      _ => ClassLessonStatus.upcoming,
    };
    return ClassLessonItem(
      sessionNumber: index + 1,
      title: ParentJson.string(json['title']) ?? '',
      timeSubtitle: start == null ? '' : _sessionFormat.format(start),
      status: status,
      // Rỗng => UI dựng nhãn theo locale từ status
      statusLabel: '',
      attendance: switch (json['attendance_status']) {
        'present' => ClassAttendanceStatus.present,
        'absent' => ClassAttendanceStatus.absent,
        'late' => ClassAttendanceStatus.late,
        'excused' => ClassAttendanceStatus.excused,
        _ => null,
      },
    );
  }

  // Quy về thang 10 trước khi TB vì max_score mỗi bài khác nhau
  static double? _averageGradeOn10(List<Map<String, dynamic>> grades) {
    final values = <double>[
      for (final g in grades)
        if ((ParentJson.number(g['max_score']) ?? 0) > 0)
          (ParentJson.number(g['score']) ?? 0) /
              ParentJson.number(g['max_score'])! *
              10,
    ];
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final letters = parts.length == 1
        ? parts.first.characters.first
        : '${parts.first.characters.first}${parts.last.characters.first}';
    return letters.toUpperCase();
  }

  // ===================== RECOMMENDED COURSES =====================

  static const _tagText = Color(0xFF2563EB);
  static const _tagBg = Color(0xFFEFF6FF);

  static ({int price, int? original}) _price(
    Map<String, dynamic> json,
    DateTime now,
  ) {
    final price = ParentJson.number(json['price'])?.round() ?? 0;
    final discount = ParentJson.number(json['discount_price'])?.round();
    final expires = ParentJson.date(json['discount_expires_at']);
    final discountActive =
        discount != null &&
        discount < price &&
        (expires == null || expires.isAfter(now));
    return discountActive
        ? (price: discount, original: price)
        : (price: price, original: null);
  }

  static ParentRecommendedCourseItem recommendedItem(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final category = ParentJson.map(json['category']);
    final instructor = ParentJson.map(json['instructor']);
    final price = _price(json, now ?? DateTime.now());
    return ParentRecommendedCourseItem(
      id: ParentJson.string(json['id']) ?? '',
      title: ParentJson.string(json['title']) ?? '',
      reasonDescription: ParentJson.string(json['reason']) ?? '',
      tagLabel: ParentJson.string(category['name']) ?? '',
      tagTextColor: _tagText,
      tagBgColor: _tagBg,
      matchPercent: null,
      sessionInfo: null,
      teacherName: ParentJson.string(instructor['name']),
      tuitionFee: price.price,
      originalFee: price.original,
      categoryFilter: ParentJson.string(json['category_id']) ?? '',
      isFree: json['is_free'] == true,
      totalLessons: ParentJson.integer(json['total_lessons']),
    );
  }

  static ParentRecommendedCourseDetailModel recommendedDetail(
    Map<String, dynamic> json, {
    required String childName,
    DateTime? now,
  }) {
    final category = ParentJson.map(json['category']);
    final instructor = ParentJson.map(json['instructor']);
    final price = _price(json, now ?? DateTime.now());
    final isFree = json['is_free'] == true;
    final rating = ParentJson.number(json['average_rating']);
    final reviews = ParentJson.integer(json['total_reviews']) ?? 0;
    return ParentRecommendedCourseDetailModel(
      courseId: ParentJson.string(json['id']) ?? '',
      courseName: ParentJson.string(json['title']) ?? '',
      subtitle:
          ParentJson.string(json['short_description']) ??
          ParentJson.string(json['description']) ??
          '',
      childName: childName,
      subjectTag: ParentJson.string(category['name']),
      personalizedTag: null,
      // Chưa có review => không hiện sao 0.0 như điểm thật
      rating: reviews > 0 ? rating : null,
      reviewCount: reviews > 0 ? reviews : null,
      studentCount: ParentJson.integer(json['total_students']),
      whyRecommendedReason: ParentJson.string(json['reason']) ?? '',
      tuitionFee: isFree ? 0 : price.price,
      originalFee: isFree ? null : price.original,
      discountLabel: null,
      feeSupportText: null,
      targetGrade: null,
      durationText: null,
      scheduleFixed: null,
      formatText: null,
      materialsText: null,
      teacherName: ParentJson.string(instructor['name']),
      isTeacherVerified: false,
      syllabusModules: const [],
      guaranteeNote: null,
      isFree: isFree,
      totalLessons: ParentJson.integer(json['total_lessons']),
      totalDurationMinutes: ParentJson.integer(json['total_duration_minutes']),
      level: ParentJson.string(json['level']),
      objectives: [
        if (json['objectives'] is List)
          for (final o in json['objectives'] as List)
            if (ParentJson.string(o) case final text?) text,
      ],
    );
  }

  // ===================== ASSIGNMENT DETAIL =====================

  static ParentHomeworkDetailModel assignmentDetail(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final submission = json['submission'] is Map<String, dynamic>
        ? json['submission'] as Map<String, dynamic>
        : null;
    // Tái dùng rule status/hạn của list để 2 màn không lệch nhau
    final item = ParentHomeworkMapper.fromAssignmentJson({
      'id': json['id'],
      'title': json['title'],
      'status': json['status'],
      'due_date': json['due_date'],
      'class_name': json['class_name'],
      'submission_count': submission == null ? 0 : 1,
      'best_verdict': submission?['status'],
      'last_submitted_at': submission?['submitted_at'],
    }, now: now ?? DateTime.now());

    final score = ParentJson.number(submission?['score']);
    final maxScore = ParentJson.number(submission?['max_score']);
    return ParentHomeworkDetailModel(
      id: item.id,
      title: item.title,
      subjectName: item.subjectName,
      teacherName: ParentJson.string(json['teacher_name']),
      dueDate: item.dueDate,
      timeRemaining: item.timeRemaining,
      status: item.status,
      statusLabelKind: item.statusLabelKind,
      dueTag: item.dueTag,
      description: ParentJson.string(json['description']),
      attachments: [
        for (final a in ParentJson.list(json['attachments']))
          if (ParentJson.string(a['name']) ?? ParentJson.string(a['url'])
              case final name?)
            name,
      ],
      lastSubmittedAt: item.lastSubmittedAt,
      teacherFeedback: ParentJson.string(submission?['feedback']),
      score: score,
      maxScore: maxScore != null && maxScore > 0 ? maxScore : 10.0,
      hasSubmission: submission != null,
    );
  }
}
