import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:livekit_client/livekit_client.dart' as lk;
import 'package:study/l10n/app_localizations.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/core/realtime/realtime_event.dart';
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

Future<void> _pump(
  WidgetTester tester,
  TeacherApi api, {
  Map<String, dynamic> joinData = const {'role': 'teacher'},
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: TeacherLiveRoomScreen(
        api: api,
        sessionId: 'live',
        joinData: joinData,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _sessionId = '11111111-1111-4111-8111-111111111111';
const _otherId = '22222222-2222-4222-8222-222222222222';

class _Realtime implements RealtimeClient {
  final controller = StreamController<RealtimeEvent>.broadcast(sync: true);
  @override
  Stream<RealtimeEvent> on(String type) =>
      controller.stream.where((e) => e.type == type);
  @override
  void connect() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DelayedRoom with lk.EventsEmittable<lk.RoomEvent> implements lk.Room {
  final gate = Completer<void>();
  final started = Completer<void>();
  int disconnectCalls = 0, disposeCalls = 0;
  bool transportConnected = false;

  @override
  lk.LocalParticipant? get localParticipant => null;
  @override
  UnmodifiableMapView<String, lk.RemoteParticipant> get remoteParticipants =>
      UnmodifiableMapView(const <String, lk.RemoteParticipant>{});
  @override
  lk.ConnectionState get connectionState => transportConnected
      ? lk.ConnectionState.connected
      : lk.ConnectionState.disconnected;
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<void> connect(
    String url,
    String token, {
    lk.ConnectOptions? connectOptions,
    lk.RoomOptions? roomOptions,
    lk.FastConnectOptions? fastConnectOptions,
  }) async {
    started.complete();
    await gate.future;
    // Model SDK native setup completing after an earlier disconnect.
    transportConnected = true;
  }

  @override
  Future<void> disconnect() async {
    disconnectCalls++;
    transportConnected = false;
  }

  @override
  Future<bool> dispose() async {
    disposeCalls++;
    await events.dispose();
    return true;
  }
}

class _EndApi extends _RoomApi {
  final endReply = Completer<dynamic>();
  @override
  Future<dynamic> post(String path, {dynamic data}) {
    if (path.endsWith('/end')) {
      posts.add(path);
      return endReply.future;
    }
    return super.post(path, data: data);
  }
}

Future<({dynamic state, NavigatorState navigator, List<bool?> results})>
_openRoom(
  WidgetTester tester,
  _EndApi api, {
  RealtimeClient? realtime,
  lk.Room Function()? roomFactory,
}) async {
  final key = GlobalKey<NavigatorState>();
  final results = <bool?>[];
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: key,
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: const Scaffold(body: Text('Home')),
    ),
  );
  key.currentState!
      .push<bool>(
        MaterialPageRoute(
          builder: (_) => TeacherLiveRoomScreen(
            api: api,
            sessionId: _sessionId,
            realtime: realtime,
            roomFactory: roomFactory,
            joinData: const {'role': 'teacher'},
          ),
        ),
      )
      .then(results.add);
  await tester.pumpAndSettle();
  return (
    state: tester.state(find.byType(TeacherLiveRoomScreen)),
    navigator: key.currentState!,
    results: results,
  );
}

void _ended(dynamic state, {String id = _sessionId, String? sender}) {
  state.handleLiveData(
    'session_ended',
    utf8.encode(jsonEncode({'type': 'session_ended', 'session_id': id})),
    sender,
  );
}

Future<void> _confirmEnd(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('teacher_live_end')));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Kết thúc'));
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  for (final terminal in [true, false]) {
    testWidgets(
      'late connect is cleaned after ${terminal ? "remote end" : "route disposal"}',
      (tester) async {
        final room = _DelayedRoom();
        final opened = await _openRoom(
          tester,
          _EndApi(),
          roomFactory: () => room,
        );
        final connecting = opened.state.connect() as Future<void>;
        await tester.pump();
        expect(opened.state.room, same(room));
        expect(room.started.isCompleted, isTrue);
        if (terminal) {
          _ended(opened.state);
        } else {
          opened.navigator.pop();
        }
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsOneWidget);
        expect(room.disconnectCalls, 1);
        expect(room.disposeCalls, 0);
        room.gate.complete();
        await connecting;
        await tester.pumpAndSettle();
        expect(room.transportConnected, isFalse);
        expect(room.disconnectCalls, 2);
        expect(room.disposeCalls, 1);
      },
    );
  }

  testWidgets(
    'remote end accepts only matching server packets and exits once',
    (tester) async {
      final api = _EndApi();
      final opened = await _openRoom(tester, api);
      _ended(opened.state, id: _otherId);
      _ended(opened.state, sender: 'participant');
      opened.state.handleLiveData('session_ended', [255], null);
      await tester.pumpAndSettle();
      expect(find.byType(TeacherLiveRoomScreen), findsOneWidget);
      _ended(opened.state);
      _ended(opened.state);
      await tester.pumpAndSettle();
      expect(opened.results, [true]);
      expect(api.posts.where((p) => p.endsWith('/leave')).length, 1);
    },
  );

  testWidgets(
    'authenticated socket ends only matching room and cancels listener',
    (tester) async {
      final realtime = _Realtime();
      addTearDown(realtime.controller.close);
      final opened = await _openRoom(tester, _EndApi(), realtime: realtime);
      realtime.controller.add(
        const RealtimeEvent('live_session_ended', {'session_id': _otherId}),
      );
      await tester.pumpAndSettle();
      expect(opened.results, isEmpty);
      realtime.controller.add(
        const RealtimeEvent('live_session_ended', {'session_id': _sessionId}),
      );
      await tester.pumpAndSettle();
      expect(opened.results, [true]);
      expect(realtime.controller.hasListener, isFalse);
    },
  );

  testWidgets('room deletion closes tools and returns result from room route', (
    tester,
  ) async {
    final opened = await _openRoom(tester, _EndApi());
    opened.navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Tools')),
      ),
    );
    await tester.pumpAndSettle();
    opened.state.handleRoomDisconnected(lk.DisconnectReason.roomDeleted);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tools'), findsNothing);
    expect(opened.results, [true]);
  });

  testWidgets('own End waits for HTTP warning despite racing ended event', (
    tester,
  ) async {
    final api = _EndApi();
    final opened = await _openRoom(tester, api);
    await _confirmEnd(tester);
    _ended(opened.state);
    _ended(opened.state);
    await tester.pump();
    expect(opened.results, isEmpty);
    api.endReply.complete({
      'warning': 'LIVEKIT_ROOM_NOT_CLOSED',
      'data': {'room_close_failed': true},
    });
    await tester.pumpAndSettle();
    final t = AppLocalizations.of(tester.element(find.byType(AlertDialog)))!;
    expect(find.text(t.teacherLiveRoomCloseWarning), findsOneWidget);
    expect(opened.results, isEmpty);
    await tester.tap(find.widgetWithText(TextButton, t.close));
    await tester.pumpAndSettle();
    expect(opened.results, [true]);
  });

  for (final code in ['ERR_LIVE_ALREADY_ENDED', 'ERR_LIVE_NOT_STARTED']) {
    testWidgets('End handles $code distinctly', (tester) async {
      final api = _EndApi();
      final opened = await _openRoom(tester, api);
      await _confirmEnd(tester);
      final request = RequestOptions(path: '/end');
      api.endReply.completeError(
        DioException(
          requestOptions: request,
          response: Response(
            requestOptions: request,
            statusCode: 409,
            data: {'code': code},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        opened.results,
        code == 'ERR_LIVE_ALREADY_ENDED' ? [true] : isEmpty,
      );
      expect(
        find.byType(TeacherLiveRoomScreen),
        code == 'ERR_LIVE_ALREADY_ENDED' ? findsNothing : findsOneWidget,
      );
    });
  }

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

  group('can_manage', () {
    testWidgets('should show manager tools for a co-teacher with can_manage', (
      tester,
    ) async {
      await _pump(
        tester,
        _RoomApi(),
        joinData: const {'role': 'assistant', 'can_manage': true},
      );
      expect(find.byKey(const Key('teacher_live_record')), findsOneWidget);
    });

    testWidgets('should hide manager tools when can_manage is false', (
      tester,
    ) async {
      await _pump(
        tester,
        _RoomApi(),
        joinData: const {'role': 'teacher', 'can_manage': false},
      );
      expect(find.byKey(const Key('teacher_live_record')), findsNothing);
    });

    testWidgets('should fall back to role when can_manage is missing', (
      tester,
    ) async {
      await _pump(tester, _RoomApi());
      expect(find.byKey(const Key('teacher_live_record')), findsOneWidget);
    });
  });
}
