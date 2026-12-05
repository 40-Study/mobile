import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

/// API giả: GET theo [routes], ghi lại PUT; [putError] mô phỏng lỗi BE.
class _Api extends TeacherApi {
  _Api(this.routes, {this.putError}) : super(dio: Dio());
  final Map<String, dynamic> routes;
  final Map<String, dynamic>? putError;
  final puts = <(String, Map<String, dynamic>)>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    for (final e in routes.entries) {
      if (path.endsWith(e.key)) return {'data': e.value};
    }
    throw StateError('unexpected GET $path');
  }

  @override
  Future<dynamic> put(String path, {dynamic data}) async {
    puts.add((path, Map<String, dynamic>.from(data as Map)));
    if (putError != null) {
      final r = RequestOptions(path: path);
      throw DioException(
        requestOptions: r,
        response: Response<dynamic>(
          requestOptions: r,
          statusCode: 409,
          data: putError,
        ),
      );
    }
    return {'message': 'Session updated', 'data': <String, dynamic>{}};
  }
}

// Buổi 18:00–19:30 giờ VN ngày mai (UTC 11:00–12:30)
Map<String, dynamic> _session({String status = 'scheduled'}) {
  final day = teacherVnToday().add(const Duration(days: 1));
  final start = DateTime.utc(day.year, day.month, day.day, 11);
  return {
    'id': 'live-1',
    'class_id': 'c1',
    'class_name': 'PY-12',
    'title': 'Python · Buổi 10',
    'description': 'Ôn tập vòng lặp',
    'location': 'Phòng online',
    'status': status,
    'host_id': 'someone-else',
    'scheduled_at': start.toIso8601String(),
    'scheduled_end_at': start
        .add(const Duration(minutes: 90))
        .toIso8601String(),
  };
}

/// Chọn ngày trong date picker bằng ô nhập tay.
Future<void> _pickDate(WidgetTester tester, String current, DateTime d) async {
  await tester.tap(find.text(current));
  await tester.pumpAndSettle();
  final ml = MaterialLocalizations.of(
    tester.element(find.byType(DatePickerDialog)),
  );
  await tester.tap(find.byIcon(Icons.edit_outlined));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextField),
    ),
    ml.formatCompactDate(d),
  );
  await tester.tap(find.text(ml.okButtonLabel));
  await tester.pumpAndSettle();
}

