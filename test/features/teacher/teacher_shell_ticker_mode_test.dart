import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/teacher/presentation/home/teacher_home_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_profile_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';
import 'package:study/features/teacher/presentation/teacher_shell.dart';

import '../../support/screen_fixtures.dart';
import '../../support/teacher_screen_fixtures.dart';

// Tab bị IndexedStack ẩn vẫn giữ state nhưng phải tắt ticker (cảnh mùa)
bool _ticking(WidgetTester tester, Type type) => TickerMode.valuesOf(
  tester.element(find.byType(type, skipOffstage: false)),
).enabled;

void main() {
  setUp(setUpScreenFixtures);
  tearDown(() => GetIt.instance.reset());

  testWidgets('hidden teacher tabs have tickers disabled', (tester) async {
    final api = TeacherFixtureApi();
    await pumpScreenFixture(
      tester,
      TeacherShell(api: api, workplace: TeacherFixtureWorkplace(api)),
    );
    expect(_ticking(tester, TeacherHomeScreen), isTrue);

    await tester.tap(find.byKey(const Key('teacher_nav_1')));
    await tester.pumpAndSettle();
    expect(_ticking(tester, TeacherHomeScreen), isFalse);
    expect(_ticking(tester, TeacherScheduleScreen), isTrue);

    await tester.tap(find.byKey(const Key('teacher_nav_4')));
    await tester.pumpAndSettle();
    expect(_ticking(tester, TeacherHomeScreen), isFalse);
    expect(_ticking(tester, TeacherScheduleScreen), isFalse);
    expect(_ticking(tester, TeacherProfileScreen), isTrue);

    await tester.tap(find.byKey(const Key('teacher_nav_0')));
    await tester.pumpAndSettle();
    expect(_ticking(tester, TeacherHomeScreen), isTrue);
    expect(_ticking(tester, TeacherProfileScreen), isFalse);
    await disposeScreenFixture(tester);
  });
}
