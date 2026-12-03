// IT: Retrofit thật + repository + bloc/cubit + màn Lịch; backend giả ở tầng HTTP.
import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_cubit.dart';
import 'package:study/features/parent/data/attendance/parent_attendance_api_client.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/data/parent_timetable_api_client.dart';
import 'package:study/features/parent/presentation/schedule/parent_schedule_screen.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekly_timetable_section.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository_impl.dart';

import '../student/support/student_it_harness.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const _timetablePath = '/api/parent/children/:id/timetable';

void main() {
  late FakeBackend backend;

  setUp(() async {
    await diContainer.reset();
    backend = FakeBackend()
      ..reply(
        'GET',
        '/api/me/children',
        200,
        ok([
          {'id': 'c1', 'username': 'an', 'full_name': 'An'},
          {'id': 'c2', 'username': 'binh', 'full_name': 'Bình'},
        ]),
      )
      ..reply(
        'GET',
        '/api/parent/children/:id/schedule',
        200,
        ok({'weekly_schedule': <Object>[], 'upcoming_sessions': <Object>[]}),
      )
      ..on('GET', _timetablePath, (r) {
        if (r.uri.path.contains('/c2/')) {
          return (403, err('ERR_CHILD_PERMISSION_DENIED'));
        }
        return (
          200,
          ok({
            'entries': [
              {
                'schedule_id': 's1',
                'class_name': 'Toán 6A',
                'day_of_week': 3,
                'start_time': '18:00:00',
                'end_time': '19:30:00',
                'room': 'B2',
              },
            ],
          }),
        );
      });
    diContainer.registerLazySingleton<ParentScheduleTimetableRepository>(
      () => ParentScheduleTimetableRepositoryImpl(
        ParentTimetableApiClient(fakeDio(backend)),
      ),
    );
  });

  tearDown(diContainer.reset);

  Future<ParentScheduleBloc> pumpSchedule(
    WidgetTester tester, {
    Size size = const Size(390, 2400),
  }) async {
    setViewport(tester, size);
    final bloc = ParentScheduleBloc(
      ParentScheduleRepositoryImpl(
        apiClient: ParentHomeApiClient(fakeDio(backend)),
        enablePreviewFallback: false,
      ),
    );
    addTearDown(bloc.close);
    final auth = _AuthBloc();
    when(() => auth.state).thenReturn(AuthInitial());
    await tester.pumpWidget(
      studentApp(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider.value(value: bloc),
          ],
          child: const ParentScheduleScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return bloc;
  }

  // v6: thời khoá biểu chuyển sang Chi tiết lớp → test section độc lập
  // (Retrofit thật + repository + cubit + widget).
  Future<void> pumpScreen(
    WidgetTester tester, {
    Size size = const Size(390, 2400),
    double textScale = 1,
    Locale locale = const Locale('vi'),
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    setViewport(tester, size, textScale: textScale);
    final children = [
      FamilyScopeChild.sample(id: 'c1', name: 'An'),
      FamilyScopeChild.sample(id: 'c2', name: 'Bình'),
    ];
    final cubit = ParentTimetableCubit(
      diContainer<ParentScheduleTimetableRepository>(),
    );
    addTearDown(cubit.close);
    unawaited(cubit.load(['c1', 'c2']));
    await tester.pumpWidget(
      studentApp(
        BlocProvider.value(
          value: cubit,
          child: SingleChildScrollView(
            child: ParentWeeklyTimetableSection(children: children),
          ),
        ),
        locale: locale,
        themeMode: themeMode,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('ParentWeeklyTimetableSection IT', () {
    testWidgets('schedule tab should not show the fixed timetable (v6)', (
      tester,
    ) async {
      await pumpSchedule(tester);

      expect(find.text('Thời khoá biểu hằng tuần'), findsNothing);
      expect(backend.callsTo('GET', _timetablePath), isEmpty);
      expectNoRenderErrors(tester);
    });

    for (final width in [360.0, 390.0]) {
      testWidgets(
        'schedule tab should mark attendance and room once at ${width.toInt()}',
        (tester) async {
          final now = DateTime.now();
          final day =
              '${now.year}-${now.month.toString().padLeft(2, '0')}-'
              '${now.day.toString().padLeft(2, '0')}';
          backend
            ..reply(
              'GET',
              '/api/parent/children/:id/schedule',
              200,
              ok({
                'weekly_schedule': <Object>[],
                'upcoming_sessions': [
                  {
                    'id': 's-today',
                    'class_name': 'Toán 9A',
                    'date': '${day}T00:00:00Z',
                    'start_time': '23:00:00',
                    'end_time': '23:30:00',
                    'room': 'Phòng 203',
                  },
                ],
              }),
            )
            ..reply(
              'GET',
              '/api/parent/children/:id/attendance',
              200,
              ok({
                'records': [
                  {
                    'id': 'a1',
                    'class_id': 'k1',
                    'class_name': 'Toán 9A',
                    'session_number': 3,
                    'date': '${day}T00:00:00Z',
                    'status': 'absent',
                    'late_minutes': 0,
                  },
                ],
                'stats': {
                  'total_sessions': 6,
                  'present_count': 5,
                  'absent_count': 1,
                  'late_count': 0,
                  'excused_count': 0,
                  'attendance_rate': 83.33,
                },
                'total': 1,
                'page': 1,
                'page_size': 20,
              }),
            );
          diContainer.registerLazySingleton<ChildAttendanceRepository>(
            () => ChildAttendanceRepositoryImpl(
              ParentAttendanceApiClient(fakeDio(backend)),
            ),
          );
          final bloc = await pumpSchedule(tester, size: Size(width, 1600));
          bloc.add(const ParentScheduleChildChanged('c1'));
          await tester.pumpAndSettle();

          // "Phòng 203" một lần chữ Phòng; không còn khối thời khoá biểu
          expect(find.text('Phòng 203'), findsOneWidget);
          expect(find.textContaining('Phòng Phòng'), findsNothing);
          expect(find.text('Thời khoá biểu hằng tuần'), findsNothing);
          // Dải tuần chấm theo điểm danh + chú thích
          expect(find.text('Sắp học'), findsOneWidget);
          expect(find.bySemanticsLabel(RegExp(r'Vắng$')), findsOneWidget);
          expect(
            find.textContaining('83%', findRichText: true),
            findsOneWidget,
          );
          expectNoRenderErrors(tester);
        },
      );
    }

    testWidgets('should show weekly timetable per child from /timetable', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(find.text('Thời khoá biểu hằng tuần'), findsOneWidget);
      expect(find.textContaining('T4 · 18:00–19:30'), findsOneWidget);
      expect(find.text('Toán 6A'), findsOneWidget);
      expect(
        find.text('Bạn chưa được cấp quyền xem lịch học của con'),
        findsOneWidget,
      );
      expect(backend.callsTo('GET', _timetablePath), hasLength(2));
      expectNoRenderErrors(tester);
    });

    for (final (width, scale, mode, locale) in [
      (320.0, 2.0, ThemeMode.dark, const Locale('en')),
      (1024.0, 1.0, ThemeMode.light, const Locale('vi')),
    ]) {
      testWidgets('should render at ${width.toInt()}px x$scale $mode $locale', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          size: Size(width, 3200),
          textScale: scale,
          themeMode: mode,
          locale: locale,
        );
        expect(find.textContaining('18:00–19:30'), findsOneWidget);
        expectNoRenderErrors(tester);
      });
    }

    testWidgets('should show empty state when child has no timetable', (
      tester,
    ) async {
      backend.reply('GET', _timetablePath, 200, ok({'entries': <Object>[]}));

      await pumpScreen(tester);

      expect(find.text('Chưa có dữ liệu thời khoá biểu'), findsNWidgets(2));
    });
  });
}
