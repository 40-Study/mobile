import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_attendance_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_session_screen.dart';

import 'support/flow_app.dart';

const _class = {
  'id': 'k1',
  'name': 'Toán 6A',
  'status': 'active',
  'can_manage': true,
  'can_assign_teachers': true,
};
const _session = {
  'id': 's1',
  'class_id': 'k1',
  'date': '2026-12-02',
  'start_time': '08:00',
  'end_time': '09:30',
  'topic': 'Phân số',
  'status': 'scheduled',
};
const _bulk = '/api/sessions/:id/attendances/bulk';

Future<FlowApp> _login(WidgetTester tester) async {
  final app = await FlowApp.start(tester);
  var saved = <Object?>[];
  app.backend
    ..reply(
      'GET',
      '/api/me/organizations',
      200,
      ok({'organizations': <Object>[], 'total': 0}),
    )
    ..reply('GET', '/api/me/timetable', 200, ok({'entries': <Object>[]}))
    ..reply(
      'GET',
      '/api/classes',
      200,
      ok({
        'classes': [_class],
        'total': 1,
      }),
    )
    ..reply('GET', '/api/classes/:id', 200, ok(_class))
    ..reply('GET', '/api/classes/:id/schedules', 200, ok(<Object>[]))
    ..reply(
      'GET',
      '/api/classes/:id/teachers',
      200,
      ok({'teachers': <Object>[], 'total': 0}),
    )
    ..reply(
      'GET',
      '/api/classes/:id/sessions',
      200,
      ok({
        'data': [_session],
        'total': 1,
      }),
    )
    ..reply('GET', '/api/classes/:id/sessions/:sid', 200, ok(_session))
    ..reply(
      'GET',
      '/api/classes/:id/students',
      200,
      ok({
        'students': [
          {'id': 'st1', 'student_id': 'st1', 'full_name': 'Nguyễn Minh An'},
          {'id': 'st2', 'student_id': 'st2', 'full_name': 'Trần Bảo Ngọc'},
        ],
        'total': 2,
      }),
    )
    // Route cụ thể đăng ký sau để thắng /classes/:id
    ..reply(
      'GET',
      '/api/classes/me',
      200,
      ok({
        'classes': [_class],
      }),
    )
    ..on('GET', '/api/sessions/:id/attendances', (_) => (200, ok(saved)))
    ..on('POST', _bulk, (r) {
      saved = List<Object?>.from((r.data as Map)['attendances'] as List);
      return (200, ok(null));
    });
  await app.loginAs('TEACHER', firstTab: 'teacher_nav_0');
  return app;
}

Future<void> _openAttendance(FlowApp app) async {
  await app.tapKey('teacher_nav_2');
  await app.tapKey('teacher_class_k1');
  await app.waitFor(find.byType(TeacherClassScreen));
  await app.tapKey('teacher_class_tab_sessions');
  await app.tapKey('teacher_session_s1');
  await app.waitFor(find.byType(TeacherSessionScreen));
  await app.tapKey('teacher_open_attendance');
  await app.waitFor(find.byType(TeacherAttendanceScreen));
  await app.waitFor(app.key('attendance_row_st1'));
}

/// Status sheet: mở dòng học sinh trước khi chọn trạng thái trên native UI.
Future<void> _mark(FlowApp app, String studentId, String status) async {
  await app.tapKey('attendance_row_$studentId');
  await app.tapKey('attendance_${studentId}_$status');
  await app.waitGone(app.key('attendance_${studentId}_$status'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Teacher flow', () {
    testWidgets('should switch between all five tabs', (tester) async {
      final app = await _login(tester);
      expect(app.isSelectedTab('teacher_nav_0'), isTrue);
      for (final i in [4, 3, 2, 1, 0]) {
        await app.tapKey('teacher_nav_$i');
        expect(app.isSelectedTab('teacher_nav_$i'), isTrue, reason: '$i');
      }
      await app.stop();
    });

    testWidgets('should open class, session and save attendance', (
      tester,
    ) async {
      final app = await _login(tester);
      await _openAttendance(app);
      // Chưa đổi gì → nút lưu không gọi API
      await app.tapKey('attendance_save');
      expect(app.backend.callsTo('POST', _bulk), isEmpty);

      await _mark(app, 'st1', 'present');
      await _mark(app, 'st2', 'absent');
      await app.tapKey('attendance_save');
      await app.waitFor(find.text(vi.teacherAttendanceSaved));
      final posts = app.backend.callsTo('POST', _bulk);
      expect(posts.single.uri.path, '/api/sessions/s1/attendances/bulk');
      expect(posts.single.data, {
        'attendances': [
          {'student_id': 'st1', 'status': 'present', 'note': ''},
          {'student_id': 'st2', 'status': 'absent', 'note': ''},
        ],
      });
      // Đã lưu → back thoát luôn, không hỏi
      await app.systemBack();
      await app.waitGone(find.byType(TeacherAttendanceScreen));
      expect(find.byType(TeacherSessionScreen), findsOneWidget);
      await app.stop();
    });

    testWidgets('should mark all students present', (tester) async {
      final app = await _login(tester);
      await _openAttendance(app);
      await app.tapKey('attendance_mark_all');
      await app.tapKey('attendance_save');
      await app.waitFor(find.text(vi.teacherAttendanceSaved));
      final rows = app.lastBody('POST', _bulk)['attendances'] as List;
      expect(rows.map((e) => (e as Map)['status']), ['present', 'present']);
      await app.stop();
    });

    testWidgets('should guard unsaved attendance on back', (tester) async {
      final app = await _login(tester);
      await _openAttendance(app);
      await _mark(app, 'st1', 'late');
      await app.systemBack();
      await app.tapKey('attendance_unsaved_stay');
      expect(find.byType(TeacherAttendanceScreen), findsOneWidget);
      await app.systemBack();
      await app.tapKey('attendance_unsaved_discard');
      await app.waitGone(find.byType(TeacherAttendanceScreen));
      expect(app.backend.callsTo('POST', _bulk), isEmpty);
      await app.stop();
    });
  });
}