void main() {
  group('edit live session form', () {
    testWidgets('sends only changed title and description', (tester) async {
      final api = _Api({});
      await tester.pumpWidget(
        _app(TeacherLiveSessionFormScreen(api: api, session: _session())),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sửa buổi live'), findsOneWidget);
      expect(find.text('18:00'), findsOneWidget);
      expect(find.text('19:30'), findsOneWidget);
      expect(find.text('Phòng online'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('teacher_live_form_title')),
        'Python · Buổi 10 (ôn tập)',
      );
      await tester.enterText(
        find.byKey(const Key('teacher_live_form_description')),
        'Làm bài kiểm tra ngắn',
      );
      await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
      await tester.pumpAndSettle();

      expect(api.puts, hasLength(1));
      expect(api.puts.single.$1, '/livestream/live-1');
      expect(api.puts.single.$2, {
        'title': 'Python · Buổi 10 (ôn tập)',
        'description': 'Làm bài kiểm tra ngắn',
      });
    });

    testWidgets('moving the date sends both times in UTC', (tester) async {
      final api = _Api({});
      await tester.pumpWidget(
        _app(TeacherLiveSessionFormScreen(api: api, session: _session())),
      );
      await tester.pumpAndSettle();

      final tomorrow = teacherVnToday().add(const Duration(days: 1));
      final target = DateTime(tomorrow.year + 1, 3, 10);
      await _pickDate(
        tester,
        DateFormat('dd/MM/yyyy').format(tomorrow),
        target,
      );
      await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
      await tester.pumpAndSettle();

      final body = api.puts.single.$2;
      final day =
          '${target.year}-${target.month.toString().padLeft(2, '0')}-10';
      expect(body['scheduled_at'], '${day}T11:00:00Z');
      expect(body['scheduled_end_at'], '${day}T12:30:00Z');
      expect(body.containsKey('title'), isFalse);
    });

    for (final endDayOffset in [1, 2]) {
      testWidgets(
        'moving a live session preserves end day offset $endDayOffset',
        (tester) async {
          final api = _Api({});
          final tomorrow = teacherVnToday().add(const Duration(days: 1));
          final start = DateTime.utc(
            tomorrow.year,
            tomorrow.month,
            tomorrow.day,
            16,
          );
          final duration = Duration(hours: 2 + (endDayOffset - 1) * 24);
          final session = _session()
            ..['scheduled_at'] = start.toIso8601String()
            ..['scheduled_end_at'] = start.add(duration).toIso8601String();
          await tester.pumpWidget(
            _app(TeacherLiveSessionFormScreen(api: api, session: session)),
          );
          await tester.pumpAndSettle();

          final target = DateTime(tomorrow.year + 1, 3, 10);
          await _pickDate(
            tester,
            DateFormat('dd/MM/yyyy').format(tomorrow),
            target,
          );
          await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
          await tester.pumpAndSettle();

          expect(api.puts, hasLength(1));
          final body = api.puts.single.$2;
          final movedStart = DateTime.utc(
            target.year,
            target.month,
            target.day,
            16,
          );
          expect(DateTime.parse(body['scheduled_at'] as String), movedStart);
          expect(
            DateTime.parse(body['scheduled_end_at'] as String),
            movedStart.add(duration),
          );
        },
      );
    }

    testWidgets('blocks a time window that ends before it starts', (
      tester,
    ) async {
      final api = _Api({});
      final session = _session()
        ..['scheduled_end_at'] = _session()['scheduled_at'];
      await tester.pumpWidget(
        _app(TeacherLiveSessionFormScreen(api: api, session: session)),
      );
      await tester.pumpAndSettle();

      final tomorrow = teacherVnToday().add(const Duration(days: 1));
      await _pickDate(
        tester,
        DateFormat('dd/MM/yyyy').format(tomorrow),
        tomorrow.add(const Duration(days: 2)),
      );
      await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
      await tester.pumpAndSettle();

      expect(api.puts, isEmpty);
      expect(find.textContaining('sau giờ bắt đầu'), findsOneWidget);
    });

    testWidgets('ended session only edits title and description', (
      tester,
    ) async {
      final api = _Api({});
      await tester.pumpWidget(
        _app(
          TeacherLiveSessionFormScreen(
            api: api,
            session: _session(status: 'ended'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_live_edit_locked')), findsOneWidget);
      expect(find.text('18:00'), findsNothing);
      expect(find.text('Phòng online'), findsNothing);

      await tester.enterText(
        find.byKey(const Key('teacher_live_form_title')),
        'Python · Buổi 10 xong',
      );
      await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
      await tester.pumpAndSettle();

      expect(api.puts.single.$2, {'title': 'Python · Buổi 10 xong'});
    });

    testWidgets('shows the state conflict message from the server', (
      tester,
    ) async {
      final api = _Api(
        {},
        putError: {'message': 'LIVESTREAM_STATE_CONFLICT', 'error': 'x'},
      );
      await tester.pumpWidget(
        _app(TeacherLiveSessionFormScreen(api: api, session: _session())),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('teacher_live_form_title')),
        'Tên mới cho buổi',
      );
      await tester.tap(find.byKey(const Key('teacher_live_edit_save')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Buổi live đã bắt đầu'), findsOneWidget);
    });
  });

  group('live session detail', () {
    testWidgets('class teacher sees Edit and it opens the form', (
      tester,
    ) async {
      final api = _Api({
        '/classes/me': [
          {'id': 'c1', 'name': 'PY-12', 'status': 'active'},
        ],
        '/livestream/live-1': _session(),
      });
      await tester.pumpWidget(
        _app(TeacherLiveSessionScreen(api: api, sessionId: 'live-1')),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_live_edit')));
      await tester.pumpAndSettle();
      expect(find.byType(TeacherLiveSessionFormScreen), findsOneWidget);
      expect(find.text('Sửa buổi live'), findsOneWidget);
    });

    testWidgets('other teachers see no Edit button', (tester) async {
      final api = _Api({
        '/classes/me': <Map<String, dynamic>>[],
        '/livestream/live-1': _session(status: 'ended'),
      });
      await tester.pumpWidget(
        _app(TeacherLiveSessionScreen(api: api, sessionId: 'live-1')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_live_edit')), findsNothing);
    });
  });
}
