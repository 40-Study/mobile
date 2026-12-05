import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';

import 'support/flow_app.dart';

const _tabs = ['home', 'schedule', 'learning', 'payment', 'profile'];
const _child = '/api/parent/children/:id';

String _date(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

void _stubFamily(FlowBackend backend) {
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  final absenceRequests = <Map<String, Object?>>[];
  Map<String, Object?> session(String id, DateTime day, String start) => {
    'id': id,
    'class_id': 'k1',
    'class_name': 'Toán 6A',
    'session_number': id == 's-today' ? 3 : 4,
    'date': '${_date(day)}T00:00:00Z',
    'start_time': start,
    'end_time': '23:59:00',
  };
  backend
    ..reply(
      'GET',
      '/api/me/children',
      200,
      ok([
        {
          'id': 'c1',
          'email': 'an@example.test',
          'username': 'an',
          'full_name': 'Bé An',
        },
      ]),
    )
    ..reply(
      'GET',
      '$_child/schedule',
      200,
      ok({
        'weekly_schedule': <Object>[],
        'upcoming_sessions': [
          session('s-today', DateTime.now(), '23:58:00'),
          session('s-next', tomorrow, '08:00:00'),
        ],
      }),
    )
    ..reply('GET', '$_child/timetable', 200, ok({'entries': <Object>[]}))
    ..on(
      'GET',
      '$_child/absence-requests',
      (_) => (
        200,
        ok({
          'items': absenceRequests,
          'total': absenceRequests.length,
          'page': 1,
          'page_size': 20,
        }),
      ),
    )
    ..on('POST', '$_child/absence-requests', (r) {
      final created = <String, Object?>{
        'id': 'ab1',
        'session_id': (r.data as Map)['session_id'],
        'class_name': 'Toán 6A',
        'session_number': 4,
        'session_date': _date(tomorrow),
        'start_time': '08:00',
        'end_time': '23:59',
        'reason': (r.data as Map)['reason'],
        'status': 'pending',
      };
      // Quick link mở list mới nên GET phải phản ánh lần ghi vừa thành công.
      absenceRequests.add(created);
      return (201, ok(created));
    })
    ..reply('GET', '/api/family/link-requests/sent', 200, ok(<Object>[]))
    ..reply('GET', '/api/invitations/pending', 200, ok(<Object>[]));
}

Future<FlowApp> _login(WidgetTester tester) async {
  final app = await FlowApp.start(tester);
  _stubFamily(app.backend);
  await app.loginAs('PARENT', firstTab: 'parent_nav_home');
  return app;
}

Future<void> _openChildren(FlowApp app) async {
  await app.tapKey('parent_nav_profile');
  await app.scrollTap(app.key('parent_account_manage_children'));
  await app.waitFor(find.byType(ManageChildrenScreen));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Parent flow', () {
    testWidgets('should switch between all five tabs', (tester) async {
      final app = await _login(tester);
      expect(app.isSelectedTab('parent_nav_home'), isTrue);
      for (final tab in _tabs.reversed) {
        await app.tapKey('parent_nav_$tab');
        expect(app.isSelectedTab('parent_nav_$tab'), isTrue, reason: tab);
      }
      await app.stop();
    });

    testWidgets('should create absence request from schedule quick link', (
      tester,
    ) async {
      final app = await _login(tester);
      // Lối nhanh "+ Xin phép nghỉ" ở đầu tab Lịch học (con đang chọn)
      await app.tapKey('parent_nav_schedule');
      await app.tapKey('schedule_quick_absence');
      await app.waitFor(find.byType(ChildAbsenceFormScreen));
      await app.waitFor(app.key('absence_session_field'));

      // Thiếu buổi + lý do → không gửi
      await app.scrollTap(app.key('absence_submit'));
      expect(app.backend.callsTo('POST', '$_child/absence-requests'), isEmpty);
      expect(find.byType(ChildAbsenceFormScreen), findsOneWidget);

      await app.tapKey('absence_session_field');
      await app.tapKey('absence_session_s-next');
      await app.enter('absence-reason', 'Con bị sốt');
      await app.scrollTap(app.key('absence_submit'));
      await app.waitGone(find.byType(ChildAbsenceFormScreen));
      // Gửi xong sang danh sách đơn kèm dòng báo
      await app.waitFor(find.byType(ChildAbsenceScreen));
      await app.waitFor(find.textContaining('Con bị sốt'));
      final posts = app.backend.callsTo('POST', '$_child/absence-requests');
      expect(posts, hasLength(1));
      expect(posts.single.uri.path, '/api/parent/children/c1/absence-requests');
      expect(app.lastBody('POST', '$_child/absence-requests'), {
        'session_id': 's-next',
        'reason': 'Con bị sốt',
        'confirm_warnings': false,
      });
      await app.stop();
    });

    testWidgets('should open session detail from schedule and go back', (
      tester,
    ) async {
      final app = await _login(tester);
      await app.tapKey('parent_nav_schedule');
      await app.tapKey('parent_session_s-today');
      await app.waitFor(find.byType(ParentSessionDetailScreen));
      await app.systemBack();
      await app.waitGone(find.byType(ParentSessionDetailScreen));
      expect(app.isSelectedTab('parent_nav_schedule'), isTrue);
      await app.stop();
    });

    testWidgets('should send link request for a new child', (tester) async {
      final app = await _login(tester);
      app.backend.reply(
        'POST',
        '/api/family/link-requests',
        201,
        ok({'id': 'lr1', 'status': 'pending'}),
      );
      await _openChildren(app);
      await app.tapKey('manage_children_add');
      await app.waitFor(find.byType(AddChildScreen));
      await app.scrollTap(app.key('link_child_submit'));
      expect(app.backend.callsTo('POST', '/api/family/link-requests'), isEmpty);
      await app.enter('link_child_email', 'con@example.test');
      await app.scrollTap(app.key('link_child_submit'));
      // Email hợp lệ vẫn chưa đủ: backend yêu cầu ngày sinh của con.
      expect(app.backend.callsTo('POST', '/api/family/link-requests'), isEmpty);
      expect(find.text(vi.parentLinkDobRequired), findsOneWidget);
      await app.scrollTap(app.key('link_child_dob'));
      await app.waitFor(find.byType(DatePickerDialog));
      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      final selectedDob = _date(picker.initialDate!);
      final confirmLabel = MaterialLocalizations.of(
        tester.element(find.byType(DatePickerDialog)),
      ).okButtonLabel;
      await app.tap(find.text(confirmLabel));
      await app.scrollTap(app.key('link_child_submit'));
      await app.waitGone(find.byType(AddChildScreen));
      await app.waitFor(find.byType(ManageChildrenScreen));
      expect(
        app.backend.callsTo('POST', '/api/family/link-requests'),
        hasLength(1),
      );
      expect(app.lastBody('POST', '/api/family/link-requests'), {
        'student_email': 'con@example.test',
        'relationship': 'parent',
        'student_date_of_birth': selectedDob,
      });
      await app.stop();
    });

    testWidgets('should unlink child only after confirmation', (tester) async {
      final app = await _login(tester);
      app.backend.reply('DELETE', '/api/family/children/:id', 200, ok(null));
      await _openChildren(app);
      // Huỷ liên kết nằm ở Chi tiết con
      await app.tapKey('child_card_c1');
      await app.waitFor(find.byType(ChildDetailScreen));
      await app.scrollTap(app.key('unlink_child_c1'));
      await app.tap(find.text(vi.parentNo));
      expect(
        app.backend.callsTo('DELETE', '/api/family/children/:id'),
        isEmpty,
      );
      await app.scrollTap(app.key('unlink_child_c1'));
      await app.tapKey('unlink_child_confirm');
      expect(
        app.backend
            .callsTo('DELETE', '/api/family/children/:id')
            .single
            .uri
            .path,
        '/api/family/children/c1',
      );
      await app.stop();
    });
  });
}
