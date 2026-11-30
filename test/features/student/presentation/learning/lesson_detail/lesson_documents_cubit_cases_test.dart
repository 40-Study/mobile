import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/lesson_attachment.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/bloc/lesson_documents_cubit.dart';

class _Repo extends Mock implements CourseRepository {}

LessonAttachment _file(String url, {Duration ttl = const Duration(hours: 1)}) =>
    LessonAttachment(
      id: 'f1',
      fileName: 'Đề cương.pdf',
      mimeType: 'application/pdf',
      url: url,
      urlExpiresAt: DateTime.now().toUtc().add(ttl),
    );

const _openFailed = ServerFailure(code: 'ATTACHMENT_OPEN_FAILED');

void main() {
  group('LessonDocumentsCubit', () {
    late _Repo repo;
    late List<Uri> opened;

    setUp(() {
      repo = _Repo();
      opened = [];
    });

    LessonDocumentsCubit build({bool launchOk = true}) =>
        LessonDocumentsCubit(
          repo,
          'lesson-1',
          openUrl: (uri) async {
            opened.add(uri);
            return launchOk;
          },
        );

    for (final url in [
      'http://files.test/a.pdf',
      'javascript:alert(1)',
      'ftp://files.test/a.pdf',
      'https:///nohost',
      'https://user:pass@files.test/a.pdf',
      '',
    ]) {
      test('should refuse to open non-https url "$url"', () async {
        when(
          () => repo.getLessonAttachments('lesson-1'),
        ).thenAnswer((_) async => Result.success([_file(url)]));
        final cubit = build();
        await cubit.load();
        await cubit.open('f1');

        expect(opened, isEmpty);
        expect(cubit.state.failure, _openFailed);
        expect(cubit.state.openingId, isNull);
        await cubit.close();
      });
    }

    test('should open a valid https url and clear opening state', () async {
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer(
        (_) async => Result.success([_file('https://files.test/a.pdf?sig=1')]),
      );
      final cubit = build();
      await cubit.load();
      await cubit.open('f1');

      expect(opened.single.toString(), 'https://files.test/a.pdf?sig=1');
      expect(cubit.state.failure, isNull);
      expect(cubit.state.openingId, isNull);
      await cubit.close();
    });

    test('should refetch an expired signed url before opening', () async {
      var calls = 0;
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer((_) async {
        calls++;
        return Result.success([
          calls == 1
              ? _file('https://files.test/old', ttl: const Duration(seconds: -5))
              : _file('https://files.test/new'),
        ]);
      });
      final cubit = build();
      await cubit.load();
      await cubit.open('f1');

      expect(calls, 2);
      expect(opened.single.path, '/new');
      await cubit.close();
    });

    test('should retry once with a fresh url then report failure', () async {
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer(
        (_) async => Result.success([_file('https://files.test/a.pdf')]),
      );
      final cubit = build(launchOk: false);
      await cubit.load();
      await cubit.open('f1');

      expect(opened, hasLength(2));
      verify(() => repo.getLessonAttachments('lesson-1')).called(2);
      expect(cubit.state.failure, _openFailed);
      await cubit.close();
    });

    test('should keep the old list when a reload fails', () async {
      var calls = 0;
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? Result.success([_file('https://files.test/a.pdf')])
            : const Result.failure(ServerFailure(statusCode: 500));
      });
      final cubit = build(launchOk: false);
      await cubit.load();
      await cubit.open('f1');

      expect(cubit.state.status, LessonDocumentsStatus.success);
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.failure, const ServerFailure(statusCode: 500));
      await cubit.close();
    });

    test('should ignore a second open while one is in flight', () async {
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer(
        (_) async => Result.success([_file('https://files.test/a.pdf')]),
      );
      final cubit = build();
      await cubit.load();
      await Future.wait([cubit.open('f1'), cubit.open('f1')]);

      expect(opened, hasLength(1));
      await cubit.close();
    });

    test('should load 1000 attachments', () async {
      when(() => repo.getLessonAttachments('lesson-1')).thenAnswer(
        (_) async => Result.success([
          for (var i = 0; i < 1000; i++)
            LessonAttachment(
              id: 'f$i',
              fileName: 'Tệp $i 📄',
              mimeType: '',
              url: 'https://files.test/$i',
            ),
        ]),
      );
      final cubit = build();
      await cubit.load();

      expect(cubit.state.items, hasLength(1000));
      await cubit.close();
    });

    test('should succeed empty without calling API for empty lesson id', () async {
      final cubit = LessonDocumentsCubit(repo, '');
      await cubit.load();

      expect(cubit.state.status, LessonDocumentsStatus.success);
      expect(cubit.state.items, isEmpty);
      verifyNever(() => repo.getLessonAttachments(any()));
      await cubit.close();
    });

    test('should fail when no repository is registered', () async {
      final cubit = LessonDocumentsCubit(null, 'lesson-1');
      await cubit.load();

      expect(cubit.state.status, LessonDocumentsStatus.failure);
      expect(cubit.state.failure, const UnknownFailure());
      await cubit.close();
    });
  });

  group('LessonAttachment', () {
    test('should redact signed url in toString', () {
      final file = _file('https://files.test/a.pdf?X-Amz-Signature=secret');
      expect(file.toString(), isNot(contains('secret')));
      expect(file.toString(), 'LessonAttachment(f1)');
    });

    test('should treat missing expiry as expired', () {
      const file = LessonAttachment(
        id: 'x',
        fileName: 'x',
        mimeType: '',
        url: 'https://files.test/x',
      );
      expect(file.isExpired, isTrue);
    });
  });
}
