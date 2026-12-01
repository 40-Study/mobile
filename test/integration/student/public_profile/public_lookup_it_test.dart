@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';
import 'package:study/features/student/presentation/public_profile/certificate_verify_screen.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

void main() {
  _layoutCases();
  group('PublicProfileScreen', () {
    for (final count in [0, 1, 20, 1001]) {
      testWidgets('should render HTTP profile with $count achievements', (
        tester,
      ) async {
        final backend = FakeBackend();
        backend.reply(
          'GET',
          '/api/users/student/public-profile',
          200,
          ok({
            'user_id': 'student',
            'full_name': 'Học sinh 🏆 <script>',
            'is_private': false,
            'featured_achievements': List.generate(
              count,
              (i) => {'id': '$i', 'name': 'Milestone $i'},
            ),
          }),
        );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = PublicProfileCubit(DioPublicProfileRepository(dio));
        addTearDown(cubit.close);
        await tester.runAsync(() => cubit.load('student'));
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const PublicProfileScreen(userId: 'student'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Học sinh 🏆 <script>'), findsOneWidget);
        expect(cubit.state.data!.achievements, hasLength(count));
        if (count > 0) expect(find.text('Milestone 0'), findsOneWidget);
        expect(
          backend.callsTo('GET', '/api/users/student/public-profile'),
          hasLength(1),
        );
        expect(backend.requests.single.queryParameters, isEmpty);
        expectNoRenderErrors(tester);
      });
    }
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets('should recover profile UI after HTTP $status', (
        tester,
      ) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/users/student/public-profile',
            status,
            err('QA_ERROR'),
          );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = PublicProfileCubit(DioPublicProfileRepository(dio));
        addTearDown(cubit.close);
        await tester.runAsync(() => cubit.load('student'));
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const PublicProfileScreen(userId: 'student'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(PublicProfileScreen)),
        )!;
        expect(find.text(l10n.tryAgainButton), findsOneWidget);
        backend.reply(
          'GET',
          '/api/users/student/public-profile',
          200,
          ok({
            'user_id': 'student',
            'full_name': 'Recovered',
            'is_private': true,
            'stats': {'total_points': 999},
          }),
        );
        final completed = cubit.stream.firstWhere(
          (s) => s.status == PublicLookupStatus.success,
        );
        await tester.runAsync(() async {
          await tester.tap(find.text(l10n.tryAgainButton));
          await completed;
        });
        await tester.pumpAndSettle();
        expect(find.text('Recovered'), findsOneWidget);
        expect(find.text(l10n.studentPublicProfilePrivate), findsOneWidget);
        expect(find.textContaining('999'), findsNothing);
        expect(
          backend.callsTo('GET', '/api/users/student/public-profile'),
          hasLength(2),
        );
      });
    }
  });
  group('CertificateVerifyScreen', () {
    for (final revoked in [false, true]) {
      testWidgets('should verify HTTP certificate with revoked=$revoked', (
        tester,
      ) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/certificates/verify/CERT-001',
            200,
            ok({
              'valid': true,
              'revoked': revoked,
              'certificate_number': 'CERT-001',
              'user_name': 'QA Learner',
              'course_name': 'QA Course',
            }),
          );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = CertificateVerifyCubit(DioPublicProfileRepository(dio));
        addTearDown(cubit.close);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: const CertificateVerifyScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CertificateVerifyScreen)),
        )!;
        await tester.enterText(find.byType(TextField), '  CERT-001\u200B  ');
        final completed = cubit.stream.firstWhere(
          (s) => s.status == PublicLookupStatus.success,
        );
        await tester.runAsync(() async {
          await tester.tap(find.text(l10n.studentCertVerifySubmit));
          await completed;
        });
        await tester.pumpAndSettle();
        expect(
          find.text(
            revoked
                ? l10n.studentCertVerifyRevoked
                : l10n.studentCertVerifyValid,
          ),
          findsOneWidget,
        );
        expect(
          find.text('QA Learner'),
          revoked ? findsNothing : findsOneWidget,
        );
        expect(
          backend.callsTo('GET', '/api/certificates/verify/CERT-001'),
          hasLength(1),
        );
        expect(backend.requests.single.data, isNull);
      });
    }
  });
}

void _layoutCases() {
  for (final certificate in [false, true]) {
    final name = certificate
        ? 'CertificateVerifyScreen'
        : 'PublicProfileScreen';
    group(name, () {
      testWidgets(
        'should render $name across student viewports scales themes and locales',
        (tester) async {
          final backend = FakeBackend()
            ..reply(
              'GET',
              '/api/users/student/public-profile',
              200,
              ok({
                'user_id': 'student',
                'full_name': 'Tên học sinh 🏆 <script>',
                'is_private': false,
                'stats': {'total_points': 1000000000},
              }),
            )
            ..reply(
              'GET',
              '/api/certificates/verify/CERT-001',
              200,
              ok({
                'valid': true,
                'certificate_number': 'CERT-001',
                'user_name': 'Học sinh',
                'course_name': 'Khóa học 📚',
              }),
            );
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final repository = DioPublicProfileRepository(dio);
          final profile = PublicProfileCubit(repository);
          final verify = CertificateVerifyCubit(repository);
          addTearDown(profile.close);
          addTearDown(verify.close);
          await tester.runAsync(
            () => certificate
                ? verify.verify('CERT-001')
                : profile.load('student'),
          );
          for (final viewport in kStudentViewports.entries) {
            for (final scale in [1.0, 1.3, 2.0]) {
              for (final language in ['vi', 'en']) {
                for (final dark in [false, true]) {
                  setViewport(tester, viewport.value, textScale: scale);
                  final Widget child = certificate
                      ? BlocProvider.value(
                          value: verify,
                          child: const CertificateVerifyScreen(
                            number: 'CERT-001',
                          ),
                        )
                      : BlocProvider.value(
                          value: profile,
                          child: const PublicProfileScreen(userId: 'student'),
                        );
                  await tester.pumpWidget(
                    KeyedSubtree(
                      key: UniqueKey(),
                      child: studentApp(
                        child,
                        locale: Locale(language),
                        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                  expect(find.byType(Scaffold), findsOneWidget);
                  expect(
                    tester.takeException(),
                    isNull,
                    reason:
                        '$name ${viewport.key} scale=$scale locale=$language dark=$dark',
                  );
                }
              }
            }
          }
          expect(backend.requests, hasLength(1));
          expect(backend.requests.single.method, 'GET');
        },
      );
    });
  }
}
