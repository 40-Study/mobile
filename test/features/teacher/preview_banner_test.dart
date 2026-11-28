import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_preview_api.dart';
import 'package:study/features/teacher/presentation/teacher_shell.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_preview_banner.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';

import '../../support/screen_fixtures.dart';
import '../../support/teacher_screen_fixtures.dart';

final _banner = find.text('Dữ liệu mẫu · Chỉ xem giao diện');

// Mở tab Khóa học rồi push màn chi tiết khóa đầu tiên
Future<void> _openFirstCourse(WidgetTester tester, String title) async {
  await tester.tap(find.text('Khóa học').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(title).first);
  await tester.pumpAndSettle();
}

Future<void> _pumpShell(WidgetTester tester, TeacherApi api) async {
  final workplace = TeacherFixtureWorkplace(api);
  addTearDown(workplace.dispose);
  await pumpScreenFixture(tester, TeacherShell(api: api, workplace: workplace));
}

class _Page extends StatelessWidget {
  const _Page(this.depth);
  final int depth;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Trang $depth')),
    body: TextButton(
      onPressed: () => teacherPush<void>(context, _Page(depth + 1)),
      child: Text('Mở ${depth + 1}'),
    ),
  );
}

void main() {
  group('TeacherShell', () {
    setUp(setUpScreenFixtures);
    tearDown(() => GetIt.instance.reset());

    testWidgets('preview should keep banner on pushed course detail', (
      tester,
    ) async {
      await _pumpShell(tester, TeacherPreviewApi());
      expect(_banner, findsOneWidget);
      await _openFirstCourse(tester, 'Python cho người mới bắt đầu');
      expect(find.text('Quản lý khóa cá nhân'), findsWidgets);
      expect(_banner, findsOneWidget);
      expect(tester.takeException(), isNull);
      await disposeScreenFixture(tester);
    });

    testWidgets('real api should not show banner on shell or pushed screen', (
      tester,
    ) async {
      await _pumpShell(tester, TeacherFixtureApi());
      expect(_banner, findsNothing);
      await _openFirstCourse(tester, 'Toán tư duy cho học sinh lớp 6');
      expect(find.text('Quản lý khóa cá nhân'), findsWidgets);
      expect(_banner, findsNothing);
      await disposeScreenFixture(tester);
    });
  });

  group('teacherRoute', () {
    for (final enabled in [true, false]) {
      testWidgets('nested push should ${enabled ? '' : 'not '}show banner '
          'when preview is $enabled', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: TeacherPreviewScope(enabled: enabled, child: const _Page(0)),
          ),
        );
        await tester.tap(find.text('Mở 1'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mở 2'));
        await tester.pumpAndSettle();
        expect(find.text('Trang 2'), findsOneWidget);
        expect(_banner, enabled ? findsOneWidget : findsNothing);
      });
    }
  });

  group('TeacherPreviewBanner', () {
    testWidgets('should show English label when locale is en', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(body: TeacherPreviewBanner()),
        ),
      );
      expect(find.text('Sample data · UI preview only'), findsOneWidget);
      expect(_banner, findsNothing);
    });
  });
}
