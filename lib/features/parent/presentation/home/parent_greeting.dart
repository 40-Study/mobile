import 'package:study/l10n/app_localizations.dart';

/// Lời chào theo giờ cho thanh trên Trang chủ phụ huynh.
String getDynamicGreeting(
  AppLocalizations l10n,
  String? fullName, {
  DateTime? now,
}) {
  final hour = (now ?? DateTime.now()).hour;
  final String timeGreeting;
  // 0–4h vẫn là đêm → chào buổi tối
  if (hour >= 5 && hour < 11) {
    timeGreeting = l10n.goodMorning;
  } else if (hour >= 11 && hour < 18) {
    timeGreeting = l10n.goodAfternoon;
  } else {
    timeGreeting = l10n.goodEvening;
  }

  if (fullName == null || fullName.trim().isEmpty) {
    return l10n.parentHomeGreetingFamily(timeGreeting);
  }
  return l10n.parentHomeGreetingName(timeGreeting, fullName.trim());
}
