import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/presentation/home/widgets/assignment_list.dart';
import 'package:study/features/student/presentation/home/widgets/home_today_timeline.dart';
import 'package:study/features/student/presentation/home/widgets/home_todo_card.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/widgets.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('vi'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

final _now = DateTime(2026, 12, 23, 9, 30);

void main() {
  group('HomeTodoCard', () {
    testWidgets('overdue first, others summarised in rest line', (
      tester,
    ) async {
      StudentAssignment? opened;
      var seeAll = 0;
      await tester.pumpWidget(
        _app(
          HomeTodoCard(
            now: _now,
            openCount: 3,
            // Cố tình xếp sai thứ tự: bài quá hạn phải lên đầu
            assignments: [
              StudentAssignment(
                id: 'later',
                title: 'Bài viết Ngữ văn',
                dueDate: _now.add(const Duration(days: 3)),
              ),
              StudentAssignment(
                id: 'late',
                title: 'Trắc nghiệm Hình học',
                dueDate: _now.subtract(const Duration(days: 1)),
                courseName: 'Toán 10',
              ),
              StudentAssignment(
                id: 'today',
                title: 'Bài tập Lý',
                dueDate: _now.add(const Duration(hours: 2)),
              ),
            ],
            onOpen: (a) => opened = a,
            onSeeAll: () => seeAll++,
          ),
        ),
      );

      expect(find.text('LÀM TRƯỚC · QUÁ HẠN'), findsOneWidget);
      expect(find.text('Trắc nghiệm Hình học'), findsOneWidget);
      expect(find.textContaining('Toán 10'), findsOneWidget);
      // Bài còn lại theo thứ tự hạn gần trước
      expect(
        find.text('Còn 2 việc: Bài tập Lý, Bài viết Ngữ văn'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('urgent_task_action')));
      expect(opened?.id, 'late');
      await tester.tap(find.byKey(const Key('urgent_task_rest')));
      expect(seeAll, 1);
    });

    testWidgets('due today uses warning label, no rest line when alone', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          HomeTodoCard(
            now: _now,
            openCount: 1,
            assignments: [
              StudentAssignment(
                id: 'today',
                title: 'Bài tập Lý',
                dueDate: _now.add(const Duration(hours: 2)),
              ),
            ],
          ),
        ),
      );

      expect(find.text('LÀM TRƯỚC · HẠN HÔM NAY'), findsOneWidget);
      final card = tester.widget<UrgentTaskCard>(find.byType(UrgentTaskCard));
      expect(card.tone, UrgentTaskTone.warning);
      expect(find.byKey(const Key('urgent_task_rest')), findsNothing);
    });

    testWidgets('rest count includes items cut from Home', (tester) async {
      await tester.pumpWidget(
        _app(
          HomeTodoCard(
            now: _now,
            openCount: 8,
            assignments: [
              StudentAssignment(
                id: 'a',
                title: 'A',
                dueDate: _now.add(const Duration(days: 2)),
              ),
              StudentAssignment(
                id: 'b',
                title: 'B',
                dueDate: _now.add(const Duration(days: 4)),
              ),
            ],
          ),
        ),
      );

      expect(find.text('LÀM TRƯỚC'), findsOneWidget);
      expect(find.text('Còn 7 việc: B, …'), findsOneWidget);
    });

    testWidgets('no open assignment keeps the empty state', (tester) async {
      await tester.pumpWidget(
        _app(HomeTodoCard(now: _now, openCount: 0, assignments: const [])),
      );

      expect(find.byType(UrgentTaskCard), findsNothing);
      expect(find.byType(AssignmentList), findsOneWidget);
    });
  });

  group('HomeTodayTimeline', () {
    final done = ScheduleItemModel(
      id: 'done',
      title: 'Tiếng Anh',
      type: 'class',
      startTime: DateTime(2026, 12, 23, 7),
      endTime: DateTime(2026, 12, 23, 8),
    );
    final liveItem = ScheduleItemModel(
      id: 'live',
      title: 'Toán (Đại số 10)',
      type: 'livestream',
      livestreamId: 'LS-1',
      startTime: DateTime(2026, 12, 23, 9),
      endTime: DateTime(2026, 12, 23, 10, 30),
    );
    final upcoming = ScheduleItemModel(
      id: 'next',
      title: 'Ngữ văn',
      type: 'class',
      startTime: DateTime(2026, 12, 23, 14),
      endTime: DateTime(2026, 12, 23, 15),
    );
    const session = StudentLiveSession(
      id: 'ls-1',
      title: 'Toán live',
      status: 'live',
    );

    test('merges live session into its schedule item and keeps order', () {
      final slots = buildHomeTimelineSlots(
        items: [upcoming, liveItem, done],
        liveSessions: const [session],
        now: _now,
      );

      expect(slots.map((s) => s.item?.id), ['done', 'live', 'next']);
      expect(slots.map((s) => s.state), [
        DayTimelineState.done,
        DayTimelineState.live,
        DayTimelineState.upcoming,
      ]);
      expect(slots[1].live, session);
    });

    test('no sessions today → no slots (section hidden)', () {
      expect(
        buildHomeTimelineSlots(
          items: const [],
          liveSessions: const [],
          now: _now,
        ),
        isEmpty,
      );
    });

    testWidgets('live session shows Join button', (tester) async {
      StudentLiveSession? joined;
      await tester.pumpWidget(
        _app(
          HomeTodayTimeline(
            slots: buildHomeTimelineSlots(
              items: [done, liveItem, upcoming],
              liveSessions: const [session],
              now: _now,
            ),
            onItemTap: (_) {},
            onJoin: (s) => joined = s,
          ),
        ),
      );

      expect(find.text('ĐANG DIỄN RA · đến 10:30'), findsOneWidget);
      expect(find.text('Vào lớp'), findsOneWidget);
      expect(find.text('Tiếng Anh'), findsOneWidget);
      expect(find.text('Ngữ văn'), findsOneWidget);
      await tester.tap(find.byKey(const Key('day_timeline_live_action')));
      expect(joined, session);
    });

    testWidgets('ongoing class without live session has no Join button', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          HomeTodayTimeline(
            slots: buildHomeTimelineSlots(
              items: [liveItem],
              liveSessions: const [],
              now: _now,
            ),
            onItemTap: (_) {},
            onJoin: (_) {},
          ),
        ),
      );

      expect(find.byType(DayTimelineLiveCard), findsOneWidget);
      expect(find.text('Vào lớp'), findsNothing);
    });
  });
}
