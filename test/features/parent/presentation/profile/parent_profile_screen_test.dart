import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/profile/parent_profile_screen.dart';

import '../../../../support/screen_fixtures.dart';

const _an = UserModel(id: 'c1', email: 'an@example.com', fullName: 'Nguyễn An');
const _parent = ProfileModel(
  id: 'p',
  roleName: 'PARENT',
  systemRoleId: 'parent-role',
  displayName: 'Phụ huynh',
);
const _teacher = ProfileModel(
  id: 't',
  roleName: 'TEACHER',
  systemRoleId: 'teacher-role',
  displayName: 'Giáo viên',
);

void main() {
  group('ParentProfileScreen', () {
    setUp(setUpScreenFixtures);
    tearDown(() => GetIt.instance.reset());

    testWidgets('should list children, link row and general rows', (
      tester,
    ) async {
      when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
      await pumpScreenFixture(tester, const ParentProfileScreen());

      expect(find.text('Con của bạn'), findsOneWidget);
      expect(find.byKey(const Key('parent_account_child_c1')), findsOneWidget);
      expect(
        find.byKey(const Key('parent_account_link_child')),
        findsOneWidget,
      );
      for (final key in [
        'parent_account_messages',
        'parent_account_settings',
        'parent_account_help',
        'logout_tile',
      ]) {
        await tester.scrollUntilVisible(find.byKey(Key(key)), 200);
        expect(find.byKey(Key(key)), findsOneWidget);
      }
      // Chỉ 1 hồ sơ → không có Chuyển hồ sơ
      expect(
        find.byKey(const Key('parent_account_switch_profile')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await disposeScreenFixture(tester);
    });

    testWidgets('should show linked child count in hero', (tester) async {
      when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
      await pumpScreenFixture(tester, const ParentProfileScreen());

      expect(find.byKey(const Key('parent_tab_hero')), findsOneWidget);
      expect(find.text('1 con đã liên kết'), findsOneWidget);
      expect(
        find.byKey(const Key('parent_account_edit_profile')),
        findsOneWidget,
      );
    });

    for (final width in [360.0, 390.0]) {
      testWidgets('should not overflow at ${width.toInt()}px x2', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
        await pumpScreenFixture(
          tester,
          const ParentProfileScreen(),
          size: Size(width, 800),
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('should open child detail and link child screens', (
      tester,
    ) async {
      when(() => auth.getChildren()).thenAnswer((_) async => [_an]);
      await pumpScreenFixture(tester, const ParentProfileScreen());

      await tester.tap(find.byKey(const Key('parent_account_child_c1')));
      await tester.pumpAndSettle();
      expect(find.byType(ChildDetailScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('parent_account_link_child')));
      await tester.pumpAndSettle();
      expect(find.byType(AddChildScreen), findsOneWidget);
      await disposeScreenFixture(tester);
    });

    testWidgets('should show switch profile row when more than one role', (
      tester,
    ) async {
      when(
        () => auth.getProfiles(),
      ).thenAnswer((_) async => [_parent, _teacher]);
      await pumpScreenFixture(tester, const ParentProfileScreen());

      final row = find.byKey(const Key('parent_account_switch_profile'));
      await tester.scrollUntilVisible(row, 200);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('parent_account_profile_t')), findsOneWidget);
      await disposeScreenFixture(tester);
    });

    testWidgets('should confirm before logout', (tester) async {
      await pumpScreenFixture(tester, const ParentProfileScreen());

      await tester.scrollUntilVisible(
        find.byKey(const Key('logout_tile')),
        200,
      );
      await tester.tap(find.byKey(const Key('logout_tile')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('logout_confirm')), findsOneWidget);
      await tester.tap(find.byKey(const Key('logout_cancel')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('logout_confirm')), findsNothing);
      await disposeScreenFixture(tester);
    });
  });
}
