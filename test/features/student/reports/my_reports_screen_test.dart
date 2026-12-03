import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/presentation/report/my_reports_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements ReportsRepository {}

final _report = StudentReport(
  id: 'r1',
  type: ReportTargetType.user,
  reason: ReportReason.harassment,
  status: ReportStatus.resolved,
  adminNotes: 'Warned the user',
  createdAt: DateTime(2026, 11, 28),
);

void main() {
  group('MyReportsScreen', () {
    late _Repo repo;
    setUp(() {
      repo = _Repo();
      GetIt.instance.registerSingleton<ReportsRepository>(repo);
    });
    tearDown(() => GetIt.instance.reset());

    Future<AppLocalizations> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const MyReportsScreen(),
        ),
      );
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.byType(MyReportsScreen)))!;
    }

    testWidgets('should show empty state when no reports', (tester) async {
      when(() => repo.myReports()).thenAnswer(
        (_) async => const Result.success(
          StudentReportPage(items: [], total: 0, page: 1),
        ),
      );
      final l10n = await pump(tester);
      expect(find.text(l10n.studentMyReportsEmpty), findsOneWidget);
    });

    testWidgets('should list report and open detail with admin reply', (
      tester,
    ) async {
      when(() => repo.myReports()).thenAnswer(
        (_) async => Result.success(
          StudentReportPage(items: [_report], total: 1, page: 1),
        ),
      );
      when(
        () => repo.getReport('r1'),
      ).thenAnswer((_) async => Result.success(_report));
      final l10n = await pump(tester);
      expect(find.text(l10n.studentReportTypeUser), findsOneWidget);
      expect(find.text(l10n.studentReportStatusResolved), findsOneWidget);
      await tester.tap(find.text(l10n.studentReportTypeUser));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentReportAdminReply), findsOneWidget);
      expect(find.text('Warned the user'), findsOneWidget);
      verify(() => repo.getReport('r1')).called(1);
    });
  });
}
