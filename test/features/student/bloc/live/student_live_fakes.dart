import 'dart:async';
import 'dart:convert';

import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/live/student_live_collab_models.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_models.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

const liveSession = StudentLiveSession(
  id: 's1',
  title: 'Toán 10',
  status: 'live',
);
const liveJoin = StudentLiveJoinInfo(
  token: 'jwt',
  serverUrl: 'wss://live.example.test',
);

class FakeStudentLiveRepository implements StudentLiveRepository {
  ApiResult<StudentLiveSession> session = const Result.success(liveSession);
  ApiResult<StudentLiveJoinInfo> joinResult = const Result.success(liveJoin);
  final pages = <int, ApiResult<StudentLiveSessionPage>>{};
  Completer<void>? joinGate;
  int joinCalls = 0;
  int leaveCalls = 0;
  final pageCalls = <int>[];

  @override
  Future<ApiResult<StudentLiveSession>> getSession(String sessionId) async =>
      session;

  @override
  Future<ApiResult<StudentLiveJoinInfo>> join(String sessionId) async {
    joinCalls++;
    await joinGate?.future;
    return joinResult;
  }

  @override
  Future<ApiResult<void>> leave(String sessionId) async {
    leaveCalls++;
    return const Result.success(null);
  }

  @override
  Future<ApiResult<StudentLiveSessionPage>> getLiveSessions({
    int page = 1,
  }) async {
    pageCalls.add(page);
    return pages[page] ?? const Result.failure(ServerFailure(statusCode: 500));
  }

  /// Mỗi lần gọi lấy phần tử kế tiếp; hết thì giữ phần tử cuối
  List<ApiResult<List<StudentLiveRecording>>> recordings = [
    const Result.success([]),
  ];
  int recordingCalls = 0;

  @override
  Future<ApiResult<List<StudentLiveRecording>>> getRecordings(
    String sessionId,
  ) async {
    final i = recordingCalls++;
    return recordings[i < recordings.length ? i : recordings.length - 1];
  }
}

class FakeStudentLiveConnector implements StudentLiveConnector {
  final controller = StreamController<StudentLiveRoomSnapshot>.broadcast();
  final data = StreamController<StudentLiveDataPacket>.broadcast();
  final speakerCalls = <bool>[];
  Exception? connectError;
  String? url;
  String? token;
  int connectCalls = 0;
  int disconnectCalls = 0;
  bool disposed = false;

  @override
  Stream<StudentLiveRoomSnapshot> get snapshots => controller.stream;

  @override
  Stream<StudentLiveDataPacket> get dataPackets => data.stream;

  @override
  Future<void> setSpeakerMuted(bool muted) async => speakerCalls.add(muted);

  final micCalls = <bool>[];
  final cameraCalls = <bool>[];
  int stopTracksCalls = 0;
  StudentLivePublishException? publishError;
  Completer<void>? publishGate;

  @override
  Future<void> setMicrophoneEnabled(bool enabled) async {
    micCalls.add(enabled);
    if (enabled) await publishGate?.future;
    final error = publishError;
    if (enabled && error != null) throw error;
  }

  @override
  Future<void> setCameraEnabled(bool enabled) async {
    cameraCalls.add(enabled);
    final error = publishError;
    if (enabled && error != null) throw error;
  }

  @override
  Future<void> stopLocalTracks() async => stopTracksCalls++;

  void pushData(String? topic, Object payload, {String? sender}) => data.add(
    StudentLiveDataPacket(
      topic: topic,
      payload: payload is String ? payload : jsonEncode(payload),
      senderIdentity: sender,
    ),
  );

  @override
  Future<void> connect({required String url, required String token}) async {
    connectCalls++;
    this.url = url;
    this.token = token;
    final error = connectError;
    if (error != null) throw error;
  }

  void push(StudentLiveRoomSnapshot snapshot) => controller.add(snapshot);

  @override
  Future<void> disconnect() async => disconnectCalls++;

  @override
  Future<void> dispose() async {
    disposed = true;
    await controller.close();
    await data.close();
  }
}

class FakeStudentLiveCollabRepository implements StudentLiveCollabRepository {
  final chatPages = <int, ApiResult<StudentLiveChatPage>>{};
  ApiResult<StudentLiveChatMessage>? sendResult;
  Completer<void>? sendGate;
  ApiResult<StudentLiveWhiteboardSnapshot> snapshot = const Result.success(
    StudentLiveWhiteboardSnapshot(elements: [], version: 0),
  );
  ApiResult<List<StudentLiveRosterEntry>> roster = const Result.success([]);
  final chatCalls = <int>[];
  final sent = <String>[];
  int snapshotCalls = 0;
  int rosterCalls = 0;

  @override
  Future<ApiResult<StudentLiveChatPage>> getChatMessages(
    String sessionId, {
    int page = 1,
  }) async {
    chatCalls.add(page);
    return chatPages[page] ??
        Result.success(
          StudentLiveChatPage(
            items: const [],
            total: 0,
            page: page,
            pageSize: 50,
          ),
        );
  }

  @override
  Future<ApiResult<StudentLiveChatMessage>> sendChatMessage(
    String sessionId,
    String message,
  ) async {
    sent.add(message);
    await sendGate?.future;
    return sendResult ??
        Result.success(
          StudentLiveChatMessage(
            id: 'srv-${sent.length}',
            message: message,
            userId: 'me',
            createdAt: DateTime(2026, 12, 1, 10, sent.length),
          ),
        );
  }

  @override
  Future<ApiResult<StudentLiveWhiteboardSnapshot>> getWhiteboardSnapshot(
    String sessionId,
  ) async {
    snapshotCalls++;
    return snapshot;
  }

  @override
  Future<ApiResult<List<StudentLiveRosterEntry>>> getRoster(
    String sessionId,
  ) async {
    rosterCalls++;
    return roster;
  }
}
