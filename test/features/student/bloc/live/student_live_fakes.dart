import 'dart:async';

import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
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
}

class FakeStudentLiveConnector implements StudentLiveConnector {
  final controller = StreamController<StudentLiveRoomSnapshot>.broadcast();
  Exception? connectError;
  String? url;
  String? token;
  int connectCalls = 0;
  int disconnectCalls = 0;
  bool disposed = false;

  @override
  Stream<StudentLiveRoomSnapshot> get snapshots => controller.stream;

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
  }
}
