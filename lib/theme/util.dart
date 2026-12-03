import 'package:flutter/material.dart';

import 'app_tokens.dart';

/// Type scale: Nunito cho display/headline/title, Be Vietnam Pro cho body/label.
TextTheme createTextTheme({required BuildContext context}) {
  final textTheme = Theme.of(context).textTheme;

  TextStyle? display(TextStyle? s, double size, FontWeight w, double h) =>
      s?.copyWith(
        fontFamily: AppFonts.display,
        fontSize: size,
        fontWeight: w,
        height: h,
        letterSpacing: 0,
      );
  TextStyle? body(TextStyle? s, double size, FontWeight w, double h) =>
      s?.copyWith(
        fontFamily: AppFonts.body,
        fontSize: size,
        fontWeight: w,
        height: h,
        letterSpacing: 0,
      );

  return textTheme.copyWith(
    displayLarge: display(textTheme.displayLarge, 48, FontWeight.w900, 1.1),
    displayMedium: display(textTheme.displayMedium, 40, FontWeight.w900, 1.15),
    displaySmall: display(textTheme.displaySmall, 34, FontWeight.w900, 1.2),
    headlineLarge: display(textTheme.headlineLarge, 28, FontWeight.w800, 1.25),
    headlineMedium: display(
      textTheme.headlineMedium,
      24,
      FontWeight.w800,
      1.25,
    ),
    headlineSmall: display(textTheme.headlineSmall, 20, FontWeight.w800, 1.3),
    titleLarge: display(textTheme.titleLarge, 18, FontWeight.w800, 1.35),
    titleMedium: display(textTheme.titleMedium, 16, FontWeight.w800, 1.4),
    // titleSmall dùng body font: hay nằm trong dòng danh sách dày chữ
    titleSmall: body(textTheme.titleSmall, 14, FontWeight.w600, 1.4),
    bodyLarge: body(textTheme.bodyLarge, 16, FontWeight.w400, 1.5),
    bodyMedium: body(textTheme.bodyMedium, 14, FontWeight.w400, 1.5),
    bodySmall: body(textTheme.bodySmall, 12, FontWeight.w400, 1.45),
    labelLarge: body(textTheme.labelLarge, 14, FontWeight.w600, 1.3),
    labelMedium: body(textTheme.labelMedium, 12, FontWeight.w600, 1.3),
    labelSmall: body(textTheme.labelSmall, 11, FontWeight.w600, 1.3),
  );
}
