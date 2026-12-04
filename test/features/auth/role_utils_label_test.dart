import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/role_option_tile.dart';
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
}
