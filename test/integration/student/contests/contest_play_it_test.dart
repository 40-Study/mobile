@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository_impl.dart';
import 'package:study/features/student/presentation/contests/student_contest_play_screen.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../features/student/fixtures/contest_fixture.dart';
import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

void main() {
  group('StudentContestPlayScreen', () {
    testWidgets(
      'should restore disk draft resync server timer and retry submit '
      'with exact HTTP body',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final backend = FakeBackend();
        final dio = fakeDio(backend);
        addTearDown(() => dio.close(force: true));
        final storage = ContestDraftStorage(
          prefs,
          userId: () async => 'student-a',
          clock: () => DateTime.utc(2026, 11, 30, 2),
        );
        final repo = ContestRepositoryImpl(ContestApiClient(dio), storage);
        final contest = ContestSummary.tryParse(contestSummaryJson())!;
        var resumed = false;
        backend.on('POST', '/api/contests/$contestId/start', (_) {
          final data = startJson(
            serverTime: resumed
                ? '2026-11-30T02:01:00Z'
                : '2026-11-30T02:00:00Z',
          );
          data['questions'] = (data['questions'] as List)
              .where((dynamic q) => q['id'] == q1)
              .toList();
          return (200, ok(data));
        });
        var cubit = ContestPlayCubit(repo, elapsed: () => Duration.zero);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: StudentContestPlayScreen(contest: contest),
            ),
          ),
        );
        await pumpUntilDone(tester, cubit.start(contestId));
        await tester.pumpAndSettle();
        expect(find.text('30:00'), findsOneWidget);
        await tester.tap(find.byKey(const Key('contest_option_$o1a')));
        await tester.pumpAndSettle();
        expect((await storage.load(attemptId))[q1]!.selected, [o1a]);

        await tester.pumpWidget(const SizedBox());
        await cubit.close();
        cubit = ContestPlayCubit(repo, elapsed: () => Duration.zero);
        addTearDown(cubit.close);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: cubit,
              child: StudentContestPlayScreen(contest: contest),
            ),
          ),
        );
        await pumpUntilDone(tester, cubit.start(contestId));
        await tester.pumpAndSettle();
        expect(cubit.state.answers[q1]!.selected, [o1a]);
        final selected = find.descendant(
          of: find.byKey(const Key('contest_option_$o1a')),
          matching: find.byWidgetPredicate(
            (w) => w is Semantics && w.properties.checked != null,
          ),
        );
        expect(tester.widget<Semantics>(selected).properties.checked, isTrue);

        resumed = true;
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(
          backend.callsTo('POST', '/api/contests/$contestId/start'),
          hasLength(3),
        );
        expect(find.text('29:00'), findsOneWidget);
        backend.reply(
          'POST',
          '/api/contests/$contestId/submit',
          500,
          err('SERVER_ERROR'),
        );
        await tester.tap(find.byKey(const Key('contest_submit')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('contest_submit_confirm')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('contest_submit_error')), findsOneWidget);
        expect(cubit.state.answers[q1]!.selected, [o1a]);
        expect((await storage.load(attemptId))[q1]!.selected, [o1a]);
        backend.reply(
          'POST',
          '/api/contests/$contestId/submit',
          200,
          ok({
            'score': 7.5,
            'total_points': 10,
            'percentage': 75,
            'time_spent_seconds': 60,
          }),
        );
        await tester.tap(find.byKey(const Key('contest_submit')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('contest_submit_confirm')));
        await tester.pumpAndSettle();
        final submits = backend.callsTo(
          'POST',
          '/api/contests/$contestId/submit',
        );
        expect(submits, hasLength(2));
        for (final request in submits) {
          expect(request.data, {
            'attempt_id': attemptId,
            'answers': [
              {
                'question_id': q1,
                'selected_answer_ids': [o1a],
              },
            ],
          });
        }
        expect(cubit.state.submitResult!.score, 7.5);
        expect(await storage.load(attemptId), isEmpty);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(Scaffold)),
        )!;
        expect(
          find.textContaining(l10n.studentContestSubmittedTitle),
          findsOneWidget,
        );
        expect(find.textContaining('7,5'), findsOneWidget);
        expectNoRenderErrors(tester);
        await tester.pumpWidget(const SizedBox());
      },
    );
  });
}
