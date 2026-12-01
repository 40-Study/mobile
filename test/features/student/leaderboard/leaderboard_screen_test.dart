import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';
import 'package:study/features/student/presentation/leaderboard/leaderboard_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repository extends Mock implements LeaderboardRepository {}

class _NavigationObserver extends NavigatorObserver {
  int pushes = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    pushes++;
  }
}

void main() {
  group('LeaderboardScreen', () {
    late _Repository repository;
    late LeaderboardCubit cubit;
    late _NavigationObserver observer;
    setUp(() {
      repository = _Repository();
      observer = _NavigationObserver();
      registerFallbackValue(LeaderboardPeriod.weekly);
      when(() => repository.getClasses()).thenAnswer(
        (_) async => const Result.success([LeaderboardClass('c1', 'Class A')]),
      );
      when(
        () => repository.getMyRank(any()),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repository.getBoard(
          period: any(named: 'period'),
          classId: any(named: 'classId'),
        ),
      ).thenAnswer(
        (_) async => Result.success(LeaderboardBoard(entries: [], total: 0)),
      );
      cubit = LeaderboardCubit(repository);
    });
    tearDown(() => cubit.close());

    Future<AppLocalizations> pump(WidgetTester tester, String locale) async {
      await cubit.load();
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(locale),
          navigatorObservers: [observer],
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: BlocProvider.value(
            value: cubit,
            child: const LeaderboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return AppLocalizations.of(
        tester.element(find.byType(LeaderboardScreen)),
      )!;
    }

    for (final locale in ['vi', 'en']) {
      testWidgets(
        'should render empty state, filters and retry errors in $locale',
        (tester) async {
          final l10n = await pump(tester, locale);
          expect(find.text(l10n.studentLeaderboardTitle), findsOneWidget);
          expect(find.text(l10n.studentLeaderboardEmpty), findsOneWidget);
          expect(find.text(l10n.studentLeaderboardMyRank), findsOneWidget);
          await tester.tap(find.text(l10n.studentLeaderboardMonthly));
          await tester.pumpAndSettle();
          verify(
            () => repository.getBoard(
              period: LeaderboardPeriod.monthly,
              classId: '',
            ),
          ).called(1);
          await tester.tap(find.byType(DropdownButtonFormField<String>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Class A').last);
          await tester.pumpAndSettle();
          expect(cubit.state.classId, 'c1');
          expect(
            find.text(l10n.studentLeaderboardClassUnranked),
            findsOneWidget,
          );
          when(
            () => repository.getBoard(
              period: any(named: 'period'),
              classId: any(named: 'classId'),
            ),
          ).thenAnswer(
            (_) async => const Result.failure(ServerFailure(statusCode: 404)),
          );
          await cubit.load();
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentLeaderboardUnavailable), findsOneWidget);
          when(
            () => repository.getBoard(
              period: any(named: 'period'),
              classId: any(named: 'classId'),
            ),
          ).thenAnswer(
            (_) async =>
                Result.success(LeaderboardBoard(entries: [], total: 0)),
          );
          await tester.ensureVisible(find.text(l10n.tryAgainButton));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentLeaderboardEmpty), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'should preserve anonymity and allow only other profiles in $locale',
        (tester) async {
          const mine = LeaderboardEntry(
            rank: 3,
            points: 1,
            displayName: 'Me',
            userId: 'me',
            isMe: true,
          );
          when(
            () => repository.getBoard(
              period: any(named: 'period'),
              classId: any(named: 'classId'),
            ),
          ).thenAnswer(
            (_) async => Result.success(
              LeaderboardBoard(
                entries: const [
                  LeaderboardEntry(
                    rank: 1,
                    points: 90,
                    displayName: 'Học viên ẩn danh',
                  ),
                  LeaderboardEntry(
                    rank: 2,
                    points: 50,
                    displayName: 'Other',
                    userId: 'other',
                  ),
                  mine,
                ],
                total: 3,
              ),
            ),
          );
          when(
            () => repository.getMyRank(any()),
          ).thenAnswer((_) async => const Result.success(mine));
          final l10n = await pump(tester, locale);
          final anonymous = tester.widget<ListTile>(
            find.widgetWithText(ListTile, l10n.studentLeaderboardAnonymous),
          );
          final other = tester.widget<ListTile>(
            find.widgetWithText(ListTile, 'Other'),
          );
          final me = tester.widget<ListTile>(
            find.widgetWithText(ListTile, 'Me'),
          );
          expect(anonymous.onTap, isNull);
          expect(me.onTap, isNull);
          expect(other.onTap, isNotNull);
          expect(
            find.textContaining(l10n.studentLeaderboardPointsCount(1)),
            findsWidgets,
          );
          expect(
            find.textContaining(l10n.studentLeaderboardRank(3)),
            findsWidgets,
          );
          expect(tester.takeException(), isNull);
          await tester.ensureVisible(find.text('Other'));
          await tester.tap(find.text('Other'));
          expect(observer.pushes, 2);
          // Unmount trước frame mới để tránh load hồ sơ ngoài scope.
          await tester.pumpWidget(const SizedBox());
        },
      );
    }

    testWidgets('should refresh by pulling the list', (tester) async {
      await pump(tester, 'en');
      clearInteractions(repository);
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      verify(() => repository.getClasses()).called(1);
      verify(
        () =>
            repository.getBoard(period: LeaderboardPeriod.weekly, classId: ''),
      ).called(1);
    });
  });
}
