import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/personal_event/presentation/personal_event_sheets.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/presentation/home/widgets/schedule_timeline.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';

import '../../support/teacher_screen_fixtures.dart';

class _StudentRepository extends Mock implements StudentRepository {}

/// Repository giả: giữ danh sách trong bộ nhớ, ghi lại thao tác.
class _FakeEvents extends PersonalEventRepository {
  _FakeEvents(this.events) : super(Dio());

  final List<PersonalEvent> events;
  final created = <PersonalEventDraft>[];
  final deleted = <String>[];
  final listCalls = <(DateTime, DateTime)>[];

  @override
  Future<ApiResult<List<PersonalEvent>>> list(
    DateTime from,
    DateTime to,
  ) async {
    listCalls.add((from, to));
    return Result.success([
      for (final e in events)
        if (e.start.isBefore(to) && e.end.isAfter(from)) e,
    ]);
  }

  @override
  Future<ApiResult<PersonalEvent>> create(PersonalEventDraft draft) async {
    created.add(draft);
    final e = PersonalEvent(
      id: 'new',
      title: draft.title,
      start: draft.start,
      end: draft.end,
    );
    events.add(e);
    return Result.success(e);
  }

  @override
  Future<ApiResult<void>> delete(String id) async {
    deleted.add(id);
    events.removeWhere((e) => e.id == id);
    return const Result.success(null);
  }
}

class _FailingEvents extends _FakeEvents {
  _FailingEvents() : super([]);

  @override
  Future<ApiResult<List<PersonalEvent>>> list(
    DateTime from,
    DateTime to,
  ) async => const Result.failure(NetworkFailure());
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: child,
);

