import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_assistant_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_edit_screen.dart';
import 'package:study/features/student/presentation/portfolio/portfolio_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../support/student_portfolio_fixtures.dart';

class _Repo extends Mock implements PortfolioRepository {}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

AppLocalizations _l10n(WidgetTester tester, Type type) =>
    AppLocalizations.of(tester.element(find.byType(type)))!;

void main() {
  setUpAll(() => registerFallbackValue(const PortfolioDocument()));
  tearDown(() => GetIt.instance.reset());

  group('PortfolioScreen', () {
    testWidgets('should show create action when nothing saved', (tester) async {
      GetIt.instance.registerSingleton<PortfolioRepository>(
        FakePortfolioRepository(document: null),
      );
      await tester.pumpWidget(_app(const PortfolioScreen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PortfolioScreen);
      expect(find.text(l10n.studentPortfolioCreate), findsOneWidget);
      await tester.tap(find.text(l10n.studentPortfolioCreate));
      await tester.pumpAndSettle();
      // Bản nháp điền sẵn họ tên từ evidence
      expect(find.byType(PortfolioEditScreen), findsOneWidget);
      expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
    });
  });

  group('PortfolioEditScreen', () {
    late _Repo repo;
    setUp(() {
      repo = _Repo();
      GetIt.instance.registerSingleton<PortfolioRepository>(repo);
    });

    testWidgets('should save edited headline and return saved document', (
      tester,
    ) async {
      when(() => repo.save(any())).thenAnswer(
        (inv) async =>
            Result.success(inv.positionalArguments.first as PortfolioDocument),
      );
      PortfolioDocument? popped;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                popped = await Navigator.of(context).push<PortfolioDocument>(
                  MaterialPageRoute(
                    builder: (_) =>
                        const PortfolioEditScreen(initial: samplePortfolio),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PortfolioEditScreen);
      await tester.enterText(
        find.byKey(const Key('portfolio-headline')),
        'Mới',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('portfolio-save')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentPortfolioSaved), findsOneWidget);
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();
      expect(popped?.headline, 'Mới');
    });

    testWidgets('should ask before leaving with unsaved changes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push<PortfolioDocument>(
                MaterialPageRoute(
                  builder: (_) =>
                      const PortfolioEditScreen(initial: samplePortfolio),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PortfolioEditScreen);
      await tester.enterText(find.byKey(const Key('portfolio-headline')), 'X');
      await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
      await tester.pumpAndSettle();
      expect(find.text(l10n.studentPortfolioDiscardTitle), findsOneWidget);
      await tester.tap(find.text(l10n.studentPortfolioKeepEditing));
      await tester.pumpAndSettle();
      expect(find.byType(PortfolioEditScreen), findsOneWidget);
      verifyNever(() => repo.save(any()));
    });
  });

  group('PortfolioAssistantScreen', () {
    testWidgets('should lock input and show refresh time when out of quota', (
      tester,
    ) async {
      final repo = _Repo();
      GetIt.instance.registerSingleton<PortfolioRepository>(repo);
      final retry = DateTime.now().add(const Duration(minutes: 1));
      when(
        () => repo.chat(
          message: any(named: 'message'),
          history: any(named: 'history'),
          current: any(named: 'current'),
        ),
      ).thenAnswer(
        (_) async => Result.failure(
          ServerFailure(
            code: portfolioChatLimitedCode,
            statusCode: 429,
            errors: [
              ValidationError(
                field: portfolioRetryAtField,
                message: '${retry.millisecondsSinceEpoch}',
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(
        _app(const PortfolioAssistantScreen(current: samplePortfolio)),
      );
      final l10n = _l10n(tester, PortfolioAssistantScreen);
      await tester.tap(find.text(l10n.studentPortfolioAssistantPromptIntro));
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining(l10n.studentPortfolioAssistantLimited),
        findsWidgets,
      );
      final send = tester.widget<IconButton>(
        find.byKey(const Key('portfolio-ai-send')),
      );
      expect(send.onPressed, isNull);
    });
  });
}
