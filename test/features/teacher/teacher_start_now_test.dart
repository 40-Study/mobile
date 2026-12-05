import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';

const _startPath = '/classes/class/sessions/start-now';

DioException _http(int status, Map<String, dynamic> body) => DioException(
  requestOptions: RequestOptions(path: _startPath),
  type: DioExceptionType.badResponse,
  response: Response<dynamic>(
    requestOptions: RequestOptions(path: _startPath),
    statusCode: status,
    data: body,
  ),
);

Map<String, dynamic> _ok({bool already = false}) => {
  'message': 'Class session started',
  'data': {
    'session_id': 'sess-1',
    'class_id': 'class',
    'livestream_id': 'live-1',
    'room_name': 'room',
    'join_url': '/rooms/live-1',
    'date': '2026-12-04',
    'start_time': '19:42',
    'end_time': '20:42',
    'already_running': already,
  },
};

class _Api extends TeacherApi {
  _Api({this.status = 'active', this.canManage = true}) : super(dio: Dio());
  final String status;
  final bool canManage;

  /// Kết quả lần lượt cho start-now: Map = 200, DioException = lỗi.
  final List<Object> startReplies = [];
  Completer<void>? gate;
  final List<({String path, dynamic data})> posts = [];

  int get startCalls => posts.where((p) => p.path == _startPath).length;
  List<String> get joins => [
    for (final p in posts)
      if (p.path.endsWith('/join')) p.path,
  ];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/classes/class') {
      return {
        'data': {
          'id': 'class',
          'name': 'Lớp Dart',
          'status': status,
          'can_manage': canManage,
        },
      };
    }
    return {
      'data': {'teachers': <dynamic>[], 'students': <dynamic>[], 'total': 0},
    };
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add((path: path, data: data));
    if (path == _startPath) {
      await gate?.future;
      final reply = startReplies.removeAt(0);
      if (reply is DioException) throw reply;
      return reply;
    }
    // Join thiếu token → teacherJoinLive ném lỗi, không mở LiveKit trong test
    return <String, dynamic>{};
  }
}

