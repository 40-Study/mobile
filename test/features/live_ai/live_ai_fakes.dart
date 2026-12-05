import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

/// Repository giả: trả trạng thái cố định, luồng hỏi điều khiển bằng tay.
class FakeLiveAiRepository implements LiveAiRepository {
  FakeLiveAiRepository({
    this.statusResult = const Result.success(LiveAiStatus()),
  });

  ApiResult<LiveAiStatus> statusResult;
  int statusCalls = 0;

  final asks = <Map<String, String?>>[];
  StreamController<AiStreamEvent>? askController;
  Failure? askFailure;

  ApiResult<LiveAiDocument> documentResult = const Result.success(
    LiveAiDocument(name: 'doc.pdf', text: 'Nội dung'),
  );
  final documents = <String>[];

  ApiResult<LiveAiContextInfo>? saveResult;
  final saved = <String>[];

  @override
  Future<ApiResult<LiveAiStatus>> status(String sessionId) async {
    statusCalls++;
    return statusResult;
  }

  @override
  Future<ApiResult<AiChatStream>> openAskStream({
    required String sessionId,
    required String question,
    String? chatSessionId,
    CancelToken? cancelToken,
  }) async {
    asks.add({
      'session_id': sessionId,
      'question': question,
      'chat_session_id': chatSessionId,
    });
    final failure = askFailure;
    if (failure != null) return Result.failure(failure);
    // Test tự đóng qua askController
    // ignore: close_sinks
    final controller = StreamController<AiStreamEvent>();
    askController = controller;
    return Result.success(
      AiChatStream(sessionId: chatSessionId, events: controller.stream),
    );
  }

  @override
  Future<ApiResult<LiveAiDocument>> extractDocument({
    required String sessionId,
    required String fileName,
    required List<int> bytes,
  }) async {
    documents.add(fileName);
    return documentResult;
  }

  @override
  Future<ApiResult<LiveAiContextInfo>> saveMaterials({
    required String sessionId,
    required String materials,
  }) async {
    saved.add(materials);
    return saveResult ??
        const Result.success(LiveAiContextInfo(hasMaterials: true));
  }
}
