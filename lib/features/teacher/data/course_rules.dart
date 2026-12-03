import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart'
    show teacherMaskMoney;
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

/// Judge limits khớp backend exerciseDTO: time 1..20 giây, memory 64..1500 MB
const teacherExerciseTimeLimitRange = (min: 1, max: 20);
const teacherExerciseMemoryLimitRange = (min: 64, max: 1500);

String? teacherExerciseTimeLimitError(String? value, {AppLocalizations? l10n}) {
  final n = int.tryParse((value ?? '').trim());
  return n != null &&
          n >= teacherExerciseTimeLimitRange.min &&
          n <= teacherExerciseTimeLimitRange.max
      ? null
      : teacherL10n(l10n).teacherExerciseTimeLimitRange(
          teacherExerciseTimeLimitRange.min,
          teacherExerciseTimeLimitRange.max,
        );
}

String? teacherExerciseMemoryLimitError(
  String? value, {
  AppLocalizations? l10n,
}) {
  final n = int.tryParse((value ?? '').trim());
  return n != null &&
          n >= teacherExerciseMemoryLimitRange.min &&
          n <= teacherExerciseMemoryLimitRange.max
      ? null
      : teacherL10n(l10n).teacherExerciseMemoryLimitRange(
          teacherExerciseMemoryLimitRange.min,
          teacherExerciseMemoryLimitRange.max,
        );
}

/// Giá khoá: miễn phí thì không cần che; null = không có giá.
String? teacherCoursePriceLabel(
  Map<String, dynamic> course, {
  required bool hidden,
  AppLocalizations? l10n,
}) {
  final price = num.tryParse('${course['price']}');
  if (course['is_free'] == true || price == 0) {
    return teacherL10n(l10n).teacherPublicFree;
  }
  if (price == null || !price.isFinite) return null;
  return teacherMaskMoney(
    '${NumberFormat.decimalPattern('vi').format(price)} ₫',
    hidden: hidden,
  );
}

String teacherCourseStatus(dynamic value, {AppLocalizations? l10n}) {
  final t = teacherL10n(l10n);
  return switch (value) {
    'draft' => t.teacherCourseStatusDraft,
    'pending_review' => t.teacherCourseStatusPendingReview,
    'published' => t.teacherCourseStatusPublished,
    'rejected' => t.teacherCourseStatusRejected,
    'archived' => t.teacherCourseStatusArchived,
    _ => '$value',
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
