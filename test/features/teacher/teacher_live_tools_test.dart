import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_tools.dart';
import 'package:study/widgets/whiteboard/whiteboard_painter.dart';

class _BoardApi extends TeacherApi {
  _BoardApi() : super(dio: Dio());
  final posts = <String, dynamic>{};

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => {
    'data': {
      'elements': [
        {'id': 'r', 'type': 'rectangle', 'width': 100, 'height': 50},
        {'id': 'img', 'type': 'image'},
      ],
      'files': {
        'file1': {
          'id': 'file1',
          'mimeType': 'image/png',
          'created': 1700000000000,
          'dataURL': 'https://cdn.example.test/diagram.png?signature=example',
        },
      },
      'app_state': {'futureSetting': 'preserve'},
      'version': 2,
    },
  };

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts[path] = data;
    return {'message': 'ok'};
  }
}

List<int> _bytes(Object value) => utf8.encode(jsonEncode(value));

void main() {
  group('liveDataKind', () {
    test('should classify chat topics and whiteboard updates', () {
      expect(
        liveDataKind('lk-chat-message', _bytes({'id': 'x'})),
        TeacherLiveDataKind.chat,
      );
      expect(
        liveDataKind('whiteboard', _bytes({'type': 'chat_message'})),
        TeacherLiveDataKind.chat,
      );
      expect(
        liveDataKind('whiteboard', _bytes({'type': 'whiteboard_event'})),
        TeacherLiveDataKind.whiteboard,
      );
    });

    test('should ignore cursor, unknown topics and malformed data', () {
      expect(liveDataKind('whiteboard', _bytes({'type': 'cursor'})), isNull);
      expect(liveDataKind('collaboration', _bytes({'type': 'x'})), isNull);
      expect(liveDataKind('whiteboard', utf8.encode('{oops')), isNull);
    });
  });

  group('TeacherLiveWhiteboard', () {
    testWidgets('should paint snapshot with shared painter and save stroke '
        'as web-compatible event with version', (tester) async {
      final api = _BoardApi();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: Scaffold(
            body: TeacherLiveWhiteboard(
              api: api,
              sessionId: 's1',
              revision: 0,
              canManage: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final paint = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is WhiteboardPainter,
        ),
      );
      // Ảnh thiếu fileId/kích thước không vẽ được nhưng phải giữ nguyên khi lưu
      expect((paint.painter! as WhiteboardPainter).elements, hasLength(1));

      final board = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is WhiteboardPainter,
      );
      final center = tester.getCenter(board);
      await tester.dragFrom(center, const Offset(40, 20));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu bảng'));
      await tester.pumpAndSettle();
      final event = api.posts['/whiteboard/s1/event'] as Map;
      expect(event['type'], 'whiteboard_event');
      expect(event['action'], 'update');
      final payload = jsonDecode(event['payload'] as String) as Map;
      expect(payload['version'], 3);
      expect(payload['elements'], hasLength(3));
      final snapshot = api.posts['/whiteboard/s1/snapshot'] as Map;
      expect(snapshot['files'], {
        'file1': {
          'id': 'file1',
          'mimeType': 'image/png',
          'created': 1700000000000,
          'dataURL': 'https://cdn.example.test/diagram.png?signature=example',
        },
      });
      expect(payload['files'], snapshot['files']);
      expect(snapshot['app_state'], {'futureSetting': 'preserve'});
      expect((snapshot['elements'] as List)[1], {'id': 'img', 'type': 'image'});
    });
  });
}
