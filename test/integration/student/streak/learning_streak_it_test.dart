import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/bloc/home/home_state.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/bloc/streak/streak_cubit.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';
import 'package:study/features/student/presentation/home/home_screen.dart';
import 'package:study/features/student/presentation/streak/streak_sheet.dart';

import '../course_detail/t3_fixtures.dart' as t3;
import '../home/t2_fixture.dart';
import '../support/student_it_harness.dart';

const _me = '/api/gamification/streak/me';
const _wallet = '/api/coins/wallet';
const _learning = '/api/student/learning-streak';

// 7 ngày giờ VN kết thúc hôm nay 05/12/2026 (CN, T2, ..., T6, Nay)
const _days = [
  '2026-11-29',
  '2026-11-30',
  '2026-12-01',
  '2026-12-02',
  '2026-12-03',
  '2026-12-04',
  '2026-12-05',
];

// JSON đúng dto.LearningStreakDTO (backend student_insight_dto.go:165-184)
Map<String, Object?> _learningJson({
  int current = 12,
  int longest = 21,
  int? inactive = 1,
  bool activeToday = false,
  bool atRisk = true,
  String stage = 'gentle',
  List<bool> week = const [true, true, true, true, true, true, false],
}) => {
  'current_streak': current,
  'longest_streak': longest,
  'last_active_date': inactive == null ? null : '2026-12-04',
  'inactive_days': inactive,
  'active_today': activeToday,
  'at_risk': atRisk,
  'reminder_stage': stage,
  'last_7_days': [
    for (var i = 0; i < 7; i++) {'date': _days[i], 'active': week[i]},
  ],
  'activities': [
    'lesson_progress',
    'learning_session',
    'submission',
    'live_session_join',
    'class_attendance',
  ],
};

FakeBackend _backend(FakeResponse learning) => FakeBackend()
  ..reply('GET', _me, 200, {
    ...ok({
      'current_streak': 5,
      'longest_streak': 30,
      'freeze_count': 2,
      'freeze_price_coins': 75,
    }),
  })
  ..reply('GET', _wallet, 200, ok({'balance': 1250}))
  ..reply('GET', _learning, learning.$1, learning.$2);

