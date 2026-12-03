import 'package:study/l10n/app_localizations.dart';

/// "Chào buổi sáng/chiều/tối" theo giờ; 0–4h vẫn là đêm → buổi tối.
String parentTimeGreeting(AppLocalizations l10n, {DateTime? now}) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 5 && hour < 11) return l10n.goodMorning;
  if (hour >= 11 && hour < 18) return l10n.goodAfternoon;
  return l10n.goodEvening;
}

/// Lời chào theo giờ cho thanh trên Trang chủ phụ huynh.
String getDynamicGreeting(
  AppLocalizations l10n,
  String? fullName, {
  DateTime? now,
}) {
  final timeGreeting = parentTimeGreeting(l10n, now: now);
  if (fullName == null || fullName.trim().isEmpty) {
    return l10n.parentHomeGreetingFamily(timeGreeting);
  }
  return l10n.parentHomeGreetingName(timeGreeting, fullName.trim());
}
