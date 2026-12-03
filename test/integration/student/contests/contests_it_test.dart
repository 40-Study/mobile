@Timeout(Duration(seconds: 60))
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_api_client.dart';
import 'package:study/features/student/data/contests/contest_draft_storage.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository_impl.dart';
import 'package:study/features/student/presentation/contests/student_contest_certificate_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_detail_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_leaderboard_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_play_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_result_screen.dart';
import 'package:study/features/student/presentation/contests/student_contests_screen.dart';
import 'package:study/features/student/presentation/contests/widgets/contest_format.dart';
import 'package:study/features/student/presentation/contests/widgets/contest_status_views.dart';
import 'package:study/l10n/app_localizations.dart';

import '../../../features/student/fixtures/contest_fixture.dart';
import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

typedef _Screen = ({
  Widget widget,
  Future<void> Function() load,
  Failure? Function() failure,
});
final _contest = ContestSummary.tryParse(contestSummaryJson())!;

_Screen _screen(String mode, ContestRepositoryImpl repo) {
  switch (mode) {
    case 'list':
      final c = ContestListCubit(repo);
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: const StudentContestsScreen(),
        ),
        load: c.load,
        failure: () => c.state.failure,
      );
    case 'detail':
    case 'coding':
      final c = ContestDetailCubit(repo);
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: const StudentContestDetailScreen(),
        ),
        load: () => c.load(contestSlug),
        failure: () => c.state.failure,
      );
    case 'play':
      // Timer đếm giờ thật sẽ còn treo khi test kết thúc → dùng timer rỗng;
      // đếm giờ được kiểm ở contest_play_it_test/UT
      final c = ContestPlayCubit(
        repo,
        elapsed: () => Duration.zero,
        timerFactory: (_, _) => _IdleTimer(),
      );
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: StudentContestPlayScreen(contest: _contest),
        ),
        load: () => c.start(contestId),
        failure: () => c.state.failure,
      );
    case 'result':
      final c = ContestResultCubit(repo);
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: StudentContestResultScreen(contest: _contest),
        ),
        load: () => c.load(contestId),
        failure: () => c.state.failure,
      );
    case 'leaderboard':
      final c = ContestLeaderboardCubit(repo);
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: StudentContestLeaderboardScreen(contest: _contest),
        ),
        load: () => c.load(contestId),
        failure: () => c.state.failure,
      );
    default:
      final c = ContestCertificateCubit(repo);
      addTearDown(c.close);
      return (
        widget: BlocProvider.value(
          value: c,
          child: StudentContestCertificateScreen(contest: _contest),
        ),
        load: () => c.load(contestId),
        failure: () => c.state.failure,
      );
  }
}

(String, String) _route(String mode) => switch (mode) {
  'list' => ('GET', '/api/contests'),
  'detail' || 'coding' => ('GET', '/api/contests/$contestSlug'),
  'play' => ('POST', '/api/contests/$contestId/start'),
  'result' => ('GET', '/api/contests/$contestId/my-result'),
  'leaderboard' => ('GET', '/api/contests/$contestId/leaderboard'),
  _ => ('GET', '/api/contests/$contestId/certificate'),
};

Object _payload(String mode) => switch (mode) {
  'list' => pageJson([contestSummaryJson()]),
  'detail' => contestDetailJson(canJoin: true),
  'coding' => contestDetailJson(type: 'CODING', canJoin: true),
  'play' => startJson(),
  'result' => myResultJson(),
  'leaderboard' => leaderboardJson(),
  _ => certificateJson(),
};

