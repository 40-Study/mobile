import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_columns_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_gradebook_screen.dart';
import 'package:study/features/teacher/presentation/leave/teacher_leave_list_screen.dart';
import 'package:study/features/teacher/presentation/notifications/teacher_notifications_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_schedule_screen.dart';

import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_expandable_calendar.dart';

import '../../support/teacher_screen_fixtures.dart';

const _longQaText =
    'Nội dung dài để kiểm tra ở chế độ chữ lớn trên màn hình hẹp. ';

class _Api extends TeacherFixtureApi {
  final columns = <Map<String, dynamic>>[
    {
      'id': 'a',
      'name': 'Điểm A',
      'grade_type': 'assignment',
      'max_score': 10,
      'weight': 1,
    },
    {
      'id': 'b',
      'name': 'Điểm B',
      'grade_type': 'quiz',
      'max_score': 10,
      'weight': 1,
    },
  ];
  List<String>? reordered;
  String? deleted;
  Map<String, dynamic>? reminderWrite;
  var reminderEnabled = true;
  var reminderReads = 0;
  num? gradeScore;
  int gradeReads = 0;
  final timetableQueries = <Map<String, dynamic>>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) {
    if (path == '/me/timetable' && query != null) timetableQueries.add(query);
    if (path == '/me/leave-requests') {
      return Future.value({
        'data': {
          'total': 1,
          'leave_requests': [
            {
              'id': 'qa-pending',
              'status': 'pending',
              'reason': _longQaText * 20,
              'from_date': '2026-12-01',
              'to_date': '2026-12-10',
            },
          ],
        },
      });
    }
    if (path == '/notifications/') {
      return Future.value({
        'data': {
          'total': 1,
          'notifications': [
            {
              'id': 'qa-notification',
              'title': _longQaText * 6,
              'content': _longQaText * 20,
              'is_read': true,
            },
          ],
        },
      });
    }
    if (path.endsWith('/grade-columns')) return Future.value({'data': columns});
    if (path.endsWith('/reminders/settings')) {
      reminderReads++;
      return Future.value({
        'data': [
          {
            'event_type': 'class_session',
            'is_enabled': reminderEnabled,
            'remind_before_minutes': [10],
            'channels': ['push'],
          },
        ],
      });
    }
    if (path.endsWith('/grades')) {
      gradeReads++;
      return Future.value({
        'data': {
          'columns': columns,
          'students': [
            if (gradeScore != null)
              {
                'student_id': 'student',
                'student_name': 'Nguyễn Minh An',
                'grades': [
                  {
                    'id': 'saved',
                    'title': 'Điểm A',
                    'grade_type': 'assignment',
                    'score': gradeScore,
                    'max_score': 10,
                    'feedback': '',
                  },
                ],
              },
          ],
        },
      });
    }
    if (path.endsWith('/attendances'))
      return Future.value({
        'data': [
          {'student_id': 'student', 'status': 'absent'},
        ],
      });
    return super.get(path, query: query);
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    if (path == '/reminders/settings') {
      reminderWrite = Map<String, dynamic>.from(data as Map);
      reminderEnabled = reminderWrite!['is_enabled'] as bool;
      return {'data': reminderWrite};
    }
    if (path == '/grades/saved') {
      gradeScore = data['score'] as num;
      return {
        'data': {'id': 'saved', ...Map<String, dynamic>.from(data as Map)},
      };
    }
    if (path.endsWith('/reorder')) {
      reordered = List<String>.from(data['column_ids'] as List);
      final ordered = [
        for (final id in reordered!) columns.singleWhere((c) => c['id'] == id),
      ];
      columns
        ..clear()
        ..addAll(ordered);
      return {'data': true};
    }
    throw StateError('Unexpected write');
  }

  @override
  Future<dynamic> delete(String path, {dynamic data}) async {
    deleted = path;
    columns.removeWhere((c) => path.endsWith('/${c['id']}'));
    return {'data': true};
  }
}