Future<StreakCubit> _pumpSheet(
  WidgetTester tester,
  FakeBackend backend, {
  VoidCallback? onStudyNow,
}) async {
  final dio = fakeDio(backend);
  addTearDown(dio.close);
  final cubit = StreakCubit(
    StreakRepository(dio),
    WalletRepository(WalletApi(dio)),
    keys: StreakPurchaseKeyStore(),
  );
  addTearDown(cubit.close);
  await tester.runAsync(cubit.load);
  await tester.pumpWidget(
    studentApp(
      Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: StreakSheet(onStudyNow: onStudyNow),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  group('LearningStreak', () {
    test('should parse backend learning streak payload', () async {
      final backend = _backend((200, ok(_learningJson())));
      final repo = StreakRepository(fakeDio(backend));
      final streak = (await repo.learning()).valueOrNull!;
      expect(streak.current, 12);
      expect(streak.longest, 21);
      expect(streak.inactiveDays, 1);
      expect(streak.atRisk, isTrue);
      expect(streak.activeToday, isFalse);
      expect(streak.reminderStage, LearningReminderStage.gentle);
      expect(streak.last7Days, hasLength(7));
      expect(streak.last7Days.last.date, DateTime(2026, 12, 5));
      expect(streak.last7Days.last.active, isFalse);
      expect(streak.activities, contains('submission'));
    });

    test('should accept never-studied payload with null dates', () async {
      final backend = _backend((
        200,
        ok(
          _learningJson(
            current: 0,
            longest: 0,
            inactive: null,
            atRisk: false,
            stage: 'none',
          ),
        ),
      ));
      final streak = (await StreakRepository(
        fakeDio(backend),
      ).learning()).valueOrNull!;
      expect(streak.inactiveDays, isNull);
      expect(streak.reminderStage, LearningReminderStage.none);
    });

    test('should fail on malformed payload', () async {
      final backend = _backend((200, ok({'current_streak': 'x'})));
      final result = await StreakRepository(fakeDio(backend)).learning();
      expect(result.valueOrNull, isNull);
    });
  });

  group('StreakSheet learning section', () {
    testWidgets('should show at-risk nudge and run study now', (tester) async {
      var studied = 0;
      await _pumpSheet(
        tester,
        _backend((200, ok(_learningJson()))),
        onStudyNow: () => studied++,
      );
      expect(find.text('12'), findsOneWidget);
      expect(find.text('ngày liên tiếp'), findsOneWidget);
      expect(find.text('Dài nhất 21'), findsOneWidget);
      // Số của chuỗi gamification bị thay bởi chuỗi học tập
      expect(find.text('Chuỗi hiện tại · dài nhất 30 ngày'), findsNothing);
      expect(find.text('Hôm nay bạn chưa học'), findsOneWidget);
      expect(
        find.text('Học một việc bất kỳ trước 24:00 để giữ chuỗi 12 ngày.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('learning_streak_today_pending')),
        findsOneWidget,
      );
      expect(find.text('Nay'), findsOneWidget);
      expect(find.text('T2'), findsOneWidget);
      // Phần mua bảo vệ chuỗi vẫn còn
      expect(find.text('Mua 1 lượt · 75 xu'), findsOneWidget);

      await tester.tap(find.byKey(const Key('learning_streak_study_now')));
      await tester.pumpAndSettle();
      expect(studied, 1);
    });

    testWidgets('should hide nudge and study now when studied today', (
      tester,
    ) async {
      await _pumpSheet(
        tester,
        _backend((
          200,
          ok(
            _learningJson(
              inactive: 0,
              activeToday: true,
              atRisk: false,
              stage: 'none',
              week: List.filled(7, true),
            ),
          ),
        )),
        onStudyNow: () {},
      );
      expect(find.text('Hôm nay bạn chưa học'), findsNothing);
      expect(find.byKey(const Key('learning_streak_study_now')), findsNothing);
      expect(
        find.byKey(const Key('learning_streak_today_pending')),
        findsNothing,
      );
      expect(
        find.text(
          'Bảo vệ chuỗi áp dụng cho chuỗi thưởng xu (hiện 5 ngày), '
          'không áp dụng cho chuỗi ngày học ở trên.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('should show gentle reminder after two days off', (
      tester,
    ) async {
      await _pumpSheet(
        tester,
        _backend((
          200,
          ok(_learningJson(current: 0, inactive: 2, atRisk: false)),
        )),
      );
      expect(
        find.text(
          'Bạn nghỉ 2 ngày rồi. Học một bài ngắn hôm nay để bắt đầu chuỗi '
          'mới nhé.',
        ),
        findsOneWidget,
      );
      expect(find.text('Hôm nay bạn chưa học'), findsNothing);
      // Không có chỗ học tiếp (mở từ thông báo) → ẩn nút
      expect(find.byKey(const Key('learning_streak_study_now')), findsNothing);
    });

    testWidgets('should show strong reminder after long break', (tester) async {
      await _pumpSheet(
        tester,
        _backend((
          200,
          ok(
            _learningJson(
              current: 0,
              inactive: 9,
              atRisk: false,
              stage: 'strong',
              week: List.filled(7, false),
            ),
          ),
        )),
        onStudyNow: () {},
      );
      expect(find.text('Lâu rồi chưa gặp bạn'), findsOneWidget);
      expect(
        find.text(
          'Đã 9 ngày bạn chưa học. Mở lại bài đang dở, chỉ cần 10 phút.',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('learning_streak_study_now')),
        findsOneWidget,
      );
    });

    testWidgets('should explain study day from backend activities', (
      tester,
    ) async {
      await _pumpSheet(tester, _backend((200, ok(_learningJson()))));
      await tester.tap(find.text('Thế nào là một ngày học?'));
      await tester.pumpAndSettle();
      expect(find.textContaining('nộp bài tập'), findsOneWidget);
      expect(find.textContaining('vào buổi học trực tuyến'), findsOneWidget);
    });

    testWidgets('should keep old sheet when learning streak is forbidden', (
      tester,
    ) async {
      final cubit = await _pumpSheet(
        tester,
        _backend((403, err('NOT_STUDENT'))),
        onStudyNow: () {},
      );
      expect(cubit.state.status, StreakStatus.success);
      expect(cubit.state.learning, isNull);
      expect(find.text('Chuỗi hiện tại · dài nhất 30 ngày'), findsOneWidget);
      expect(find.text('Thế nào là một ngày học?'), findsNothing);
      expect(find.byKey(const Key('learning_streak_study_now')), findsNothing);
      expect(find.text('Mua 1 lượt · 75 xu'), findsOneWidget);
      expect(find.textContaining('chuỗi thưởng xu'), findsNothing);
    });

    testWidgets('should not overflow at 320px with text scale 1.3', (
      tester,
    ) async {
      setViewport(tester, const Size(320, 568), textScale: 1.3);
      await _pumpSheet(
        tester,
        _backend((200, ok(_learningJson()))),
        onStudyNow: () {},
      );
      expectNoRenderErrors(tester);
    });
  });

  group('HomeScreen at-risk row', () {
    late T2Fixture fixture;
    late HomeBloc bloc;
    late AchievementBloc achievement;
    setUp(() async {
      fixture = T2Fixture();
      await fixture.init();
      bloc = HomeBloc(fixture.repository);
      achievement = AchievementBloc(fixture.repository, fixture.auth);
      await GetIt.instance.reset();
      fixture.backend.reply('GET', '/api/livestream', 200, {
        ...ok(<Object?>[]),
        'total': 0,
      });
      GetIt.instance
        ..registerFactory<StudentLiveSessionsCubit>(
          () => StudentLiveSessionsCubit(
            StudentLiveRepositoryImpl(fakeDio(fixture.backend)),
          ),
        )
        ..registerSingleton<Dio>(fakeDio(fixture.backend))
        ..registerSingleton<WalletRepository>(
          WalletRepository(WalletApi(fakeDio(fixture.backend))),
        );
    });
    tearDown(() async {
      await bloc.close();
      await achievement.close();
      await GetIt.instance.reset();
    });

    Future<void> mount(WidgetTester tester) async {
      await tester.pumpWidget(
        studentApp(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(
                value: t3.authBloc(t3.authAs('STUDENT')),
              ),
              BlocProvider.value(value: bloc),
              BlocProvider.value(value: achievement),
            ],
            child: const HomeScreen(userName: 'Học sinh T2'),
          ),
        ),
      );
      bool idle() =>
          (bloc.state is HomeSuccess || bloc.state is HomeFailure) &&
          (achievement.state is AchievementSuccess ||
              achievement.state is AchievementFailure) &&
          fixture.backend.callsTo('GET', _learning).isNotEmpty &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty;
      for (var i = 0; i < 1000 && !idle(); i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (idle()) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show at-risk row and open streak sheet', (
      tester,
    ) async {
      fixture.backend
        ..reply('GET', _learning, 200, ok(_learningJson()))
        ..reply('GET', _me, 200, {
          ...ok({
            'current_streak': 5,
            'longest_streak': 30,
            'freeze_count': 2,
            'freeze_price_coins': 75,
          }),
        })
        ..reply('GET', _wallet, 200, ok({'balance': 1250}));
      await mount(tester);
      expect(find.text('Chuỗi 12 ngày sắp đứt'), findsOneWidget);
      expect(find.text('Học một bài trước 24:00 để giữ chuỗi'), findsOneWidget);

      await tester.tap(find.text('Chuỗi 12 ngày sắp đứt'));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(find.text('Hôm nay bạn chưa học'), findsOneWidget);
      // Không có khoá đang học → "Học ngay" vẫn hiện (sang tab Học tập)
      expect(
        find.byKey(const Key('learning_streak_study_now')),
        findsOneWidget,
      );
      expectNoRenderErrors(tester);
    });

    testWidgets('should hide row when streak is not at risk', (tester) async {
      fixture.backend.reply(
        'GET',
        _learning,
        200,
        ok(_learningJson(inactive: 0, activeToday: true, atRisk: false)),
      );
      await mount(tester);
      expect(find.textContaining('sắp đứt'), findsNothing);
    });

    testWidgets('should hide row when learning streak is forbidden', (
      tester,
    ) async {
      fixture.backend.reply('GET', _learning, 403, err('NOT_STUDENT'));
      await mount(tester);
      expect(find.textContaining('sắp đứt'), findsNothing);
      expect(bloc.state, isA<HomeSuccess>());
    });
  });
}
