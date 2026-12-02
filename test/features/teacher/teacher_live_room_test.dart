import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_room_screen.dart';

class _RoomApi extends TeacherApi {
  _RoomApi({this.active = false, this.failStart = false})
    : super(dio: Dio(BaseOptions(baseUrl: 'https://fixture.invalid')));
  final bool active;
  final bool failStart;
  final posts = <String>[];

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    if (path == '/livestream/live') {
      return {
        'data': {'id': 'live', 'title': 'Buổi 13', 'status': 'live'},
      };
    }
    if (path == '/livestream/live/recordings') {
      return {
        'data': [
          if (active)
            {
              'id': 'rec',
              'status': 'active',
              'started_at': DateTime.now().toUtc().toIso8601String(),
            },
        ],
        'can_manage': true,
      };
    }
    return {'data': <dynamic>[]};
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    posts.add(path);
    if (failStart && path.endsWith('/recording/start')) {
      final request = RequestOptions(path: path);
      throw DioException(
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 503,
          data: {'code': 'RECORDING_UNAVAILABLE'},
        ),
      );
    }
    return {
      'data': {'recording_id': 'rec', 'status': 'starting'},
    };
  }
}

Future<void> _pump(WidgetTester tester, TeacherApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherLiveRoomScreen(
        api: api,
        sessionId: 'live',
        joinData: const {'role': 'teacher'},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('TeacherLiveRoomScreen', () {
    testWidgets('should start then stop recording via recording API', (
      tester,
    ) async {
      final api = _RoomApi();
      await _pump(tester, api);
      expect(
        find.byKey(const Key('teacher_live_recording_line')),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('teacher_live_record')));
      await tester.pumpAndSettle();
      expect(api.posts, ['/livestream/live/recording/start']);
      expect(find.text('REC'), findsOneWidget);
      expect(
        find.byKey(const Key('teacher_live_recording_line')),
        findsOneWidget,
      );

      // Chờ snackbar ẩn để không che nút ghi
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('teacher_live_record')));
      await tester.pumpAndSettle();
      expect(api.posts.last, '/livestream/live/recording/stop');
      expect(
        find.byKey(const Key('teacher_live_recording_line')),
        findsNothing,
      );
    });

    testWidgets('should show recording state from an open recording', (
      tester,
    ) async {
      await _pump(tester, _RoomApi(active: true));
      expect(
        find.byKey(const Key('teacher_live_recording_line')),
        findsOneWidget,
      );
      expect(find.text('REC'), findsOneWidget);
    });

    testWidgets('should keep recording off when server has no egress', (
      tester,
    ) async {
      await _pump(tester, _RoomApi(failStart: true));
      await tester.tap(find.byKey(const Key('teacher_live_record')));
      await tester.pumpAndSettle();
      expect(find.text('Máy chủ chưa hỗ trợ ghi hình.'), findsOneWidget);
      expect(
        find.byKey(const Key('teacher_live_recording_line')),
        findsNothing,
      );
    });

    testWidgets('should end the session only after confirming', (tester) async {
      final api = _RoomApi();
      await _pump(tester, api);
      await tester.tap(find.byKey(const Key('teacher_live_end')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quay lại'));
      await tester.pumpAndSettle();
      expect(api.posts, isNot(contains('/livestream/live/end')));

      await tester.tap(find.byKey(const Key('teacher_live_end')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Kết thúc'));
      await tester.pumpAndSettle();
      expect(api.posts, contains('/livestream/live/end'));
    });
  });
}
