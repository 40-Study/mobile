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
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/home/home_screen.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_list.dart';
import 'package:study/features/student/presentation/home/widgets/explore_courses_card.dart';
import 'package:study/features/student/presentation/home/widgets/today_summary.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/ui/components/state_views.dart';

import '../course_detail/t3_fixtures.dart' as t3;
import '../support/student_it_harness.dart';
import 't2_fixture.dart';

void main() {
  group('HomeScreen', () {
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
      GetIt.instance.registerFactory<StudentLiveSessionsCubit>(
        () => StudentLiveSessionsCubit(
          StudentLiveRepositoryImpl(fakeDio(fixture.backend)),
        ),
      );
    });
    tearDown(() async {
      await bloc.close();
      await achievement.close();
      await GetIt.instance.reset();
    });
    Future<void> mount(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ThemeMode mode = ThemeMode.light,
    }) async {
      await tester.pumpWidget(
        studentApp(
          MultiBlocProvider(
            providers: [
              // Header đọc AuthBloc để hiển thị tên/avatar
              BlocProvider<AuthBloc>.value(
                value: t3.authBloc(t3.authAs('STUDENT')),
              ),
              BlocProvider.value(value: bloc),
              BlocProvider.value(value: achievement),
            ],
            child: const HomeScreen(userName: 'Học sinh T2'),
          ),
          locale: locale,
          themeMode: mode,
        ),
      );
      // Chờ có giới hạn cả HomeBloc lẫn AchievementBloc (spinner của
      // achievement làm pumpAndSettle treo nếu chưa xong): xen kẽ pump fake
      // clock và chờ thời gian thật.
      bool done() =>
          (bloc.state is HomeSuccess || bloc.state is HomeFailure) &&
          (achievement.state is AchievementSuccess ||
              achievement.state is AchievementFailure);
      // Chờ frame nhận state mới và hết cả spinner lẫn skeleton lặp.
      bool idle() =>
          done() &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty &&
          find.byType(AppSkeleton).evaluate().isEmpty;
      for (var i = 0; i < 1000; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (idle()) break;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
      }
      expect(
        idle(),
        isTrue,
        reason:
            'Home did not finish loading: home=${bloc.state.runtimeType}, '
            'achievement=${achievement.state.runtimeType}, '
            'skeletons=${find.byType(AppSkeleton).evaluate().length}',
      );
      await tester.pumpAndSettle();
    }

    for (final count in [0, 1, 6, 1001]) {
      testWidgets(
        'should show home HTTP assignments $count with five item cap',
        (tester) async {
          fixture.assignments(count);
          await mount(tester);
          expect(bloc.state, isA<HomeSuccess>());
          final summary = tester.widget<TodaySummary>(
            find.byType(TodaySummary),
          );
          expect(summary.assignmentCount, count);
          expect(find.byType(ExploreCoursesCard), findsOneWidget);
          // Màn home có nhiều Scrollable (list ngang): cuộn trang chính
          await tester.scrollUntilVisible(
            find.byType(AssignmentList),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          final list = tester.widget<AssignmentList>(
            find.byType(AssignmentList),
          );
          expect(list.assignments, hasLength(count.clamp(0, 5)));
          if (count > 0) {
            await tester.ensureVisible(find.text('Bài 0000'));
            expect(find.text('Bài 0000'), findsOneWidget);
          }
          expect(
            fixture.backend.callsTo('GET', '/api/me/assignments'),
            hasLength(count == 0 ? 1 : (count / 100).ceil()),
          );
          final enrollments = fixture.backend.callsTo(
            'GET',
            '/api/enrollments',
          );
          expect(enrollments, hasLength(2));
          // BE bỏ qua status → không gửi; tải theo trang 100
          expect(
            enrollments.every(
              (r) =>
                  !r.queryParameters.containsKey('status') &&
                  '${r.queryParameters['page_size']}' == '100',
            ),
            isTrue,
          );
          expect(
            fixture.backend.callsTo('GET', '/api/me/timetable'),
            hasLength(1),
          );
          expectNoRenderErrors(tester);
        },
      );
    }
    testWidgets(
      'should fall back to pending home data when HTTP assignments fail',
      (tester) async {
        fixture.backend.reply('GET', '/api/me/assignments', 500, err('T2'));
        await mount(tester);
        expect(bloc.state, isA<HomeSuccess>());
        expect(
          tester
              .widget<TodaySummary>(find.byType(TodaySummary))
              .assignmentCount,
          0,
        );
        expect(find.byType(ExploreCoursesCard), findsOneWidget);
        expect(
          fixture.backend.callsTo('GET', '/api/me/assignments'),
          hasLength(1),
        );
      },
    );
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets('should retry home timetable HTTP $status', (tester) async {
        fixture.backend.reply('GET', '/api/me/timetable', status, err('T2'));
        await mount(tester);
        expect(bloc.state, isA<HomeFailure>());
        final retry = find.text(
          lookupAppLocalizations(const Locale('vi')).tryAgainButton,
        );
        expect(retry, findsOneWidget);
        fixture.backend.reply(
          'GET',
          '/api/me/timetable',
          200,
          ok({'entries': <Object?>[]}),
        );
        await tester.runAsync(() async {
          await tester.tap(retry);
          await bloc.stream.firstWhere((s) => s is HomeSuccess);
        });
        await tester.pumpAndSettle();
        expect(find.byType(TodaySummary), findsOneWidget);
        expect(
          fixture.backend.callsTo('GET', '/api/me/timetable'),
          hasLength(2),
        );
        expectNoRenderErrors(tester);
      });
    }
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          testWidgets('should fit home ${viewport.key} scale $scale '
              '${locale.languageCode} dark', (tester) async {
            setViewport(tester, viewport.value, textScale: scale);
            await mount(tester, locale: locale, mode: ThemeMode.dark);
            expect(find.byType(TodaySummary), findsOneWidget);
            await tester.scrollUntilVisible(find.byType(AssignmentList), 250);
            expect(find.byType(AssignmentList), findsOneWidget);
            expect(
              fixture.backend.callsTo('GET', '/api/me/timetable'),
              hasLength(1),
            );
            expectNoRenderErrors(tester);
          });
        }
      }
    }
  });
}
