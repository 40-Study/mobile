import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/widgets/home_week_strip.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';

// Thứ Năm 03/12/2026, tuần 30/11 → 06/12
final _now = DateTime(2026, 12, 3, 10);

ChildAttendanceRecord _rec(
  String id,
  ChildAttendanceStatus status,
  DateTime date, {
  String classId = 'k1',
}) =>
    ChildAttendanceRecord(id: id, status: status, classId: classId, date: date);

ParentScheduleItem _session(String id, DateTime start, {String? classId}) =>
    ParentScheduleItem(
      id: id,
      childId: 'c1',
      classId: classId,
      startTime: '19:00',
      childName: '',
      subjectName: 'Toán',
      locationOrLink: '',
      teacherOrRoom: '',
      mode: ParentScheduleMode.offline,
      statusLabel: '',
      startAt: start,
      endAt: start.add(const Duration(minutes: 90)),
    );

void main() {
  group('HomeWeekSummary', () {
    test('should map attendance and upcoming sessions to 7 days', () {
      final summary = HomeWeekSummary.from(
        now: _now,
        records: [
          _rec('a', ChildAttendanceStatus.present, DateTime(2026, 11, 30)),
          _rec('b', ChildAttendanceStatus.late, DateTime(2026, 12)),
          _rec('c', ChildAttendanceStatus.excused, DateTime(2026, 12, 2)),
          // Tuần trước → bỏ
          _rec('d', ChildAttendanceStatus.absent, DateTime(2026, 11, 27)),
        ],
        sessions: [
          _session('s1', DateTime(2026, 12, 3, 19)),
          _session('s2', DateTime(2026, 12, 5, 8)),
          // Tuần sau → không tính
          _session('s3', DateTime(2026, 12, 8, 8)),
        ],
      );
      expect(summary.days.map((d) => d.state), [
        HomeWeekDayState.present,
        HomeWeekDayState.late,
        HomeWeekDayState.excused,
        HomeWeekDayState.upcoming,
        HomeWeekDayState.none,
        HomeWeekDayState.upcoming,
        HomeWeekDayState.none,
      ]);
      expect(summary.done, 3);
      expect(summary.total, 5);
    });

    test('should not count a session twice when attendance exists', () {
      final summary = HomeWeekSummary.from(
        now: DateTime(2026, 12, 3, 19, 30),
        records: [
          _rec('a', ChildAttendanceStatus.absent, DateTime(2026, 12, 3)),
        ],
        // Buổi đang học của cùng lớp, đã điểm danh vắng
        sessions: [_session('s1', DateTime(2026, 12, 3, 19), classId: 'k1')],
      );
      expect(summary.days[3].state, HomeWeekDayState.absent);
      expect(summary.done, 1);
      expect(summary.total, 1);
    });

    testWidgets('should label each day for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      final summary = HomeWeekSummary.from(
        now: _now,
        records: [
          _rec('a', ChildAttendanceStatus.present, DateTime(2026, 11, 30)),
        ],
        sessions: [_session('s1', DateTime(2026, 12, 3, 19))],
      );
      var opened = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentTheme(
            child: Scaffold(
              body: HomeWeekSection(
                summary: summary,
                now: _now,
                onOpen: () => opened++,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.bySemanticsLabel('Thứ Hai, Có mặt'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Thứ Năm, Hôm nay, Sắp học'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Chủ Nhật, Không có buổi'), findsOneWidget);
      await tester.tap(find.text('1/2 buổi'));
      expect(opened, 1);
      handle.dispose();
    });
  });
}
