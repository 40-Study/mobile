import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/lesson_attachments_cubit.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';

/// Lượt upload giả: test tự đẩy tiến độ / kết thúc; huỷ token thì request
/// kết thúc ngay bằng lỗi huỷ (như Dio).
class _Upload {
  _Upload(this.onProgress, this.token) {
    token?.whenCancel.then((_) {
      cancelled = true;
      if (!done.isCompleted) {
        done.complete(const Result.failure(ServerFailure(code: 'CANCELLED')));
      }
    });
  }
  final ProgressCallback? onProgress;
  final CancelToken? token;
  final done = Completer<ApiResult<TeacherLessonAttachment>>();
  bool cancelled = false;
}

class _Repo extends Mock implements TeacherCourseContentRepository {
  final uploads = <_Upload>[];

  @override
  Future<ApiResult<TeacherLessonAttachment>> uploadAttachment(
    String lessonId, {
    required String path,
    required String fileName,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) {
    final upload = _Upload(onProgress, cancelToken);
    uploads.add(upload);
    return upload.done.future;
  }
}

TeacherLessonAttachment _file(String id, String name) =>
    TeacherLessonAttachment({'id': id, 'file_name': name, 'file_size': 10});

void main() {
  late _Repo repo;
  late LessonAttachmentsCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = LessonAttachmentsCubit(content: repo, lessonId: 'l1');
  });

  tearDown(() => cubit.close());

  test('upload reports progress then moves the file into items', () async {
    final pending = cubit.upload(
      path: '/x/a.pdf',
      fileName: 'a.pdf',
      size: 100,
    );
    expect(cubit.state.uploads.single.progress, isNull);
    repo.uploads.single.onProgress!(25, 100);
    expect(cubit.state.uploads.single.progress, 0.25);
    expect(cubit.state.uploads.single.sent, 25);
    repo.uploads.single.done.complete(Result.success(_file('a1', 'a.pdf')));
    await pending;
    expect(cubit.state.uploads, isEmpty);
    expect(cubit.state.items.single.id, 'a1');
  });

  test(
    'dismiss cancels the running request and late events are ignored',
    () async {
      final pending = cubit.upload(
        path: '/x/a.pdf',
        fileName: 'a.pdf',
        size: 100,
      );
      final upload = repo.uploads.single;
      upload.onProgress!(10, 100);
      cubit.dismiss(cubit.state.uploads.single);
      expect(upload.token!.isCancelled, isTrue);
      expect(cubit.state.uploads, isEmpty);
      // Tiến độ về muộn sau khi huỷ không dựng lại dòng
      upload.onProgress!(90, 100);
      await pending;
      // Request thật sự kết thúc (Dio huỷ) và cubit không ghi lỗi huỷ vào state
      expect(upload.cancelled, isTrue);
      expect(cubit.state.uploads, isEmpty);
      expect(cubit.state.items, isEmpty);
    },
  );

  test(
    'failure mid-upload keeps the row with its failure; dismiss removes it',
    () async {
      final pending = cubit.upload(
        path: '/x/a.pdf',
        fileName: 'a.pdf',
        size: 100,
      );
      final upload = repo.uploads.single;
      upload.onProgress!(50, 100);
      upload.done.complete(const Result.failure(NetworkFailure()));
      await pending;
      final row = cubit.state.uploads.single;
      expect(row.failed, isTrue);
      expect(row.failure, const NetworkFailure());
      expect(row.progress, 0.5);
      // Dòng lỗi: bỏ dòng, không huỷ gì thêm
      cubit.dismiss(row);
      expect(cubit.state.uploads, isEmpty);
      expect(upload.token!.isCancelled, isFalse);
    },
  );

  test('two uploads with the same file name are tracked separately', () async {
    final a = cubit.upload(path: '/x/a.pdf', fileName: 'a.pdf', size: 100);
    final b = cubit.upload(path: '/y/a.pdf', fileName: 'a.pdf', size: 100);
    cubit.dismiss(cubit.state.uploads.first);
    expect(repo.uploads[0].token!.isCancelled, isTrue);
    expect(repo.uploads[1].token!.isCancelled, isFalse);
    repo.uploads[1].done.complete(Result.success(_file('a2', 'a.pdf')));
    await Future.wait([a, b]);
    expect(cubit.state.items.single.id, 'a2');
    expect(cubit.state.uploads, isEmpty);
  });

  test(
    'closing the cubit while uploading cancels every running request',
    () async {
      final a = cubit.upload(path: '/x/a.pdf', fileName: 'a.pdf', size: 100);
      final b = cubit.upload(path: '/x/b.pdf', fileName: 'b.pdf', size: 100);
      await cubit.close();
      expect(repo.uploads.every((u) => u.token!.isCancelled), isTrue);
      // Không emit sau khi đóng (sẽ ném StateError nếu có)
      await Future.wait([a, b]);
    },
  );

  test('load drops a stale response', () async {
    final first = Completer<ApiResult<List<TeacherLessonAttachment>>>();
    final second = Completer<ApiResult<List<TeacherLessonAttachment>>>();
    var calls = 0;
    when(
      () => repo.attachments('l1'),
    ).thenAnswer((_) => calls++ == 0 ? first.future : second.future);
    final a = cubit.load();
    final b = cubit.load();
    second.complete(Result.success([_file('new', 'new.pdf')]));
    await b;
    first.complete(Result.success([_file('old', 'old.pdf')]));
    await a;
    expect(cubit.state.items.single.id, 'new');
    expect(cubit.state.loading, isFalse);
  });

  test(
    'delete removes only after success and blocks a duplicate tap',
    () async {
      when(() => repo.attachments('l1')).thenAnswer(
        (_) async =>
            Result.success([_file('a1', 'A.pdf'), _file('a2', 'B.pdf')]),
      );
      final gate = Completer<ApiResult<void>>();
      when(
        () => repo.deleteAttachment('l1', 'a2'),
      ).thenAnswer((_) => gate.future);
      when(() => repo.deleteAttachment('l1', 'a1')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      );
      await cubit.load();
      final pending = cubit.delete(cubit.state.items[1]);
      expect(cubit.state.deleting, {'a2'});
      expect(await cubit.delete(cubit.state.items[1]), isNull);
      gate.complete(const Result.success(null));
      expect(await pending, isNull);
      expect(cubit.state.items.map((a) => a.id), ['a1']);
      expect(await cubit.delete(cubit.state.items[0]), isA<ServerFailure>());
      expect(cubit.state.items.map((a) => a.id), ['a1']);
      expect(cubit.state.deleting, isEmpty);
      verify(() => repo.deleteAttachment('l1', 'a2')).called(1);
    },
  );
}
