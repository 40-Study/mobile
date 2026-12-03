import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/home/widgets/schedule_timeline.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';
import 'package:study/features/student/presentation/schedule/widgets/free_day.dart';
import 'package:study/l10n/app_localizations.dart';

import '../course_detail/t3_fixtures.dart' as t3;
import '../home/t2_fixture.dart';
import '../support/student_it_harness.dart';

void main() {
  group('ScheduleScreen', () {
    late T2Fixture fixture;
    late ScheduleBloc bloc;
    setUp(() async {
      await GetIt.instance.reset();
      fixture = T2Fixture();
      await fixture.init();
      fixture.backend.reply('GET', '/api/livestream', 200, {
        ...ok(<Object?>[]),
        'total': 0,
      });
      GetIt.instance.registerFactory<StudentLiveSessionsCubit>(
        () => StudentLiveSessionsCubit(
          StudentLiveRepositoryImpl(fakeDio(fixture.backend)),
        ),
      );
      bloc = ScheduleBloc(fixture.repository);
    });
    tearDown(() async {
      await bloc.close();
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
            ],
            child: const ScheduleScreen(),
          ),
          locale: locale,
          themeMode: mode,
        ),
      );
      await tester.runAsync(() async {
        if (bloc.state is! ScheduleSuccess && bloc.state is! ScheduleFailure) {
          await bloc.stream.firstWhere(
            (s) => s is ScheduleSuccess || s is ScheduleFailure,
          );
        }
      });
      await tester.pumpAndSettle();
    }

    for (final count in [0, 1]) {
      testWidgets('should render schedule HTTP day with $count matching item', (
        tester,
      ) async {
        fixture.backend.reply(
          'GET',
          '/api/me/timetable',
          200,
          ok(
            count == 0
                ? {'entries': <Object?>[]}
                : T2Fixture.timetable(DateTime.now()),
          ),
        );
        await mount(tester);
        final state = bloc.state as ScheduleSuccess;
        expect(state.selectedDateItems, hasLength(count));
        expect(
          state.eventDates.every((d) => d.month == DateTime.now().month),
          isTrue,
        );
        final target = count == 0
            ? find.byType(FreeDay)
            : find.byType(ScheduleTimeline);
        await tester.scrollUntilVisible(target, 250);
        expect(target, findsOneWidget);
        if (count == 1) {
          expect(find.text('Toán T2'), findsOneWidget);
          expect(find.text('Không thuộc ngày chọn'), findsNothing);
        }
        expect(
          fixture.backend.callsTo('GET', '/api/me/timetable'),
          hasLength(2),
        );
        // Lịch gửi khoảng ngày để nhận buổi cụ thể và ngày bị huỷ (S5)
        final dateParam = RegExp(r'^\d{4}-\d{2}-\d{2}$');
        expect(
          fixture.backend.callsTo('GET', '/api/me/timetable').every((r) {
            final from = '${r.queryParameters['sessions_from'] ?? ''}';
            final to = '${r.queryParameters['sessions_to'] ?? ''}';
            return dateParam.hasMatch(from) &&
                dateParam.hasMatch(to) &&
                from.compareTo(to) <= 0;
          }),
          isTrue,
        );
        expectNoRenderErrors(tester);
      });
    }
    testWidgets('should normalize selected Sunday and refetch timetable', (
      tester,
    ) async {
      final sunday = DateTime(2026, 12, 6, 18);
      fixture.backend.reply(
        'GET',
        '/api/me/timetable',
        200,
        ok(T2Fixture.timetable(sunday)),
      );
      await mount(tester);
      await tester.runAsync(() async {
        final done = bloc.stream.firstWhere(
          (s) =>
              s is ScheduleSuccess &&
              !s.isLoadingDay &&
              s.selectedDate == DateTime(2026, 12, 6),
        );
        bloc.add(ScheduleDateSelected(sunday));
        await done;
      });
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byType(ScheduleTimeline), 250);
      expect(find.text('Toán T2'), findsOneWidget);
      final state = bloc.state as ScheduleSuccess;
      expect(state.selectedDate, DateTime(2026, 12, 6));
      expect(
        state.selectedDateItems.single.startTime,
        DateTime(2026, 12, 6, 9),
      );
      expect(fixture.backend.callsTo('GET', '/api/me/timetable'), hasLength(3));
      expectNoRenderErrors(tester);
    });
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets('should retry schedule timetable HTTP $status', (
        tester,
      ) async {
        fixture.backend.reply('GET', '/api/me/timetable', status, err('T2'));
        await mount(tester);
        expect(bloc.state, isA<ScheduleFailure>());
        fixture.backend.reply(
          'GET',
          '/api/me/timetable',
          200,
          ok({'entries': <Object?>[]}),
        );
        await tester.runAsync(() async {
          // Chờ cả success lẫn failure để retry lỗi không làm treo test
          final done = bloc.stream.firstWhere(
            (s) => s is ScheduleSuccess || s is ScheduleFailure,
          );
          await tester.tap(
            find.text(
              lookupAppLocalizations(const Locale('vi')).tryAgainButton,
            ),
          );
          await done;
        });
        expect(bloc.state, isA<ScheduleSuccess>());
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.byType(FreeDay), 250);
        expect(find.byType(FreeDay), findsOneWidget);
        expect(
          fixture.backend.callsTo('GET', '/api/me/timetable'),
          hasLength(4),
        );
        expectNoRenderErrors(tester);
      });
    }
    for (final viewport in kStudentViewports.entries) {
      for (final scale in [1.0, 1.3, 2.0]) {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          testWidgets('should fit schedule ${viewport.key} scale $scale '
              '${locale.languageCode} dark', (tester) async {
            setViewport(tester, viewport.value, textScale: scale);
            await mount(tester, locale: locale, mode: ThemeMode.dark);
            await tester.scrollUntilVisible(find.byType(FreeDay), 250);
            expect(find.byType(FreeDay), findsOneWidget);
            expect(
              fixture.backend.callsTo('GET', '/api/me/timetable'),
              hasLength(2),
            );
            expectNoRenderErrors(tester);
          });
        }
      }
    }
  });
}
