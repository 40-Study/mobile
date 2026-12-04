import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/add_profile_role_card.dart';
import 'package:study/features/auth/presentation/widgets/role_option_tile.dart';
import 'package:study/features/parent/presentation/profile/widgets/profile_card.dart';
import 'package:study/l10n/app_localizations.dart';

Future<BuildContext> _context(WidgetTester tester) async {
  late BuildContext ctx;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (c) {
          ctx = c;
          return const SizedBox();
        },
      ),
    ),
  );
  return ctx;
}

void main() {
  group('RoleUtils.roleLabel', () {
    testWidgets('should translate raw role code display names', (tester) async {
      final ctx = await _context(tester);
      expect(
        RoleUtils.roleLabel(ctx, roleName: 'STUDENT', displayName: 'STUDENT'),
        'Học sinh',
      );
      expect(
        RoleUtils.roleLabel(
          ctx,
          roleName: 'ORG_TEACHER',
          displayName: 'ORG_TEACHER - Học viện CNTT XYZ',
        ),
        'Giáo viên · Học viện CNTT XYZ',
      );
      expect(
        RoleUtils.roleLabel(
          ctx,
          roleName: 'ORG_OWNER',
          organizationName: 'Trung tâm ABC',
        ),
        'Chủ tổ chức · Trung tâm ABC',
      );
    });

    testWidgets('should keep custom display name', (tester) async {
      final ctx = await _context(tester);
      expect(
        RoleUtils.roleLabel(ctx, roleName: 'TEACHER', displayName: 'Cô Lan'),
        'Cô Lan',
      );
    });
  });

  group('org roles', () {
    testWidgets('should label org staff roles distinctly from owner', (
      tester,
    ) async {
      final ctx = await _context(tester);
      expect(RoleUtils.labelOf(ctx, 'ORG_OWNER'), 'Chủ tổ chức');
      expect(RoleUtils.labelOf(ctx, 'ORG_ADMIN'), 'Quản trị tổ chức');
      expect(RoleUtils.labelOf(ctx, 'ORG_ACADEMIC'), 'Giáo vụ');
      expect(RoleUtils.labelOf(ctx, 'ORG_ACCOUNTANT'), 'Kế toán');
      expect(RoleUtils.labelOf(ctx, 'ORG_CUSTOM'), 'Tổ chức');
      expect(RoleUtils.labelOf(ctx, 'SYSTEM_ADMIN'), 'Quản trị viên');
      expect(
        RoleUtils.roleLabel(
          ctx,
          roleName: 'ORG_ACCOUNTANT',
          displayName: 'ORG_ACCOUNTANT - Trung tâm ABC',
        ),
        'Kế toán · Trung tâm ABC',
      );
      for (final role in ['ORG_ADMIN', 'ORG_ACADEMIC', 'ORG_ACCOUNTANT']) {
        expect(
          RoleUtils.descriptionOf(ctx, role),
          isNot(RoleUtils.descriptionOf(ctx, 'ORG_OWNER')),
          reason: role,
        );
      }
    });

    test('should give org staff roles their own icons', () {
      final owner = RoleUtils.getIcon('ORG_OWNER');
      final icons = {
        for (final r in ['ORG_ADMIN', 'ORG_ACADEMIC', 'ORG_ACCOUNTANT'])
          RoleUtils.getIcon(r),
      };
      expect(icons, hasLength(3));
      expect(icons, isNot(contains(owner)));
      expect(icons, isNot(contains(RoleUtils.getIcon('SYSTEM_ADMIN'))));
    });

    testWidgets('should scope capabilities to each org role', (tester) async {
      final ctx = await _context(tester);
      final l10n = AppLocalizations.of(ctx)!;
      List<String> caps(String role) =>
          roleCapabilities(l10n, role).map((c) => c.label).toList();
      expect(caps('ORG_ADMIN'), caps('ORG_OWNER'));
      expect(caps('ORG_ACADEMIC'), contains(l10n.authCapOrgStudents));
      expect(caps('ORG_ACCOUNTANT'), contains(l10n.authCapOrgFinance));
      expect(caps('ORG_ACCOUNTANT'), isNot(contains(l10n.authCapOrgStaff)));
    });
  });

  group('custom role names', () {
    testWidgets('should not treat custom "ADMIN" role as system admin', (
      tester,
    ) async {
      final ctx = await _context(tester);
      expect(RoleUtils.labelOf(ctx, 'ADMIN'), 'ADMIN');
      expect(RoleUtils.labelOf(ctx, 'CO_OWNER'), 'CO_OWNER');
      expect(RoleUtils.descriptionOf(ctx, 'ADMIN'), isEmpty);
      expect(RoleUtils.descriptionOf(ctx, 'ORG_CUSTOM'), isEmpty);
      expect(RoleUtils.descriptionOf(ctx, 'SYSTEM_ADMIN'), 'Quản trị hệ thống');
      expect(RoleUtils.getIcon('ADMIN'), Icons.person_outline);
      expect(RoleUtils.getIcon('ORG_CUSTOM'), Icons.domain_outlined);
      expect(
        RoleUtils.getIcon('SYSTEM_ADMIN'),
        Icons.admin_panel_settings_outlined,
      );
    });

    test('should allow only known role names or organization-type roles', () {
      for (final role in [
        'STUDENT',
        'student',
        'TEACHER',
        'TEACHER_APPLICANT',
        'PARENT',
        'ORG_OWNER',
        'ORG_ADMIN',
        'ORG_ACADEMIC',
        'ORG_ACCOUNTANT',
        'ORG_TEACHER',
        'ORG_STUDENT',
      ]) {
        expect(RoleUtils.isAllowedRole(role), isTrue, reason: role);
      }
      for (final role in ['SYSTEM_ADMIN', 'ADMIN', 'STUDENT_ADMIN', 'ORGX']) {
        expect(RoleUtils.isAllowedRole(role), isFalse, reason: role);
      }
      expect(RoleUtils.isAllowedRole('Thu ngân', type: 'organization'), isTrue);
      expect(RoleUtils.getSortOrder('ORG_ACCOUNTANT'), 3);
      expect(RoleUtils.getSortOrder('Thu ngân', type: 'organization'), 3);
      expect(RoleUtils.getSortOrder('STUDENT_ADMIN'), 99);
      expect(RoleUtils.getSortOrder('ORG_STUDENT'), 0);
    });
  });

  group('profileRoleLabel', () {
    testWidgets('should translate org staff role codes', (tester) async {
      final l10n = AppLocalizations.of(await _context(tester))!;
      String label(String role) =>
          profileRoleLabel(l10n, ProfileModel(id: 'p', roleName: role));
      expect(label('ORG_OWNER'), 'Tổ chức');
      expect(label('ORG_ADMIN'), 'Quản trị tổ chức');
      expect(label('ORG_ACADEMIC'), 'Giáo vụ');
      expect(label('ORG_ACCOUNTANT'), 'Kế toán');
    });
  });

  group('AddProfileRoleCard', () {
    testWidgets('should show l10n subtitle for org staff roles', (
      tester,
    ) async {
      for (final (role, label, subtitle) in [
        ('ORG_ADMIN', 'Quản trị tổ chức', 'Quản trị tổ chức cùng chủ tổ chức'),
        (
          'ORG_ACADEMIC',
          'Giáo vụ',
          'Khoá học, lớp, lịch và học viên của tổ chức',
        ),
        (
          'ORG_ACCOUNTANT',
          'Kế toán',
          'Tài chính, phí sàn và báo cáo của tổ chức',
        ),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: AddProfileRoleCard(
                role: RoleModel(id: role, name: role),
                onTap: null,
              ),
            ),
          ),
        );
        expect(find.text(label), findsOneWidget, reason: role);
        expect(find.text(subtitle), findsOneWidget, reason: role);
      }
    });
  });
}
