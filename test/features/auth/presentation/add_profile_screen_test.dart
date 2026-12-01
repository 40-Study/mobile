import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/add_profile_screen.dart';
import 'package:study/features/auth/presentation/widgets/widgets.dart';
import 'package:study/features/auth/repository/auth_repository.dart';

class _AuthRepository extends Mock implements AuthRepository {}

const _student = RoleModel(id: 'sr-student', name: 'STUDENT');

void main() {
  group('AddProfileScreen', () {
    testWidgets('should show English success message after adding role', (
      tester,
    ) async {
      final repo = _AuthRepository();
      when(() => repo.getSystemRoles()).thenAnswer((_) async => [_student]);
      when(() => repo.getProfiles()).thenAnswer((_) async => []);
      when(
        () => repo.createProfile(systemRoleId: 'sr-student'),
      ).thenAnswer((_) async => const ProfileModel(id: 'usr-1'));

      await tester.pumpWidget(
        RepositoryProvider<AuthRepository>.value(
          value: repo,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<bool>(
                    builder: (_) => const AddProfileScreen(),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AddProfileRoleCard));
      await tester.pump();

      expect(find.textContaining('Added role '), findsOneWidget);
      expect(find.textContaining('Đã thêm vai trò'), findsNothing);
    });
  });
}
