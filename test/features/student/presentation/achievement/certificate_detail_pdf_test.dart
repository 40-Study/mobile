import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements CourseRepository {}

const _download = Key('certificate_action_download');
const _newUrl = 'https://s3.example/c.pdf?X-Amz-Signature=new';
final _vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  group('CertificateDetailScreen', () {
    late _Repo repo;
    late List<Uri> launched;

    setUp(() {
      repo = _Repo();
      launched = [];
      GetIt.instance.registerSingleton<CourseRepository>(repo);
    });

    tearDown(() => GetIt.instance.reset());

    Future<void> pump(WidgetTester tester, CertificateModel cert) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: CertificateDetailScreen(
            certificate: cert,
            launcher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapDownload(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(_download));
      await tester.tap(find.byKey(_download));
      await tester.pumpAndSettle();
    }

    testWidgets('should refetch and open new link when pdf link expired', (
      tester,
    ) async {
      when(() => repo.getCertificate('cert-1')).thenAnswer(
        (_) async => CertificateModel(
          id: 'cert-1',
          certificateUrl: _newUrl,
          certificateUrlExpiresAt: DateTime.now().add(
            const Duration(minutes: 15),
          ),
        ),
      );
      await pump(
        tester,
        CertificateModel(
          id: 'cert-1',
          certificateNumber: 'C-1',
          certificateUrl: 'https://s3.example/c.pdf?X-Amz-Signature=old',
          certificateUrlExpiresAt: DateTime.now().subtract(
            const Duration(minutes: 1),
          ),
        ),
      );

      await tapDownload(tester);

      verify(() => repo.getCertificate('cert-1')).called(1);
      expect(launched, [Uri.parse(_newUrl)]);
    });

    testWidgets('should open current link without refetch when still valid', (
      tester,
    ) async {
      await pump(
        tester,
        CertificateModel(
          id: 'cert-1',
          certificateUrl: _newUrl,
          certificateUrlExpiresAt: DateTime.now().add(
            const Duration(minutes: 10),
          ),
        ),
      );

      await tapDownload(tester);

      verifyNever(() => repo.getCertificate(any()));
      expect(launched, [Uri.parse(_newUrl)]);
    });

    testWidgets('should show preparing message when server has no pdf yet', (
      tester,
    ) async {
      when(
        () => repo.getCertificate('cert-1'),
      ).thenAnswer((_) async => const CertificateModel(id: 'cert-1'));
      await pump(tester, const CertificateModel(id: 'cert-1'));

      // Thiếu URL vẫn hiện nút tải để xin link mới
      expect(find.byKey(_download), findsOneWidget);
      await tapDownload(tester);

      expect(launched, isEmpty);
      expect(find.text(_vi.certificatePdfPreparing), findsOneWidget);
    });

    testWidgets('should disable pdf actions with spinner while loading', (
      tester,
    ) async {
      final completer = Completer<CertificateModel>();
      when(
        () => repo.getCertificate('cert-1'),
      ).thenAnswer((_) => completer.future);
      await pump(tester, const CertificateModel(id: 'cert-1'));

      await tester.ensureVisible(find.byKey(_download));
      await tester.tap(find.byKey(_download));
      await tester.pump();

      final download = find.descendant(
        of: find.byKey(_download),
        matching: find.byType(CircularProgressIndicator),
      );
      expect(download, findsOneWidget);
      expect(
        tester
            .widget<InkWell>(
              find.descendant(
                of: find.byKey(_download),
                matching: find.byType(InkWell),
              ),
            )
            .onTap,
        isNull,
      );
      await tester.tap(find.byKey(const Key('certificate_action_print')));
      await tester.pump();
      verify(() => repo.getCertificate('cert-1')).called(1);

      completer.complete(
        CertificateModel(
          id: 'cert-1',
          certificateUrl: _newUrl,
          certificateUrlExpiresAt: DateTime.now().add(
            const Duration(minutes: 15),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(launched, [Uri.parse(_newUrl)]);
    });

    testWidgets('should show load error when refetch fails', (tester) async {
      when(() => repo.getCertificate('cert-1')).thenThrow(Exception('boom'));
      await pump(tester, const CertificateModel(id: 'cert-1'));

      await tapDownload(tester);

      expect(launched, isEmpty);
      expect(find.text(_vi.certificatePdfLoadFailed), findsOneWidget);
    });
  });
}