void main() {
  testWidgets('dev supplement sample can be submitted separately', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherScheduleScreen(
          api: _Api(),
          organizationId: null,
          workplaceLabel: 'Cá nhân',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tùy chọn lịch dạy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử gửi bổ sung giờ dạy'));
    await tester.pumpAndSettle();
    final field = find.widgetWithText(TextField, 'Nội dung bổ sung');
    await tester.ensureVisible(field);
    await tester.enterText(field, 'Đã đối chiếu nội dung giờ dạy.');
    await tester.pumpAndSettle();
    final submit = find.text('Gửi thử');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Đã gửi thử'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'pending leave and long notification fit at 320dp in $brightness',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final api = _Api();
        Future<void> show(Widget page) async {
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('vi'),
              supportedLocales: appSupportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              key: ValueKey(page.runtimeType),
              theme: ThemeData(brightness: brightness),
              home: page,
            ),
          );
          await tester.pumpAndSettle();
        }

        await show(TeacherLeaveListScreen(api: api));
        final pending = find.text('Chờ duyệt');
        expect(pending, findsNWidgets(2));
        await tester.tap(
          find.descendant(of: find.byType(Dismissible), matching: pending),
        );
        await tester.pumpAndSettle();
        expect(find.text('Chi tiết đơn xin nghỉ'), findsOneWidget);
        expect(find.text(_longQaText * 20), findsOneWidget);
        expect(tester.takeException(), isNull);
        await show(TeacherNotificationsScreen(api: api));
        await tester.tap(find.text(_longQaText * 6));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(SelectableText), findsOneWidget);
        await tester.tap(find.text('Đóng'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'turning reminders off sends false and rereads persisted settings',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherRemindersScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(api.reminderWrite?['is_enabled'], false);
      expect(api.reminderReads, 2);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        false,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherRemindersScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        false,
      );
    },
  );

  testWidgets('editing a saved grade rereads the updated record', (
    tester,
  ) async {
    final api = _Api()..gradeScore = 7;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherGradebookScreen(
          api: api,
          classId: 'teacher-class',
          canWrite: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('7 / 10'), findsOneWidget);
    await tester.tap(find.byTooltip('Sửa điểm Điểm A'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Điểm'), '8.5');
    await tester.tap(find.widgetWithText(FilledButton, 'Lưu'));
    await tester.pumpAndSettle();
    expect(api.gradeReads, 2);
    expect(find.text('8,5 / 10'), findsOneWidget);
    expect(find.text('7 / 10'), findsNothing);
  });

  testWidgets('calendar swipes by week and month and hides Today for today', (
    tester,
  ) async {
    final today = DateTime(2026, 11, 30);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherScheduleScreen(
          api: _Api(),
          organizationId: null,
          workplaceLabel: 'Cá nhân',
          now: () => today,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final calendar = find.byType(TeacherExpandableCalendar);
    final todayButton = find.descendant(
      of: calendar,
      matching: find.text('Hôm nay'),
    );
    expect(todayButton, findsNothing);
    await tester.drag(calendar, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TeacherExpandableCalendar>(calendar).selectedDate,
      DateTime(2026, 12, 7),
    );
    await tester.tap(todayButton);
    await tester.pumpAndSettle();
    expect(todayButton, findsNothing);
    await tester.tap(find.byTooltip('Mở rộng lịch tháng'));
    await tester.pumpAndSettle();
    await tester.drag(calendar, const Offset(180, 0));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TeacherExpandableCalendar>(calendar).selectedDate,
      DateTime(2026, 10, 30),
    );
  });

  testWidgets('empty weeks keep both calendar navigation controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherScheduleScreen(
          api: _Api(),
          organizationId: null,
          workplaceLabel: 'Cá nhân',
        ),
      ),
    );
    await tester.pumpAndSettle();
    final previous = find.byKey(const ValueKey('teacher-calendar-previous'));
    final next = find.byKey(const ValueKey('teacher-calendar-next'));
    for (final arrow in [next, previous, previous]) {
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      expect(next, findsOneWidget);
      expect(previous, findsOneWidget);
    }

    expect(find.text('Không có buổi dạy trong tuần này.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('a week crossing months requests every visible day', (
    tester,
  ) async {
    final api = _Api();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: TeacherScheduleScreen(
          api: api,
          organizationId: null,
          workplaceLabel: 'Cá nhân',
        ),
      ),
    );
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('teacher-calendar-next'));
    final calendar = find.byType(TeacherExpandableCalendar);
    for (var attempt = 0; attempt < 10; attempt++) {
      final weekStart = tester
          .widget<TeacherExpandableCalendar>(calendar)
          .weekStart;
      final weekEnd = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day + 6,
      );
      if (weekStart.month != weekEnd.month) {
        final range = api.timetableQueries.last;
        expect(
          range['sessions_from'].toString().compareTo(teacherDate(weekStart)),
          lessThanOrEqualTo(0),
        );
        expect(
          range['sessions_to'].toString().compareTo(teacherDate(weekEnd)),
          greaterThanOrEqualTo(0),
        );
        return;
      }
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    fail('No cross-month week reached');
  });
  testWidgets('class has direct assignment and grade tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,

        home: TeacherClassScreen(
          api: _Api(),
          classId: 'teacher-class',
          workplaceLabel: 'Cá nhân',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).tabs.length, 5);
    await tester.ensureVisible(find.widgetWithText(Tab, 'Bài tập'));
    await tester.tap(find.widgetWithText(Tab, 'Bài tập'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo bài tập'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'grade columns reorder sends complete ID order and removal resets selection',
    (tester) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: TeacherGradebookScreen(
            api: api,
            classId: 'teacher-class',
            canWrite: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Điểm A').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Quản lý cột điểm'));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherGradeColumnsScreen), findsOneWidget);
      await tester.tap(find.byTooltip('Thao tác cột Điểm A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Di chuyển xuống'));
      await tester.pumpAndSettle();
      expect(api.reordered, ['b', 'a']);
      await tester.tap(find.byTooltip('Thao tác cột Điểm A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa cấu hình cột'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Xác nhận'));
      await tester.pumpAndSettle();
      expect(api.deleted, '/classes/teacher-class/grade-columns/a');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<DropdownButtonFormField<String>>(
              find.byType(DropdownButtonFormField<String>),
            )
            .initialValue,
        isNull,
      );
    },
  );
  testWidgets('bulk present never overwrites an existing absent status', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,

        home: TeacherAttendanceScreen(
          api: _Api(),
          classId: 'teacher-class',
          sessionId: 'teacher-session',
          title: 'Lớp toán',
          now: () =>
              DateUtils.dateOnly(DateTime.now()).add(const Duration(hours: 23)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Cả lớp đã có trạng thái nên không còn thao tác hàng loạt
    expect(find.textContaining('bạn còn lại'), findsNothing);
    expect(find.textContaining('Đánh dấu cả lớp'), findsNothing);
    expect(find.textContaining('Chưa lưu'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'teaching schedule switches month and keeps reminders in its own menu',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: Scaffold(
            body: TeacherScheduleScreen(
              api: _Api(),
              organizationId: null,
              workplaceLabel: 'Cá nhân',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Mở rộng lịch tháng'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Tùy chọn lịch dạy'));
      await tester.pumpAndSettle();
      expect(find.text('Nhắc lịch'), findsOneWidget);
    },
  );
}
