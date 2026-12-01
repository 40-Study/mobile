@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/change_password_screen.dart';
import 'package:study/features/auth/presentation/widgets/security/devices_list.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../integration/student/support/student_it_harness.dart';

class _Auth extends Mock implements AuthRepository {}

void main() {
  group('ChangePasswordScreen', () {
    for (final language in ['vi', 'en']) {
      for (final invalid in ['short', 'mismatch', 'missing-old']) {
        testWidgets('should reject $invalid password input in $language', (
          tester,
        ) async {
          final auth = _Auth();
          await tester.pumpWidget(
            RepositoryProvider<AuthRepository>.value(
              value: auth,
              child: studentApp(
                const ChangePasswordScreen(),
                locale: Locale(language),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final fields = find.byType(TextFormField);
          await tester.enterText(
            fields.at(0),
            invalid == 'missing-old' ? '' : 'Old-QA-123',
          );
          await tester.enterText(
            fields.at(1),
            invalid == 'short' ? '1234567' : 'New-QA-123',
          );
          await tester.enterText(
            fields.at(2),
            invalid == 'mismatch'
                ? 'Other-QA-123'
                : invalid == 'short'
                ? '1234567'
                : 'New-QA-123',
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ChangePasswordScreen)),
          )!;
          await tester.ensureVisible(find.byType(FilledButton));
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          final expected = invalid == 'short'
              ? l10n.errorPasswordTooShort
              : invalid == 'mismatch'
              ? l10n.errorPasswordMismatch
              : l10n.errorRequired;
          expect(find.text(expected), findsOneWidget);
          verifyZeroInteractions(auth);
        });
      }
    }
    testWidgets(
      'should mask all passwords and toggle only the selected field',
      (tester) async {
        await tester.pumpWidget(
          RepositoryProvider<AuthRepository>.value(
            value: _Auth(),
            child: studentApp(const ChangePasswordScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester
              .widgetList<TextField>(find.byType(TextField))
              .every((w) => w.obscureText),
          isTrue,
        );
        await tester.tap(find.byIcon(Icons.visibility_off_outlined).first);
        await tester.pump();
        expect(
          tester
              .widgetList<TextField>(find.byType(TextField))
              .map((w) => w.obscureText),
          [false, true, true],
        );
      },
    );
    testWidgets('should localize revoke-others option in English', (
      tester,
    ) async {
      await tester.pumpWidget(
        RepositoryProvider<AuthRepository>.value(
          value: _Auth(),
          child: studentApp(
            const ChangePasswordScreen(),
            locale: const Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Đăng xuất khỏi các thiết bị khác'), findsNothing);
      expect(
        find.text('Tất cả các phiên đăng nhập khác sẽ bị đăng xuất'),
        findsNothing,
      );
      expect(find.text('Sign out of other devices'), findsOneWidget);
    });
  });
  group('DevicesList', () {
    for (final count in [0, 1, 20, 1001]) {
      testWidgets(
        'should render $count devices and avoid inventing device identity',
        (tester) async {
          var refreshes = 0;
          final devices = List.generate(
            count,
            (i) => DeviceModel(
              deviceId: '$i',
              deviceName: i == 0 ? null : 'QA Device $i',
              loggedInAt: 'invalid',
            ),
          );
          await tester.pumpWidget(
            studentApp(
              Scaffold(
                body: SingleChildScrollView(
                  child: DevicesList(
                    devices: devices,
                    isLoading: false,
                    onRefresh: () => refreshes++,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(DevicesList)),
          )!;
          if (count == 0) {
            expect(find.text(l10n.noDevices), findsOneWidget);
            await tester.tap(find.text(l10n.reload));
            expect(refreshes, 1);
          } else {
            expect(find.text(l10n.unknownDevice), findsOneWidget);
            expect(find.text('QA Device 0'), findsNothing);
          }
          expectNoRenderErrors(tester);
        },
      );
    }
    testWidgets('should show loading before revealing any device', (
      tester,
    ) async {
      await tester.pumpWidget(
        studentApp(
          Scaffold(
            body: DevicesList(
              devices: const [
                DeviceModel(deviceId: '1', deviceName: 'Hidden until loaded'),
              ],
              isLoading: true,
              onRefresh: () {},
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Hidden until loaded'), findsNothing);
    });
  });
}