void _expectSuccess(WidgetTester tester, String mode) {
  final l10n = AppLocalizations.of(
    tester.element(find.byType(Scaffold).first),
  )!;
  switch (mode) {
    case 'list':
    case 'detail':
      expect(find.text('Thử thách JavaScript ES6+'), findsOneWidget);
    case 'coding':
      // Coding làm trên app: đăng ký như quiz, không còn ghi chú "làm trên web"
      expect(find.text(l10n.studentContestCodingOnWeb), findsNothing);
      expect(find.byKey(const Key('contest_join')), findsOneWidget);
      expect(find.byKey(const Key('contest_start')), findsNothing);
    case 'play':
      expect(find.byKey(const Key('contest_timer')), findsOneWidget);
      expect(find.text('30:00'), findsOneWidget);
      expect(
        find.textContaining('let có hoisting không?', skipOffstage: false),
        findsOneWidget,
      );
    case 'result':
      expect(find.text('20/30'), findsOneWidget);
      expect(find.text(l10n.studentContestRankPending), findsOneWidget);
    case 'leaderboard':
      expect(find.text('Học viên A'), findsOneWidget);
      expect(
        find.text('Học viên B (${l10n.studentContestYou})'),
        findsOneWidget,
      );
    default:
      expect(
        find.text(l10n.studentContestCertificateNumber('CT-2026-0001')),
        findsOneWidget,
      );
      expect(find.text('Học viên B'), findsOneWidget);
  }
}

