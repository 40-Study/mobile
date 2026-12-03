import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';

/// Một event SSE thô (đã gộp các dòng `data:`).
class SseMessage extends Equatable {
  const SseMessage({required this.data, this.event});

  final String? event;
  final String data;

  @override
  List<Object?> get props => [event, data];
}

/// Gom dòng thành event SSE: dòng trống = kết thúc event, `:` = comment.
class SseLineDecoder extends StreamTransformerBase<String, SseMessage> {
  const SseLineDecoder();

  @override
  Stream<SseMessage> bind(Stream<String> lines) async* {
    String? event;
    final data = <String>[];
    SseMessage? flush() {
      final msg = data.isEmpty
          ? null
          : SseMessage(event: event, data: data.join('\n'));
      event = null;
      data.clear();
      return msg;
    }

    await for (final line in lines) {
      if (line.isEmpty) {
        final msg = flush();
        if (msg != null) yield msg;
        continue;
      }
      if (line.startsWith(':')) continue;
      final colon = line.indexOf(':');
      final field = colon < 0 ? line : line.substring(0, colon);
      var value = colon < 0 ? '' : line.substring(colon + 1);
      if (value.startsWith(' ')) value = value.substring(1);
      switch (field) {
        case 'data':
          data.add(value);
        case 'event':
          event = value;
      }
    }
    // Server đóng luồng thiếu dòng trống cuối → vẫn phát event còn dở
    final last = flush();
    if (last != null) yield last;
  }
}

/// Bytes → event SSE. utf8 decoder giữ byte dở giữa các chunk; LineSplitter
/// giữ dòng bị cắt giữa chừng.
Stream<SseMessage> decodeSse(Stream<List<int>> bytes) =>
    // bind: Stream<Uint8List>.transform lỗi kiểu lúc runtime
    const Utf8Decoder(allowMalformed: true)
        .bind(bytes)
        .transform(const LineSplitter())
        .transform(const SseLineDecoder());

/// Map một event SSE của backend (`{"chunk","is_final","session_id",
/// "actions"}` hoặc `{"error"}`) sang [AiStreamEvent].
List<AiStreamEvent> mapAiSseMessage(SseMessage msg) {
  final data = msg.data.trim();
  if (data == '[DONE]') return const [AiStreamDone()];
  final event = msg.event?.trim();
  if (event == 'error') return [AiStreamFailed(_errorFailure(data))];
  Object? json;
  try {
    json = jsonDecode(data);
  } on FormatException {
    json = null;
  }
  if (json is! Map) {
    // SSE thường (không JSON) → coi data là chữ
    if (event == 'done' || event == 'end') return const [AiStreamDone()];
    return msg.data.isEmpty ? const [] : [AiStreamChunk(msg.data)];
  }
  final error = json['error'];
  if (error is String && error.isNotEmpty) {
    return [AiStreamFailed(_codeFailure(error))];
  }
  final out = <AiStreamEvent>[];
  final chunk = json['chunk'];
  if (chunk is String && chunk.isNotEmpty) out.add(AiStreamChunk(chunk));
  if (json['is_final'] == true || event == 'done' || event == 'end') {
    final session = json['session_id'];
    out.add(
      AiStreamDone(
        session is String && session.isNotEmpty ? session : null,
        AiChatAction.parseList(json['actions']),
      ),
    );
  }
  return out;
}

Failure _codeFailure(String code) => code == AiErrorCodes.unavailable
    ? aiUnavailableFailure
    : ServerFailure(code: code);

Failure _errorFailure(String data) {
  try {
    final json = jsonDecode(data);
    if (json is Map) {
      for (final key in const ['error', 'code']) {
        final v = json[key];
        if (v is String && v.isNotEmpty) return _codeFailure(v);
      }
    }
  } on FormatException {
    // data không phải JSON → lỗi chung
  }
  return aiUnavailableFailure;
}

/// Bytes SSE → event; dừng sau event kết thúc/lỗi, luồng đóng sớm = gián đoạn.
Stream<AiStreamEvent> aiStreamEvents(Stream<List<int>> bytes) async* {
  try {
    await for (final msg in decodeSse(bytes)) {
      for (final ev in mapAiSseMessage(msg)) {
        yield ev;
        if (ev is AiStreamDone || ev is AiStreamFailed) return;
      }
    }
    yield const AiStreamFailed(aiInterruptedFailure);
  } on DioException catch (e) {
    yield AiStreamFailed(
      e.type == DioExceptionType.cancel
          ? aiCancelledFailure
          : DioErrorMapper.map(e),
    );
  } catch (_) {
    yield const AiStreamFailed(aiInterruptedFailure);
  }
}
