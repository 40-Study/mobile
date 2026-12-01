import 'package:dio/dio.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/l10n/app_localizations.dart';

/// Backend pricing contract: discounts are optional, positive and below price.
String? teacherCoursePriceError(
  String value, {
  double? below,
  AppLocalizations? l10n,
}) {
  final number = double.tryParse(value.trim());
  if (number == null || !number.isFinite || number < 0) {
    return teacherL10n(l10n).teacherCoursePriceInvalid;
  }
  if (below != null && (number <= 0 || number >= below)) {
    return teacherL10n(l10n).teacherCourseDiscountInvalid;
  }
  return null;
}

String teacherCourseStatus(dynamic value, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);
  return switch (value) {
    'draft' => t.teacherCourseStatusDraft,
    'pending_review' => t.teacherCourseStatusPendingReview,
    'published' => t.teacherCourseStatusPublished,
    'rejected' => t.teacherCourseStatusRejected,
    'archived' => t.teacherCourseStatusArchived,
    _ => 'Chưa rõ trạng thái',
  };
}

const _courseMissingLabels = {
  'thumbnail_url': 'Ảnh bìa',
  'description': 'Mô tả khóa học',
  'price': 'Giá bán',
};

/// Mục còn thiếu theo server; null nếu không phải lỗi thiếu nội dung.
List<String>? teacherCourseReviewGaps(Object error) {
  if (error is! DioException) return null;
  final body = teacherMap(error.response?.data);
  return switch (body['code']) {
    'COURSE_EMPTY' => const ['Khóa học chưa có bài học nào'],
    'COURSE_LESSON_NO_CONTENT' => [
      for (final lesson in teacherList(body['lessons']))
        'Bài “${lesson['title']}” chưa có nội dung',
    ],
    'COURSE_INCOMPLETE' => [
      for (final key in body['missing'] as List? ?? const <dynamic>[])
        _courseMissingLabels[key] ?? 'Thông tin bắt buộc khác',
    ],
    _ => null,
  };
}

bool teacherCourseWritable(Map<String, dynamic> course) =>
    course['status'] != 'pending_review' && course['status'] != 'archived';

Map<String, dynamic> teacherCourseReorder(List<Map<String, dynamic>> items) => {
  'items': [
    for (var index = 0; index < items.length; index++)
      {'id': items[index]['id'], 'display_order': index},
  ],
};
