import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/video/video_upload_cubit.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart';

class _Uploads extends Mock implements TeacherVideoUploadRepository {}

const _boom = ServerFailure(statusCode: 500);
final _file = File('lesson.mp4');

/// Lần gọi upload đang chạy: test điều khiển tiến độ và kết quả.
class _Call {
  late CancelToken token;
  String? resumeId;
  late void Function(Map<String, dynamic>)? onSession;
  late void Function(double)? onProgress;
  final done = Completer<ApiResult<Map<String, dynamic>?>>();
}

void main() {
  late _Uploads uploads;
  late List<_Call> calls;

  setUpAll(() {
    registerFallbackValue(CancelToken());
    registerFallbackValue(_file);
  });
  setUp(() {
    uploads = _Uploads();
    calls = [];
    when(
      () => uploads.upload(
        file: any(named: 'file'),
        fileName: any(named: 'fileName'),
        resourceId: any(named: 'resourceId'),
        resumeId: any(named: 'resumeId'),
        cancelToken: any(named: 'cancelToken'),
        onSession: any(named: 'onSession'),
        onProgress: any(named: 'onProgress'),
      ),
    ).thenAnswer((i) {
      final call = _Call()
        ..token = i.namedArguments[#cancelToken] as CancelToken
        ..resumeId = i.namedArguments[#resumeId] as String?
        ..onSession =
            i.namedArguments[#onSession] as void Function(Map<String, dynamic>)?
        ..onProgress = i.namedArguments[#onProgress] as void Function(double)?;
      calls.add(call);
      return call.done.future;
    });
  });

  Future<void> start(VideoUploadCubit c) =>
      c.upload(file: _file, fileName: 'lesson.mp4', resourceId: 'course');

  test(
    'reports session, progress and result; blocks a second upload',
    () async {
      final c = VideoUploadCubit(uploads: uploads);
      final running = start(c);
      expect(c.state.busy, isTrue);
      await start(c);
      expect(calls, hasLength(1));
      calls.single.onSession!({'id': 'u1'});
      calls.single.onProgress!(0.5);
      expect(c.state.session, {'id': 'u1'});
      expect(c.state.progress, 0.5);
      calls.single.done.complete(
        const Result.success({'status': 'processing'}),
      );
      await running;
      expect(c.state.busy, isFalse);
      expect(c.state.result, {'status': 'processing'});
      await c.close();
    },
  );

  test('pause cancels the in-flight request token', () async {
    final c = VideoUploadCubit(uploads: uploads);
    final running = start(c);
    c.pause();
    expect(calls.single.token.isCancelled, isTrue);
    // Repository trả success(null) khi bị huỷ: không phải lỗi
    calls.single.done.complete(const Result.success(null));
    await running;
    expect(c.state.busy, isFalse);
    expect(c.state.failure, isNull);
    expect(c.state.result, isNull);
    await c.close();
  });

  test('resume uses the session id after pause, or a picked one', () async {
    final c = VideoUploadCubit(uploads: uploads);
    final first = start(c);
    calls.single.onSession!({'id': 'u1'});
    c.pause();
    calls.single.done.complete(const Result.success(null));
    await first;
    final second = start(c);
    expect(calls.last.resumeId, 'u1');
    calls.last.done.complete(const Result.success(null));
    await second;
    c
      ..reset()
      ..selectIncomplete({'upload_id': 'u9', 'status': 'uploading'});
    expect(c.state.resumeId, 'u9');
    final third = start(c);
    expect(calls.last.resumeId, 'u9');
    calls.last.done.complete(const Result.success(null));
    await third;
    await c.close();
  });

  test('a failure mid-upload keeps the session for retry', () async {
    final c = VideoUploadCubit(uploads: uploads);
    final running = start(c);
    calls.single.onSession!({'id': 'u1'});
    calls.single.onProgress!(0.4);
    calls.single.done.complete(const Result.failure(_boom));
    await running;
    expect(c.state.failure, _boom);
    expect(c.state.busy, isFalse);
    expect(c.state.effectiveResumeId, 'u1');
    expect(c.state.progress, 0.4);
    await c.close();
  });

  test('closing while uploading cancels and emits nothing after', () async {
    final c = VideoUploadCubit(uploads: uploads);
    final running = start(c);
    await c.close();
    expect(calls.single.token.isCancelled, isTrue);
    // Callback và kết quả về muộn không ném "emit after close"
    calls.single.onProgress!(0.9);
    calls.single.done.complete(const Result.success({'status': 'ready'}));
    await running;
  });

  test('abort deletes the session and clears state', () async {
    when(
      () => uploads.abort('u1'),
    ).thenAnswer((_) async => const Result.success(null));
    final c = VideoUploadCubit(uploads: uploads);
    final running = start(c);
    calls.single.onSession!({'id': 'u1'});
    // Đang tải: abort chỉ tạm dừng
    expect(await c.abort(), isNull);
    expect(calls.single.token.isCancelled, isTrue);
    verifyNever(() => uploads.abort(any()));
    calls.single.done.complete(const Result.success(null));
    await running;
    expect(await c.abort(), isNull);
    verify(() => uploads.abort('u1')).called(1);
    expect(c.state.session, isNull);
    expect(c.state.progress, 0);
    await c.close();
  });

  test('checkStatus merges status; reprocess marks processing', () async {
    when(
      () => uploads.status('v1'),
    ).thenAnswer((_) async => const Result.success({'status': 'failed'}));
    when(
      () => uploads.reprocess('v1'),
    ).thenAnswer((_) async => const Result.success(null));
    final c = VideoUploadCubit(uploads: uploads)
      ..selectIncomplete({'id': 'v1', 'status': 'processing'});
    expect(await c.checkStatus(), isNull);
    expect(c.state.result!['status'], 'failed');
    expect(await c.reprocess(), isNull);
    expect(c.state.result!['status'], 'processing');
    await c.close();
  });
}
