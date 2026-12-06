import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app_runner.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/app_error_view.dart';

class _Boom extends StatelessWidget {
  const _Boom();

  @override
  Widget build(BuildContext context) =>
      throw StateError('secret-internal-detail');
}

void main() {
  group('AppErrorView', () {
    testWidgets(
      'should render without Theme, Directionality or Localizations',
      (tester) async {
        await tester.pumpWidget(const AppErrorView());

        expect(tester.takeException(), isNull);
        final expected = AppErrorView.fallbackLocalizations(
          PlatformDispatcher.instance.locale,
        );
        expect(find.text(expected.appErrorTitle), findsOneWidget);
        expect(find.text(expected.appErrorMessage), findsOneWidget);
      },
    );

    testWidgets('should use app localizations when available', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppErrorView(),
        ),
      );

      expect(find.text('Đã có lỗi xảy ra'), findsOneWidget);
    });

    testWidgets('should not overflow in a tiny box', (tester) async {
      await tester.pumpWidget(
        const Center(
          child: SizedBox(width: 40, height: 20, child: AppErrorView()),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    test('should fall back to English for unsupported locale', () {
      final l10n = AppErrorView.fallbackLocalizations(const Locale('ja'));

      expect(l10n.appErrorTitle, 'Something went wrong');
    });
  });

  group('installGlobalErrorHandlers', () {
    late void Function(FlutterErrorDetails)? previousOnError;
    late bool Function(Object, StackTrace)? previousPlatformOnError;
    late ErrorWidgetBuilder previousBuilder;

    void saveHandlers() {
      previousOnError = FlutterError.onError;
      previousPlatformOnError = PlatformDispatcher.instance.onError;
      previousBuilder = ErrorWidget.builder;
    }

    void restoreHandlers() {
      FlutterError.onError = previousOnError;
      PlatformDispatcher.instance.onError = previousPlatformOnError;
      ErrorWidget.builder = previousBuilder;
    }

    testWidgets(
      'should replace failing widget with AppErrorView and hide details',
      (tester) async {
        saveHandlers();
        try {
          installGlobalErrorHandlers(showFriendlyErrorWidget: true);

          await tester.pumpWidget(const _Boom());

          expect(find.byType(AppErrorView), findsOneWidget);
          expect(find.textContaining('secret-internal-detail'), findsNothing);
        } finally {
          restoreHandlers();
        }
        // Handler cũ (của test binding) vẫn nhận lỗi build.
        expect(tester.takeException(), isA<StateError>());
      },
    );

    testWidgets('should chain previous handlers', (tester) async {
      saveHandlers();
      final flutterErrors = <FlutterErrorDetails>[];
      final platformErrors = <Object>[];
      try {
        FlutterError.onError = flutterErrors.add;
        PlatformDispatcher.instance.onError = (error, _) {
          platformErrors.add(error);
          return false;
        };
        installGlobalErrorHandlers(showFriendlyErrorWidget: false);

        final details = FlutterErrorDetails(exception: Exception('framework'));
        FlutterError.onError!(details);
        final handled = PlatformDispatcher.instance.onError!(
          Exception('async'),
          StackTrace.empty,
        );

        expect(flutterErrors, [details]);
        expect(platformErrors, hasLength(1));
        expect(handled, isTrue);
      } finally {
        restoreHandlers();
      }
    });

    testWidgets('should keep default ErrorWidget in debug', (tester) async {
      saveHandlers();
      try {
        installGlobalErrorHandlers(showFriendlyErrorWidget: false);

        expect(ErrorWidget.builder, same(previousBuilder));
      } finally {
        restoreHandlers();
      }
    });
  });
}