Future<void> _pump(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherClassScreen(
        // Mỗi api một State mới (pump liên tiếp trong một test)
        key: ObjectKey(api),
        api: api,
        classId: 'class',
        workplaceLabel: '',
        // 12:42 UTC = 19:42 giờ VN
        clock: () => DateTime.utc(2026, 12, 4, 12, 42),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _startButton = find.byKey(const Key('teacher_class_start_now'));
final _submit = find.byKey(const Key('teacher_start_now_submit'));

Future<void> _openSheet(WidgetTester tester) async {
  await tester.tap(_startButton);
  await tester.pumpAndSettle();
}

void main() {
  group('Dạy ngay', () {
    testWidgets('button hidden when class not active or not manageable', (
      tester,
    ) async {
      await _pump(tester, _Api(status: 'draft'));
      expect(_startButton, findsNothing);
      await _pump(tester, _Api(canManage: false));
      expect(_startButton, findsNothing);
      await _pump(tester, _Api(status: 'archived'));
      expect(_startButton, findsNothing);
      await _pump(tester, _Api());
      expect(_startButton, findsOneWidget);
      expect(find.text('Dạy ngay'), findsOneWidget);
    });

    testWidgets('defaults to 60 minutes and shows VN time window', (
      tester,
    ) async {
      final api = _Api()..startReplies.add(_ok());
      await _pump(tester, api);
      await _openSheet(tester);
      expect(
        find.text(
          'Từ 19:42 đến 20:42 hôm nay. Học viên nhận thông báo phòng đã mở.',
        ),
        findsOneWidget,
      );
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.posts.first.path, _startPath);
      expect(api.posts.first.data, {'duration_minutes': 60});
    });

    testWidgets('sends chosen duration and trimmed topic', (tester) async {
      final api = _Api()..startReplies.add(_ok());
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(find.byKey(const Key('teacher_start_now_duration_90')));
      await tester.pump();
      expect(find.textContaining('đến 21:12'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('teacher_start_now_topic')),
        '  Ôn tập hàm  ',
      );
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.posts.first.data, {
        'duration_minutes': 90,
        'topic': 'Ôn tập hàm',
      });
    });

    testWidgets('double tap sends a single request', (tester) async {
      final api = _Api()
        ..startReplies.add(_ok())
        ..gate = Completer<void>();
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pump();
      await tester.tap(_submit, warnIfMissed: false);
      await tester.pump();
      expect(api.startCalls, 1);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      api.gate!.complete();
      await tester.pumpAndSettle();
      expect(api.startCalls, 1);
    });

    testWidgets('success joins the live room with livestream_id', (
      tester,
    ) async {
      final api = _Api()..startReplies.add(_ok());
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.joins, ['/livestream/live-1/join']);
    });

    testWidgets('already_running also joins the running room', (tester) async {
      final api = _Api()..startReplies.add(_ok(already: true));
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.startCalls, 1);
      expect(api.joins, ['/livestream/live-1/join']);
    });

    testWidgets('class overlap shows the server message inside the sheet', (
      tester,
    ) async {
      const message =
          'Lớp đã có buổi học lúc 20:00–21:30 nên chưa mở được buổi dạy ngay '
          'từ 19:42 đến 20:42. Hãy chọn thời lượng ngắn hơn.';
      final api = _Api()
        ..startReplies.add(
          _http(409, {
            'code': 'ERR_START_NOW_CLASS_OVERLAP',
            'message': message,
          }),
        );
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('teacher_start_now_error')), findsOneWidget);
      expect(find.text('Trùng lịch'), findsOneWidget);
      expect(find.text(message), findsOneWidget);
      expect(api.joins, isEmpty);
      // Còn trùng thì chưa bấm lại được; đổi thời lượng thì gỡ chặn
      expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
      await tester.tap(find.byKey(const Key('teacher_start_now_duration_30')));
      await tester.pump();
      expect(tester.widget<FilledButton>(_submit).onPressed, isNotNull);
    });

    testWidgets('teacher overlap shows the server message too', (tester) async {
      const message =
          'Giảng viên của lớp đang có buổi dạy một lớp khác lúc 19:00–20:00 '
          'nên chưa mở được buổi dạy ngay từ 19:42 đến 20:42.';
      final api = _Api()
        ..startReplies.add(
          _http(409, {
            'code': 'ERR_START_NOW_TEACHER_OVERLAP',
            'message': message,
          }),
        );
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
    });

    testWidgets('503 room not open offers retry that calls start-now again', (
      tester,
    ) async {
      final api = _Api()
        ..startReplies.addAll([
          _http(503, {
            'code': 'ERR_ROOM_NOT_OPEN',
            'session_id': 'sess-1',
            'message': 'Chưa mở được phòng học. Hãy thử lại sau ít giây.',
          }),
          _ok(already: true),
        ]);
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(find.text('Chưa mở được phòng'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.startCalls, 2);
      expect(api.posts[1].data, {
        'duration_minutes': 60,
        'session_id': 'sess-1',
      });
      expect(api.joins, ['/livestream/live-1/join']);
    });

    testWidgets('expired retry cannot create a new session', (tester) async {
      final api = _Api()
        ..startReplies.addAll([
          _http(503, {'code': 'ERR_ROOM_NOT_OPEN', 'session_id': 'original'}),
          _http(409, {'code': 'ERR_START_NOW_SESSION_GONE'}),
        ]);
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(api.posts[1].data['session_id'], 'original');
      expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
      expect(api.startCalls, 2);
    });

    testWidgets('room failure without session ID cannot retry as new', (
      tester,
    ) async {
      final api = _Api()
        ..startReplies.add(_http(503, {'code': 'ERR_ROOM_NOT_OPEN'}));
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(_submit).onPressed, isNull);
      expect(api.startCalls, 1);
    });

    testWidgets('too late maps to localized text', (tester) async {
      final api = _Api()
        ..startReplies.add(
          _http(400, {'code': 'ERR_START_NOW_TOO_LATE', 'message': 'x'}),
        );
      await _pump(tester, api);
      await _openSheet(tester);
      await tester.tap(_submit);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Sát nửa đêm nên không mở được buổi học ngay. '
          'Hãy xếp lịch cho ngày mai.',
        ),
        findsOneWidget,
      );
    });
  });
}
