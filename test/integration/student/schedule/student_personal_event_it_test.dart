import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/schedule/schedule_screen.dart';

import '../course_detail/t3_fixtures.dart' as t3;
import '../home/t2_fixture.dart';
import '../support/student_it_harness.dart';

/// Lịch học trộn lịch riêng qua HTTP giả: GET /me/events?start&end, nút +,
/// sheet chi tiết → xoá (DELETE) rồi tải lại.
void main() {
  late T2Fixture fixture;
  late ScheduleBloc bloc;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  Map<String, Object?> event() => {
    'id': '7d0c8f9e-1111-4b2a-9c3d-000000000001',
    'user_id': 'u1',
    'title': 'Ôn thi giữa kỳ',
    'start_time': today
        .add(const Duration(hours: 20))
        .toUtc()
        .toIso8601String(),
    'end_time': today.add(const Duration(hours: 21)).toUtc().toIso8601String(),
    'is_all_day': false,
    'location': 'Thư viện tầng 3',
    'reminder_minutes': 30,
    'created_at': '2026-12-01T00:00:00Z',
    'updated_at': '2026-12-01T00:00:00Z',
  };

  setUp(() async {
    await GetIt.instance.reset();
    fixture = T2Fixture();
    await fixture.init();
    fixture.backend
      ..reply('GET', '/api/livestream', 200, {...ok(<Object?>[]), 'total': 0})
      ..reply('GET', '/api/me/timetable', 200, ok({'entries': <Object?>[]}))
      ..reply('GET', '/api/me/events', 200, ok([event()]))
      ..reply('DELETE', '/api/me/events/:id', 200, {'message': 'ok'});
    GetIt.instance.registerFactory<StudentLiveSessionsCubit>(
      () => StudentLiveSessionsCubit(
        StudentLiveRepositoryImpl(fakeDio(fixture.backend)),
      ),
    );
    bloc = ScheduleBloc(
      fixture.repository,
      personalEvents: PersonalEventRepository(fakeDio(fixture.backend)),
    );
  });
  tearDown(() async {
    await bloc.close();
    await GetIt.instance.reset();
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('shows personal events and deletes after confirmation', (
    tester,
  ) async {
    await tester.pumpWidget(
      studentApp(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(
              value: t3.authBloc(t3.authAs('STUDENT')),
            ),
            BlocProvider.value(value: bloc),
          ],
          child: const ScheduleScreen(),
        ),
        locale: const Locale('vi'),
      ),
    );
    await tester.runAsync(
      () => bloc.stream.firstWhere((s) => s is ScheduleSuccess),
    );
    await settle(tester);

    final calls = fixture.backend.callsTo('GET', '/api/me/events');
    expect(calls, isNotEmpty);
    expect(
      calls.every(
        (r) =>
            r.queryParameters.containsKey('start') &&
            r.queryParameters.containsKey('end') &&
            !r.queryParameters.containsKey('start_date'),
      ),
      isTrue,
    );
    expect((bloc.state as ScheduleSuccess).selectedDateEvents, hasLength(1));
    expect(
      find.byKey(const Key('schedule_add_personal_event')),
      findsOneWidget,
    );

    final row = find.text('Ôn thi giữa kỳ');
    await tester.scrollUntilVisible(row, 250);
    expect(find.text('Lịch riêng'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('personal_event_delete')));
    await tester.pumpAndSettle();
    fixture.backend.reply('GET', '/api/me/events', 200, ok(<Object?>[]));
    await tester.tap(find.byKey(const Key('personal_event_confirm_delete')));
    await settle(tester);
    // Xoá xong → bloc tải lại ngày đang xem
    await tester.runAsync(() async {
      if ((bloc.state as ScheduleSuccess).selectedDateEvents.isNotEmpty) {
        await bloc.stream
            .firstWhere(
              (s) =>
                  s is ScheduleSuccess &&
                  !s.isLoadingDay &&
                  s.selectedDateEvents.isEmpty,
            )
            .timeout(const Duration(seconds: 5));
      }
    });
    await tester.pumpAndSettle();

    expect(
      fixture.backend.callsTo('DELETE', '/api/me/events/:id'),
      hasLength(1),
    );
    expect((bloc.state as ScheduleSuccess).selectedDateEvents, isEmpty);
    expectNoRenderErrors(tester);
  });
}
