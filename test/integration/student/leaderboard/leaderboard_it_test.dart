@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';
import 'package:study/features/student/presentation/leaderboard/leaderboard_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

void main() {
  _layoutCases();
  group('LeaderboardScreen', () {
    for (final count in [0, 1, 100, 1001]) {
      testWidgets('should render HTTP leaderboard with $count entries', (
        tester,
      ) async {
        final backend = FakeBackend()
          ..reply('GET', '/api/leaderboard/classes', 200, ok([]))
          ..reply('GET', '/api/leaderboard/me', 200, ok({'entry': null}))
          ..reply(
            'GET',
            '/api/leaderboard',
            200,
            ok({
              'entries': List.generate(
                count,
                (i) => {
                  'rank': i + 1,
                  'points': 1000000000 - i,
                  'display_name': 'Learner $i',
                  'user_id': 'user-$i',
                },
              ),
              'total': count,
            }),
          );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = LeaderboardCubit(LeaderboardRepository(dio));
        addTearDown(cubit.close);
        await tester.runAsync(cubit.load);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(value: cubit, child: const LeaderboardScreen()),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(LeaderboardScreen)),
        )!;
        expect(cubit.state.entries, hasLength(count));
        expect(
          find.text(count == 0 ? l10n.studentLeaderboardEmpty : 'Learner 0'),
          findsOneWidget,
        );
        expect(
          backend.callsTo('GET', '/api/leaderboard').single.queryParameters,
          {'period': 'weekly', 'limit': 100},
        );
        expect(
          backend.callsTo('GET', '/api/leaderboard/me').single.queryParameters,
          {'period': 'weekly'},
        );
        expect(
          backend.callsTo('GET', '/api/leaderboard/classes'),
          hasLength(1),
        );
      });
    }
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets(
        'should display HTTP $status board failure without leaking body',
        (tester) async {
          final backend = FakeBackend()
            ..reply('GET', '/api/leaderboard/classes', 200, ok([]))
            ..reply('GET', '/api/leaderboard/me', 200, ok({'entry': null}))
            ..reply(
              'GET',
              '/api/leaderboard',
              status,
              err('QA_ERROR', 'private-debug-payload'),
            );
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final cubit = LeaderboardCubit(LeaderboardRepository(dio));
          addTearDown(cubit.close);
          await tester.runAsync(cubit.load);
          await tester.pumpWidget(
            studentApp(
              BlocProvider.value(
                value: cubit,
                child: const LeaderboardScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byType(LeaderboardScreen)),
          )!;
          expect(find.text(l10n.tryAgainButton), findsOneWidget);
          expect(find.textContaining('private-debug-payload'), findsNothing);
          expect(cubit.state.status, LeaderboardStatus.failure);
          expect(backend.callsTo('GET', '/api/leaderboard'), hasLength(1));
        },
      );
    }
  });
}

void _layoutCases() {
  group('LeaderboardScreen', () {
    testWidgets(
      'should render LeaderboardScreen across student viewports scales themes and locales',
      (tester) async {
        final backend = FakeBackend()
          ..reply('GET', '/api/leaderboard/classes', 200, ok([]))
          ..reply('GET', '/api/leaderboard/me', 200, ok({'entry': null}))
          ..reply(
            'GET',
            '/api/leaderboard',
            200,
            ok({
              'entries': [
                {
                  'rank': 1,
                  'points': 1000000000,
                  'display_name': 'Học sinh 🏆',
                  'user_id': 'student',
                },
              ],
              'total': 1,
            }),
          );
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final cubit = LeaderboardCubit(LeaderboardRepository(dio));
        addTearDown(cubit.close);
        await tester.runAsync(cubit.load);
        for (final viewport in kStudentViewports.entries) {
          for (final scale in [1.0, 1.3, 2.0]) {
            for (final language in ['vi', 'en']) {
              for (final dark in [false, true]) {
                setViewport(tester, viewport.value, textScale: scale);
                await tester.pumpWidget(
                  KeyedSubtree(
                    key: UniqueKey(),
                    child: studentApp(
                      BlocProvider.value(
                        value: cubit,
                        child: const LeaderboardScreen(),
                      ),
                      locale: Locale(language),
                      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                // Ở chữ lớn hàng có thể nằm ngoài màn (vẫn được build)
                expect(
                  find.text('Học sinh 🏆', skipOffstage: false),
                  findsOneWidget,
                );
                expect(
                  tester.takeException(),
                  isNull,
                  reason:
                      '${viewport.key} scale=$scale locale=$language dark=$dark',
                );
              }
            }
          }
        }
        expect(
          backend.callsTo('GET', '/api/leaderboard').single.queryParameters,
          {'period': 'weekly', 'limit': 100},
        );
      },
    );
  });
}
