import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/theme/style.dart';
import 'package:study/theme/util.dart';

/// Pump widget phụ huynh: locale vi, theme teal, cỡ màn [width]×800,
/// chữ phóng [textScale]. Trả về sau khi settle.
Future<void> pumpParentWidget(
  WidgetTester tester,
  Widget child, {
  double width = 390,
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Builder(
        builder: (context) {
          final base = MaterialTheme(createTextTheme(context: context));
          return Theme(
            data: brightness == Brightness.dark ? base.dark() : base.light(),
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: ParentTheme(child: child),
            ),
          );
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Ma trận 360/390 × chữ 1/2 cho test không tràn.
const parentLayoutMatrix = [
  (360.0, 1.0),
  (360.0, 2.0),
  (390.0, 1.0),
  (390.0, 2.0),
];