void main() {
  for (final mode in [
    'list',
    'detail',
    'coding',
    'play',
    'result',
    'leaderboard',
    'certificate',
  ]) {
    group('Contests $mode HTTP integration', () {
      late FakeBackend backend;
      late Dio dio;
      late ContestRepositoryImpl repo;
      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        backend = FakeBackend();
        dio = fakeDio(backend);
        repo = ContestRepositoryImpl(
          ContestApiClient(dio),
          ContestDraftStorage(prefs, userId: () async => 'student-a'),
        );
      });
      tearDown(() => dio.close(force: true));

      for (final error in [
        '400',
        '401',
        '403',
        '404',
        '409',
        '422',
        '500',
        'offline',
        'timeout',
        'malformed',
      ]) {
        testWidgets('should map $mode $error from HTTP to visible error', (
          tester,
        ) async {
          final (method, path) = _route(mode);
          if (error == 'offline') {
            backend.failNetwork(method, path);
          } else if (error == 'timeout') {
            backend.on(
              method,
              path,
              (r) => throw DioException(
                requestOptions: r,
                type: DioExceptionType.receiveTimeout,
              ),
            );
          } else if (error == 'malformed') {
            backend.reply(method, path, 200, ok('invalid-object'));
          } else {
            backend.reply(method, path, int.parse(error), err('TEST_ERROR'));
          }
          final screen = _screen(mode, repo);
          await tester.pumpWidget(
            studentApp(screen.widget, locale: const Locale('en')),
          );
          await pumpUntilDone(tester, screen.load());
          await tester.pumpAndSettle();
          final failure = screen.failure();
          if (error == '401') {
            expect(failure, isA<UnauthorizedFailure>());
          } else if (error == 'offline' || error == 'timeout') {
            expect(
              failure,
              isA<NetworkFailure>().having(
                (f) => f.kind,
                'kind',
                error == 'timeout'
                    ? NetworkFailureKind.timeout
                    : NetworkFailureKind.connection,
              ),
            );
          } else if (error == 'malformed') {
            expect(failure, isA<UnknownFailure>());
          } else {
            expect(
              failure,
              isA<ServerFailure>().having(
                (f) => f.statusCode,
                'status',
                int.parse(error),
              ),
            );
          }
          expect(backend.callsTo(method, path), hasLength(1));
          expect(find.byType(ContestErrorView), findsOneWidget);
          final l10n = AppLocalizations.of(
            tester.element(find.byType(Scaffold).first),
          )!;
          expect(
            find.text(ContestFormat.failure(l10n, failure!)),
            findsOneWidget,
          );
          final retry = find.byKey(const Key('contest_retry'));
          if (ContestFormat.isTerminal(failure)) {
            expect(retry, findsNothing);
          } else {
            backend.reply(method, path, 200, ok(_payload(mode)));
            await tester.tap(retry);
            await tester.pumpAndSettle();
            expect(backend.callsTo(method, path), hasLength(2));
            _expectSuccess(tester, mode);
          }
          expectNoRenderErrors(tester);
          await tester.pumpWidget(const SizedBox());
        });
      }
      for (final viewport in kStudentViewports.entries) {
        for (final scale in [1.0, 1.3, 2.0]) {
          group('layout ${viewport.key} scale $scale', () {
            for (final lang in ['vi', 'en']) {
              testWidgets(
                'should render $mode ${viewport.key} scale $scale $lang dark',
                (tester) async {
                  setViewport(tester, viewport.value, textScale: scale);
                  final (method, path) = _route(mode);
                  backend.reply(method, path, 200, ok(_payload(mode)));
                  final screen = _screen(mode, repo);
                  await tester.pumpWidget(
                    studentApp(
                      screen.widget,
                      locale: Locale(lang),
                      themeMode: ThemeMode.dark,
                    ),
                  );
                  await pumpUntilDone(tester, screen.load());
                  await tester.pumpAndSettle();
                  expect(backend.callsTo(method, path), hasLength(1));
                  _expectSuccess(tester, mode);
                  expectNoRenderErrors(tester);
                  await tester.pumpWidget(const SizedBox());
                },
              );
            }
          });
        }
      }
      testWidgets(
        'should show loading $mode then ignore UI after route disposal',
        (tester) async {
          final pending = Completer<FakeResponse>();
          final (method, path) = _route(mode);
          backend.on(method, path, (_) => pending.future);
          final screen = _screen(mode, repo);
          await tester.pumpWidget(studentApp(screen.widget));
          final load = screen.load();
          await tester.pump();
          expect(find.byType(CircularProgressIndicator), findsOneWidget);
          await tester.pumpWidget(
            studentApp(const Scaffold(body: Text('left'))),
          );
          pending.complete((200, ok(_payload(mode))));
          await pumpUntilDone(tester, load);
          await tester.pumpAndSettle();
          expect(backend.callsTo(method, path), hasLength(1));
          expect(find.text('left'), findsOneWidget);
          expectNoRenderErrors(tester);
        },
      );
    });
  }

  group('StudentContestDetailScreen registration', () {
    testWidgets('should POST join once and show start after server reload', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final backend = FakeBackend();
      final dio = fakeDio(backend);
      addTearDown(() => dio.close(force: true));
      final repo = ContestRepositoryImpl(
        ContestApiClient(dio),
        ContestDraftStorage(
          await SharedPreferences.getInstance(),
          userId: () async => 'student-a',
        ),
      );
      var joined = false;
      backend.on(
        'GET',
        '/api/contests/$contestSlug',
        (_) => (
          200,
          ok(
            contestDetailJson(
              canJoin: !joined,
              participation: joined ? participationJson() : null,
            ),
          ),
        ),
      );
      final pending = Completer<FakeResponse>();
      backend.on(
        'POST',
        '/api/contests/$contestId/join',
        (_) => pending.future,
      );
      final screen = _screen('detail', repo);
      await tester.pumpWidget(studentApp(screen.widget));
      await pumpUntilDone(tester, screen.load());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('contest_join')));
      // Dio chuyển request qua vài timer 0ms của fake zone
      await tester.pump(const Duration(milliseconds: 10));
      await tester.tap(find.byKey(const Key('contest_join')));
      await tester.pump(const Duration(milliseconds: 10));
      expect(
        backend.callsTo('POST', '/api/contests/$contestId/join'),
        hasLength(1),
      );
      joined = true;
      pending.complete((200, ok(null)));
      await tester.pumpAndSettle();
      expect(
        backend.callsTo('GET', '/api/contests/$contestSlug'),
        hasLength(2),
      );
      expect(find.byKey(const Key('contest_start')), findsOneWidget);
      expect(find.byKey(const Key('contest_join')), findsNothing);
    });
  });
}

class _IdleTimer implements Timer {
  @override
  bool get isActive => false;

  @override
  int get tick => 0;

  @override
  void cancel() {}
}
