import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/ai_models.dart';
import 'package:study/features/student/data/ai/ai_sse_parser.dart';

Stream<List<int>> _bytes(List<List<int>> chunks) => Stream.fromIterable(chunks);

List<int> _u(String s) => utf8.encode(s);

void main() {
  group('decodeSse', () {
    test('should join a line split across chunks', () async {
      final events = await decodeSse(
        _bytes([_u('da'), _u('ta: {"chunk":"Xin'), _u(' chào"}\n'), _u('\n')]),
      ).toList();
      expect(events, [const SseMessage(data: '{"chunk":"Xin chào"}')]);
    });

    test('should emit many events from one chunk', () async {
      final events = await decodeSse(
        _bytes([
          _u('data: a\n\ndata: b\r\n\r\n: ping\n\nevent: x\ndata: c\n\n'),
        ]),
      ).toList();
      expect(events, [
        const SseMessage(data: 'a'),
        const SseMessage(data: 'b'),
        const SseMessage(event: 'x', data: 'c'),
      ]);
    });

    test('should keep multi-byte UTF-8 split between chunks', () async {
      final bytes = _u('data: {"chunk":"Tiếng Việt 🎉"}\n\n');
      // Cắt giữa ký tự "ế" (3 byte) và emoji (4 byte)
      final cutA = _u('data: {"chunk":"Ti').length + 1;
      final cutB = bytes.length - 6;
      final events = await decodeSse(
        _bytes([
          bytes.sublist(0, cutA),
          bytes.sublist(cutA, cutB),
          bytes.sublist(cutB),
        ]),
      ).toList();
      expect(events.single.data, '{"chunk":"Tiếng Việt 🎉"}');
    });

    test('should join multiple data lines with newline', () async {
      final events = await decodeSse(
        _bytes([_u('data: a\ndata: b\n\n')]),
      ).toList();
      expect(events.single.data, 'a\nb');
    });

    test(
      'should flush last event when stream ends without blank line',
      () async {
        final events = await decodeSse(_bytes([_u('data: tail')])).toList();
        expect(events, [const SseMessage(data: 'tail')]);
      },
    );
  });

  group('aiStreamEvents', () {
    test('should map chunks then final event with session id', () async {
      final events = await aiStreamEvents(
        _bytes([
          _u('data: {"chunk":"Xin ","is_final":false}\n\n'),
          _u(
            'data: {"chunk":"chào","is_final":false}\n\n'
            'data: {"chunk":"","is_final":true,"session_id":"s1"}\n\n',
          ),
        ]),
      ).toList();
      expect(events, [
        const AiStreamChunk('Xin '),
        const AiStreamChunk('chào'),
        const AiStreamDone('s1'),
      ]);
    });

    test('should stop at [DONE] and ignore later data', () async {
      final events = await aiStreamEvents(
        _bytes([
          _u('data: {"chunk":"a"}\n\ndata: [DONE]\n\ndata: {"chunk":"b"}\n\n'),
        ]),
      ).toList();
      expect(events, [const AiStreamChunk('a'), const AiStreamDone()]);
    });

    test('should map error payload to unavailable failure', () async {
      final events = await aiStreamEvents(
        _bytes([
          _u('data: {"chunk":"a"}\n\ndata: {"error":"ai_unavailable"}\n\n'),
        ]),
      ).toList();
      expect(events, [
        const AiStreamChunk('a'),
        const AiStreamFailed(aiUnavailableFailure),
      ]);
    });

    test('should map `event: error` to failure', () async {
      final events = await aiStreamEvents(
        _bytes([_u('event: error\ndata: oops\n\n')]),
      ).toList();
      expect(events, [const AiStreamFailed(aiUnavailableFailure)]);
    });

    test('should report interrupted when stream closes before final', () async {
      final events = await aiStreamEvents(
        _bytes([_u('data: {"chunk":"a"}\n\n')]),
      ).toList();
      expect(events.last, const AiStreamFailed(aiInterruptedFailure));
    });

    test('should report interrupted when byte stream errors', () async {
      final controller = StreamController<List<int>>();
      final future = aiStreamEvents(controller.stream).toList();
      controller
        ..add(_u('data: {"chunk":"a"}\n\n'))
        ..addError(Exception('socket closed'));
      await controller.close();
      expect(await future, [
        const AiStreamChunk('a'),
        const AiStreamFailed(aiInterruptedFailure),
      ]);
    });
  });
}
