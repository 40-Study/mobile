import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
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
}
