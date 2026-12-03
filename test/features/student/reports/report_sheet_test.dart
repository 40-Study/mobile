import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/presentation/report/report_sheet.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements ReportsRepository {}

void main() {
  group('showReportSheet', () {
    late _Repo repo;

    setUpAll(() {
      registerFallbackValue(ReportTargetType.course);
      registerFallbackValue(ReportReason.spam);
    });
    setUp(() {
      repo = _Repo();
      GetIt.instance.registerSingleton<ReportsRepository>(repo);
    });
    tearDown(() => GetIt.instance.reset());

    Future<AppLocalizations> open(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showReportSheet(
                  context,
                  type: ReportTargetType.discussion,
                  id: 'd1',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.text('open')))!;
    }

    void stub(ApiResult<void> result) => when(
      () => repo.create(
        type: any(named: 'type'),
        id: any(named: 'id'),
        reason: any(named: 'reason'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) async => result);

    testWidgets('should close and show sent toast after submit', (
      tester,
    ) async {
      stub(const Result.success(null));
      final l10n = await open(tester);
      expect(find.text(l10n.studentReportTitleDiscussion), findsOneWidget);
      await tester.tap(find.byKey(const Key('report-submit')));
      await tester.pump();
      verifyNever(
        () => repo.create(
          type: any(named: 'type'),
          id: any(named: 'id'),
          reason: any(named: 'reason'),
          description: any(named: 'description'),
        ),
      );
      await tester.tap(find.byKey(const Key('report-reason-spam')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('report-submit')));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.text(l10n.studentReportSent), findsOneWidget);
      verify(
        () => repo.create(
          type: ReportTargetType.discussion,
          id: 'd1',
          reason: ReportReason.spam,
          description: '',
        ),
      ).called(1);
    });

    testWidgets('should show duplicate notice instead of form', (tester) async {
      stub(
        const Result.failure(
          ServerFailure(code: reportDuplicateCode, statusCode: 400),
        ),
      );
      final l10n = await open(tester);
      await tester.tap(find.byKey(const Key('report-reason-other')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('report-submit')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentReportDuplicate), findsOneWidget);
      expect(find.byKey(const Key('report-description')), findsNothing);
      await tester.tap(find.text(l10n.close));
      await tester.pumpAndSettle();
      expect(find.byType(ReportSheet), findsNothing);
      expect(find.text(l10n.studentReportSent), findsNothing);
    });
  });
}
