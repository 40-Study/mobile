import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';
import 'package:study/features/student/presentation/public_profile/certificate_verify_screen.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import 'fixtures.dart';

class _Repository extends Mock implements PublicProfileRepository {}

Widget _app(String locale, Widget child) => MaterialApp(
  locale: Locale(locale),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: child,
);

void main() {
  late _Repository repository;
  setUp(() => repository = _Repository());

  group('PublicProfileScreen', () {
    for (final locale in ['vi', 'en']) {
      testWidgets('should render profile details in $locale', (tester) async {
        when(() => repository.getProfile('1')).thenAnswer(
          (_) async => Result.success(
            StudentPublicProfile.tryParse(publicProfileJson())!,
          ),
        );
        final cubit = PublicProfileCubit(repository);
        addTearDown(cubit.close);
        await cubit.load('1');
        await tester.pumpWidget(
          _app(
            locale,
            BlocProvider.value(
              value: cubit,
              child: const PublicProfileScreen(userId: '1'),
            ),
          ),
        );
        final handle = tester.ensureSemantics();
        await tester.pumpAndSettle();
        expect(find.text('Learner Name'), findsOneWidget);
        expect(find.text(locale == 'vi' ? 'Cấp 4' : 'Level 4'), findsOneWidget);
        expect(
          find.text(locale == 'vi' ? '120 điểm' : '120 points'),
          findsOneWidget,
        );
        expect(
          find.text(locale == 'vi' ? '3 ngày liên tiếp' : '3-day streak'),
          findsOneWidget,
        );
        expect(
          find.text(locale == 'vi' ? '2 khoá học' : '2 courses'),
          findsOneWidget,
        );
        // Tab Thành tích mặc định
        expect(find.text('First milestone'), findsOneWidget);
        expect(find.text('Algebra'), findsNothing);
        await tester.tap(find.text(locale == 'vi' ? 'Khoá học' : 'Courses'));
        await tester.pumpAndSettle();
        expect(find.text('Algebra'), findsOneWidget);
        expect(find.text('First milestone'), findsNothing);
        await tester.tap(find.text(locale == 'vi' ? 'Hoạt động' : 'Activity'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('public_profile_activity_heatmap')),
          150,
        );
        expect(
          find.bySemanticsLabel(
            RegExp(locale == 'vi' ? r': 5 hoạt động$' : r': 5 activities$'),
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets(
        'should hide all learning data for private profile in $locale',
        (tester) async {
          when(() => repository.getProfile('1')).thenAnswer(
            (_) async => Result.success(
              StudentPublicProfile.tryParse(publicProfileJson(private: true))!,
            ),
          );
          final cubit = PublicProfileCubit(repository);
          addTearDown(cubit.close);
          await cubit.load('1');
          await tester.pumpWidget(
            _app(
              locale,
              BlocProvider.value(
                value: cubit,
                child: const PublicProfileScreen(userId: '1'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Learner Name'), findsOneWidget);
          expect(
            find.text(
              locale == 'vi'
                  ? 'Hồ sơ này ở chế độ riêng tư.'
                  : 'This profile is private.',
            ),
            findsOneWidget,
          );
          expect(find.textContaining('120'), findsNothing);
          expect(find.text('Algebra'), findsNothing);
          expect(find.text('First milestone'), findsNothing);
          expect(
            find.textContaining(locale == 'vi' ? 'Ngày tham gia' : 'Joined:'),
            findsNothing,
          );
          expect(find.byType(TabBar), findsNothing);
        },
      );

      testWidgets('should show empty sections in $locale', (tester) async {
        final json = publicProfileJson()
          ..['featured_achievements'] = <Object?>[]
          ..['completed_courses'] = <Object?>[]
          ..['activity'] = <Object?>[];
        when(() => repository.getProfile('1')).thenAnswer(
          (_) async => Result.success(StudentPublicProfile.tryParse(json)!),
        );
        final cubit = PublicProfileCubit(repository);
        addTearDown(cubit.close);
        await cubit.load('1');
        await tester.pumpWidget(
          _app(
            locale,
            BlocProvider.value(
              value: cubit,
              child: const PublicProfileScreen(userId: '1'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final empty = find.text(
          locale == 'vi' ? 'Chưa có dữ liệu.' : 'No data yet.',
        );
        expect(empty, findsOneWidget);
        await tester.tap(find.text(locale == 'vi' ? 'Khoá học' : 'Courses'));
        await tester.pumpAndSettle();
        expect(empty, findsOneWidget);
        await tester.tap(find.text(locale == 'vi' ? 'Hoạt động' : 'Activity'));
        await tester.pumpAndSettle();
        expect(empty, findsOneWidget);
        expect(
          find.byKey(const ValueKey('public_profile_activity_heatmap')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('public_profile_weekly_minutes')),
          findsNothing,
        );
      });

      testWidgets('should show not found then retry in $locale', (
        tester,
      ) async {
        var calls = 0;
        when(() => repository.getProfile('1')).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.failure(ServerFailure(statusCode: 404))
              : Result.success(
                  StudentPublicProfile.tryParse(publicProfileJson())!,
                ),
        );
        final cubit = PublicProfileCubit(repository);
        addTearDown(cubit.close);
        await cubit.load('1');
        await tester.pumpWidget(
          _app(
            locale,
            BlocProvider.value(
              value: cubit,
              child: const PublicProfileScreen(userId: '1'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            locale == 'vi' ? 'Không tìm thấy hồ sơ.' : 'Profile not found.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text(locale == 'vi' ? 'Thử lại' : 'Try Again'));
        await tester.pumpAndSettle();
        expect(find.text('Learner Name'), findsOneWidget);
        expect(calls, 2);
      });
    }
  });

  group('CertificateVerifyScreen', () {
    for (final locale in ['vi', 'en']) {
      testWidgets(
        'should validate blank then display verified information in $locale',
        (tester) async {
          when(() => repository.verifyCertificate('CERT-001')).thenAnswer(
            (_) async => Result.success(
              CertificateVerification.tryParse(certificateJson())!,
            ),
          );
          final cubit = CertificateVerifyCubit(repository);
          addTearDown(cubit.close);
          await tester.pumpWidget(
            _app(
              locale,
              BlocProvider.value(
                value: cubit,
                child: const CertificateVerifyScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          expect(
            find.text(
              locale == 'vi'
                  ? 'Vui lòng nhập số chứng chỉ.'
                  : 'Enter a certificate number.',
            ),
            findsOneWidget,
          );
          verifyNever(() => repository.verifyCertificate(any()));
          await tester.enterText(find.byType(TextField), 'CERT-001');
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
          expect(
            find.text(
              locale == 'vi' ? 'Chứng chỉ hợp lệ' : 'Valid certificate',
            ),
            findsOneWidget,
          );
          expect(find.text('Learner Name'), findsOneWidget);
          expect(find.text('Algebra'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.textContaining(locale == 'vi' ? 'Ngày cấp:' : 'Issued on:'),
            100,
            // TextField cũng là Scrollable → chỉ định ListView của màn
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(tester.takeException(), isNull);
          await tester.drag(find.byType(ListView), const Offset(0, 500));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'CHANGED');
          await tester.pumpAndSettle();
          expect(find.text('Learner Name'), findsNothing);
        },
      );

      for (final revoked in [false, true]) {
        testWidgets('should show invalid result in $locale revoked=$revoked', (
          tester,
        ) async {
          when(() => repository.verifyCertificate('CERT-001')).thenAnswer(
            (_) async => Result.success(
              CertificateVerification.tryParse(
                certificateJson(valid: false, revoked: revoked),
              )!,
            ),
          );
          final cubit = CertificateVerifyCubit(repository);
          addTearDown(cubit.close);
          await cubit.verify('CERT-001');
          await tester.pumpWidget(
            _app(
              locale,
              BlocProvider.value(
                value: cubit,
                child: const CertificateVerifyScreen(number: 'CERT-001'),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final text = revoked
              ? (locale == 'vi'
                    ? 'Chứng chỉ này đã bị thu hồi.'
                    : 'This certificate has been revoked.')
              : (locale == 'vi'
                    ? 'Chứng chỉ không hợp lệ hoặc không tìm thấy.'
                    : 'Invalid certificate or certificate not found.');
          expect(find.text(text), findsOneWidget);
          expect(find.text('Learner Name'), findsNothing);
          expect(find.text('Algebra'), findsNothing);
        });
      }

      testWidgets('should retry network failure in $locale', (tester) async {
        var calls = 0;
        when(() => repository.verifyCertificate('CERT-001')).thenAnswer(
          (_) async => calls++ == 0
              ? const Result.failure(NetworkFailure())
              : Result.success(
                  CertificateVerification.tryParse(certificateJson())!,
                ),
        );
        final cubit = CertificateVerifyCubit(repository);
        addTearDown(cubit.close);
        await cubit.verify('CERT-001');
        await tester.pumpWidget(
          _app(
            locale,
            BlocProvider.value(
              value: cubit,
              child: const CertificateVerifyScreen(number: 'CERT-001'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(OutlinedButton), findsOneWidget);
        expect(find.text('Learner Name'), findsNothing);
        await tester.tap(find.byType(OutlinedButton));
        await tester.pumpAndSettle();
        expect(find.text('Learner Name'), findsOneWidget);
        expect(calls, 2);
      });
    }
  });
}
