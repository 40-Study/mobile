import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Test host có l10n (vi mặc định) cho widget thành tích/chứng chỉ.
Widget achievementTestApp(Widget child, {Locale locale = const Locale('vi')}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: locale,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}
