import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_earnings_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_alert_thresholds_screen.dart';

// Câu chặn ghi của TeacherPreviewApi (không gọi BE thật)
const _previewWrite =
    'Dữ liệu mẫu chỉ dùng để xem giao diện, không lưu thay đổi.';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

void main() {
  testWidgets('preview bank form should show the preview write text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(TeacherEarningsScreen(api: TeacherPreviewApi())),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('teacher_earnings_bank')),
      300,
    );
    await tester.tap(find.byKey(const Key('teacher_earnings_bank')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
    // Form vẫn mở, báo đúng câu chặn ghi
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(_previewWrite), findsOneWidget);
  });

  testWidgets('preview threshold toggle should roll back with preview text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(TeacherAlertThresholdsScreen(api: TeacherPreviewApi())),
    );
    await tester.pumpAndSettle();
    final finder = find.byKey(const Key('teacher_threshold_switch_inactive'));
    final before = tester.widget<Switch>(finder).value;
    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(find.text(_previewWrite), findsOneWidget);
    expect(tester.widget<Switch>(finder).value, before);
  });
}
