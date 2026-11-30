import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/course/repository/note_repository.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_cubit.dart';

class _Repo extends Mock implements NoteRepository {}

const _n1 = LessonNote(id: 'n1', content: 'Một');

void main() {
  group('LessonNotesCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([_n1]));
      when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer(
        (inv) async => Result.success(
          LessonNote(
            id: 'new',
            content: inv.namedArguments[#content] as String,
            timestampSeconds: inv.namedArguments[#timestampSeconds] as int,
          ),
        ),
      );
    });

    test('should accept exactly 2000 emoji runes and reject 2001', () async {
      final cubit = LessonNotesCubit(repo, 'l1');
      final max = '😀' * kLessonNoteMaxLength;
      expect(max.length, 4000); // UTF-16 gấp đôi nhưng backend đếm rune

      await cubit.create('$max😀');
      verifyNever(
        () => repo.createNote(
          any(),
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      );

      await cubit.create(max);
      verify(
        () => repo.createNote('l1', content: max, timestampSeconds: 0),
      ).called(1);
      await cubit.close();
    });

    test('should trim content and reject whitespace-only notes', () async {
      final cubit = LessonNotesCubit(repo, 'l1');
      await cubit.create('   \n\t ');
      await cubit.create('  Tiếng Việt có dấu <script>x</script>  ');

      verify(
        () => repo.createNote(
          'l1',
          content: 'Tiếng Việt có dấu <script>x</script>',
          timestampSeconds: 0,
        ),
      ).called(1);
      expect(cubit.state.notes.first.id, 'new');
      expect(cubit.state.lastAction, LessonNotesAction.created);
      await cubit.close();
    });

    test('should send the video second as timestamp', () async {
      final cubit = LessonNotesCubit(repo, 'l1');
      await cubit.create('Mốc video', timestampSeconds: 3725);

      verify(
        () => repo.createNote('l1', content: 'Mốc video', timestampSeconds: 3725),
      ).called(1);
      expect(cubit.state.notes.first.timestampSeconds, 3725);
      await cubit.close();
    });

    test('should block update and delete on the same note concurrently', () async {
      final gate = Completer<ApiResult<void>>();
      when(() => repo.deleteNote('n1')).thenAnswer((_) => gate.future);
      final cubit = LessonNotesCubit(repo, 'l1');
      await cubit.load();

      unawaited(cubit.delete('n1'));
      await cubit.update('n1', 'Sửa');
      await cubit.delete('n1');
      gate.complete(const Result.success(null));
      await Future<void>.delayed(Duration.zero);

      verify(() => repo.deleteNote('n1')).called(1);
      verifyNever(() => repo.updateNote(any(), content: any(named: 'content')));
      expect(cubit.state.notes, isEmpty);
      await cubit.close();
    });

    test('should keep list without loading flash when reloading', () async {
      final cubit = LessonNotesCubit(repo, 'l1');
      await cubit.load();
      final statuses = <LessonNotesStatus>[];
      final sub = cubit.stream.listen((s) => statuses.add(s.status));
      await cubit.load();
      await sub.cancel();

      expect(statuses, isNot(contains(LessonNotesStatus.loading)));
      expect(cubit.state.notes, [_n1]);
      await cubit.close();
    });

    test('should expose 401 as load failure', () async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.failure(UnauthorizedFailure()));
      final cubit = LessonNotesCubit(repo, 'l1');
      await cubit.load();

      expect(cubit.state.status, LessonNotesStatus.failure);
      expect(cubit.state.failure, const UnauthorizedFailure());
      await cubit.close();
    });

    test('should not throw when closed before create returns', () async {
      final gate = Completer<ApiResult<LessonNote>>();
      when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) => gate.future);
      final cubit = LessonNotesCubit(repo, 'l1');
      final pending = cubit.create('Rời màn');
      await cubit.close();
      gate.complete(const Result.success(_n1));

      await expectLater(pending, completes);
    });
  });
}