void main() {
  setUpAll(() => registerFallbackValue(DateTime(2000)));

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  PersonalEvent study() => PersonalEvent(
    id: 'e1',
    title: 'Ôn thi giữa kỳ',
    start: today.add(const Duration(hours: 20)),
    end: today.add(const Duration(hours: 21)),
    location: 'Thư viện tầng 3',
    reminderMinutes: 30,
  );

  late _StudentRepository student;
  setUp(() {
    student = _StudentRepository();
    final cls = ScheduleItemModel(
      id: 's1',
      title: 'Python cơ bản',
      type: 'class',
      startTime: today.add(const Duration(hours: 18)),
      endTime: today.add(const Duration(hours: 19, minutes: 30)),
    );
    when(
      () => student.getTodaySchedule(),
    ).thenAnswer((_) async => Result.success([cls]));
    when(
      () => student.getScheduleByDate(any()),
    ).thenAnswer((_) async => Result.success([cls]));
    when(
      () => student.getEventDates(any()),
    ).thenAnswer((_) async => const Result.success(<DateTime>{}));
  });

  group('ScheduleBloc personal events', () {
    test('merges events of the day and marks their dates', () async {
      final events = _FakeEvents([study()]);
      final bloc = ScheduleBloc(student, personalEvents: events)
        ..add(const ScheduleStarted());
      final state =
          await bloc.stream.firstWhere((s) => s is ScheduleSuccess)
              as ScheduleSuccess;
      expect(state.selectedDateEvents.map((e) => e.id), ['e1']);
      expect(state.eventDates, contains(today));
      await bloc.close();
    });

    test('opens on initial date from reminder', () async {
      final day = today.add(const Duration(days: 3));
      final bloc = ScheduleBloc(student, personalEvents: _FakeEvents([]))
        ..add(ScheduleStarted(date: day));
      final state =
          await bloc.stream.firstWhere((s) => s is ScheduleSuccess)
              as ScheduleSuccess;
      expect(state.selectedDate, day);
      verify(() => student.getScheduleByDate(day)).called(1);
      await bloc.close();
    });

    test('event load failure keeps class schedule', () async {
      final bloc = ScheduleBloc(student, personalEvents: _FailingEvents())
        ..add(const ScheduleStarted());
      final state =
          await bloc.stream.firstWhere((s) => s is ScheduleSuccess)
              as ScheduleSuccess;
      expect(state.selectedDateItems, hasLength(1));
      expect(state.selectedDateEvents, isEmpty);
      await bloc.close();
    });
  });

  group('Personal event sheets', () {
    testWidgets('form rejects end before start without calling backend', (
      tester,
    ) async {
      final events = _FakeEvents([]);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: PersonalEventFormSheet(
              repository: events,
              event: PersonalEvent(
                id: 'e1',
                title: 'Ôn thi',
                start: today.add(const Duration(hours: 21)),
                end: today.add(const Duration(hours: 20)),
              ),
            ),
          ),
        ),
      );
      expect(find.text('Sửa lịch riêng'), findsOneWidget);
      expect(find.text('Phải sau giờ bắt đầu'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('personal_event_save')));
      await tester.tap(find.byKey(const Key('personal_event_save')));
      await tester.pump();
      expect(events.created, isEmpty);
    });

    testWidgets('form requires a title then creates the event', (tester) async {
      final events = _FakeEvents([]);
      PersonalEvent? saved;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  final change = await openPersonalEventCreate(
                    context,
                    events,
                    date: today,
                  );
                  if (change is PersonalEventSaved) saved = change.event;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Thêm lịch riêng'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('personal_event_save')));
      await tester.tap(find.byKey(const Key('personal_event_save')));
      await tester.pumpAndSettle();
      expect(find.text('Nhập tên lịch'), findsOneWidget);
      expect(events.created, isEmpty);

      await tester.enterText(
        find.byKey(const Key('personal_event_title')),
        'Sinh nhật Linh',
      );
      await tester.tap(find.byKey(const Key('personal_event_all_day')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('personal_event_save')));
      await tester.tap(find.byKey(const Key('personal_event_save')));
      await tester.pumpAndSettle();

      final draft = events.created.single;
      expect(draft.title, 'Sinh nhật Linh');
      expect(draft.isAllDay, isTrue);
      expect(draft.start, today);
      expect(
        draft.end,
        DateTime(today.year, today.month, today.day, 23, 59, 59),
      );
      expect(saved?.id, 'new');
      expect(find.text('Đã lưu lịch riêng'), findsOneWidget);
    });

    testWidgets('detail sheet deletes after confirmation', (tester) async {
      final event = study();
      final events = _FakeEvents([event]);
      PersonalEventChange? change;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async => change = await openPersonalEventDetail(
                  context,
                  events,
                  event,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Lịch riêng · chỉ bạn thấy'), findsOneWidget);
      expect(find.text('Thư viện tầng 3'), findsOneWidget);
      expect(find.text('30 phút'), findsOneWidget);

      await tester.tap(find.byKey(const Key('personal_event_delete')));
      await tester.pumpAndSettle();
      expect(find.text('Xoá "Ôn thi giữa kỳ"?'), findsOneWidget);
      expect(events.deleted, isEmpty);
      await tester.tap(find.byKey(const Key('personal_event_confirm_delete')));
      await tester.pumpAndSettle();
      expect(events.deleted, ['e1']);
      expect(change, isA<PersonalEventDeleted>());
    });
  });

  testWidgets('teacher schedule shows personal event rows and add button', (
    tester,
  ) async {
    final events = _FakeEvents([study()]);
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: TeacherScheduleScreen(
            api: TeacherFixtureApi(),
            organizationId: null,
            workplaceLabel: 'Cá nhân',
            initialDate: today,
            personalEvents: events,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(events.listCalls, isNotEmpty);
    expect(find.text('Ôn thi giữa kỳ'), findsOneWidget);
    expect(find.text('Lịch riêng'), findsOneWidget);
    expect(find.byKey(const Key('teacher_schedule_new_event')), findsOneWidget);

    await tester.tap(find.text('Ôn thi giữa kỳ'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('personal_event_edit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('single timeline card shows the personal badge', (tester) async {
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: ScheduleTimeline(
            items: [
              ScheduleTimelineItemData(
                time: '20:00 - 21:00',
                title: 'Ôn thi',
                subtitle: '',
                type: ScheduleItemType.deadline,
                badge: 'Lịch riêng',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Lịch riêng'), findsOneWidget);
    expect(find.text('Hạn nộp'), findsNothing);
  });
}
