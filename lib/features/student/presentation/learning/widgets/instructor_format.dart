import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';

/// Format số liệu trang giảng viên theo locale hiện tại.
abstract final class InstructorFormat {
  static String count(AppLocalizations l10n, int value) =>
      NumberFormat.decimalPattern(l10n.localeName).format(value);

  static String rating(AppLocalizations l10n, double value) =>
      NumberFormat('0.0', l10n.localeName).format(value);

  static String date(AppLocalizations l10n, DateTime value) =>
      DateFormat.yMd(l10n.localeName).format(value.toLocal());

  static String duration(AppLocalizations l10n, int totalMinutes) {
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return hours > 0
        ? l10n.studentInstructorDurationHoursMinutes(hours, minutes)
        : l10n.studentInstructorDurationMinutes(minutes);
  }

  /// Giá đang bán: ưu tiên discount nếu thấp hơn giá gốc
  static String price(AppLocalizations l10n, PublicTeacherCourse course) {
    final discount = course.discountPrice;
    final value = discount != null && discount < course.price
        ? discount
        : course.price;
    if (course.isFree || value <= 0) return l10n.studentInstructorFree;
    return l10n.studentInstructorPrice(
      NumberFormat.decimalPattern(l10n.localeName).format(value.round()),
    );
  }

  /// Level lạ → null để UI ẩn nhãn, không đoán
  static String? level(AppLocalizations l10n, String level) => switch (level) {
    'beginner' => l10n.studentInstructorLevelBeginner,
    'intermediate' => l10n.studentInstructorLevelIntermediate,
    'advanced' => l10n.studentInstructorLevelAdvanced,
    _ => null,
  };

  /// Không show message server; 404 có câu riêng
  static String failure(AppLocalizations l10n, Failure failure) =>
      switch (failure) {
        NetworkFailure() => networkFailureText(l10n, failure),
        UnauthorizedFailure() => l10n.studentSessionExpired,
        ServerFailure(statusCode: 404) ||
        ServerFailure(statusCode: 400) => l10n.studentInstructorNotFound,
        _ => l10n.errorUnknown,
      };
}
