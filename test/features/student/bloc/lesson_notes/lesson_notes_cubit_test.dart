import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/course/repository/note_repository.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_cubit.dart';

class _Repo extends Mock implements NoteRepository {}

const _a = LessonNote(id: 'a', content: 'A', timestampSeconds: 10);
const _b = LessonNote(id: 'b', content: 'B');

void main() {
  group('LessonNotesCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('initial state should be initial with no notes', () {
      expect(LessonNotesCubit(repo, 'l1').state, const LessonNotesState());
    });

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should load notes of the lesson',
      setUp: () => when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([_a])),
      build: () => LessonNotesCubit(repo, 'l1'),
      act: (c) => c.load(),
      expect: () => const [
        LessonNotesState(status: LessonNotesStatus.loading),
        LessonNotesState(status: LessonNotesStatus.success, notes: [_a]),
      ],
    );

    test('should drop stale load response when reloaded', () async {
      final first = Completer<ApiResult<List<LessonNote>>>();
      var call = 0;
      when(() => repo.getLessonNotes('l1')).thenAnswer((_) {
        call++;
        return call == 1
            ? first.future
            : Future.value(const Result.success([_b]));
      });
      final cubit = LessonNotesCubit(repo, 'l1');
      addTearDown(cubit.close);

      final stale = cubit.load();
      await cubit.load();
      first.complete(const Result.success([_a]));
      await stale;

      expect(cubit.state.notes, [_b]);
    });

    test('should not lose created note when older GET returns late', () async {
      final first = Completer<ApiResult<List<LessonNote>>>();
      var call = 0;
      when(() => repo.getLessonNotes('l1')).thenAnswer((_) {
        call++;
        // GET thứ 2 (reload) có ghi chú mới từ server
        return call == 1
            ? first.future
            : Future.value(const Result.success([_a, _b]));
      });
      when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) async => const Result.success(_a));
      final cubit = LessonNotesCubit(repo, 'l1');
      addTearDown(cubit.close);

      final loading = cubit.load();
      await cubit.create('A');
      first.complete(const Result.success([_b]));
      await loading;

      expect(cubit.state.notes, [_a, _b]);
      expect(cubit.state.status, LessonNotesStatus.success);
      verify(() => repo.getLessonNotes('l1')).called(2);
    });

    test('should count content by runes like backend', () async {
      final cubit = LessonNotesCubit(repo, 'l1');
      addTearDown(cubit.close);
      // 1001 emoji = 2002 UTF-16 units nhưng chỉ 1001 rune → hợp lệ
      final emoji = '😀' * 1001;
      when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) async => const Result.success(_a));

      expect(isLessonNoteTooLong(emoji), isFalse);
      await cubit.create(emoji);
      await cubit.create('😀' * (kLessonNoteMaxLength + 1));

      verify(
        () => repo.createNote('l1', content: emoji, timestampSeconds: 0),
      ).called(1);
    });

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should send only one create request when tapped twice',
      setUp: () => when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) async => const Result.success(_a)),
      build: () => LessonNotesCubit(repo, 'l1'),
      seed: () => const LessonNotesState(
        status: LessonNotesStatus.success,
        notes: [_b],
      ),
      act: (c) async {
        unawaited(c.create('  A  ', timestampSeconds: 10));
        await c.create('A', timestampSeconds: 10);
      },
      verify: (c) {
        verify(
          () => repo.createNote('l1', content: 'A', timestampSeconds: 10),
        ).called(1);
        expect(c.state.notes, [_a, _b]);
        expect(c.state.isCreating, isFalse);
        expect(c.state.lastAction, LessonNotesAction.created);
        expect(c.state.actionFailure, isNull);
        expect(c.state.actionSeq, 1);
      },
    );

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should send 0 timestamp when no video position',
      setUp: () => when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) async => const Result.success(_b)),
      build: () => LessonNotesCubit(repo, 'l1'),
      act: (c) => c.create('B'),
      verify: (_) => verify(
        () => repo.createNote('l1', content: 'B', timestampSeconds: 0),
      ).called(1),
    );

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should keep list and report failure when create fails',
      setUp: () => when(
        () => repo.createNote(
          'l1',
          content: any(named: 'content'),
          timestampSeconds: any(named: 'timestampSeconds'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: () => LessonNotesCubit(repo, 'l1'),
      seed: () => const LessonNotesState(
        status: LessonNotesStatus.success,
        notes: [_b],
      ),
      act: (c) => c.create('A'),
      verify: (c) {
        expect(c.state.notes, [_b]);
        expect(c.state.actionFailure, isA<NetworkFailure>());
        expect(c.state.isCreating, isFalse);
      },
    );

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should not call API for empty or too long content',
      build: () => LessonNotesCubit(repo, 'l1'),
      act: (c) async {
        await c.create('   ');
        await c.create('x' * (kLessonNoteMaxLength + 1));
      },
      expect: () => const <LessonNotesState>[],
    );

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should replace updated note and remove deleted note',
      setUp: () {
        when(
          () => repo.updateNote('a', content: 'A2'),
        ).thenAnswer((_) async => Result.success(_a.copyWith(content: 'A2')));
        when(
          () => repo.deleteNote('b'),
        ).thenAnswer((_) async => const Result.success(null));
      },
      build: () => LessonNotesCubit(repo, 'l1'),
      seed: () => const LessonNotesState(
        status: LessonNotesStatus.success,
        notes: [_a, _b],
      ),
      act: (c) async {
        await c.update('a', 'A2');
        await c.delete('b');
      },
      verify: (c) {
        expect(c.state.notes, [_a.copyWith(content: 'A2')]);
        expect(c.state.lastAction, LessonNotesAction.deleted);
        expect(c.state.deletingId, isNull);
      },
    );

    blocTest<LessonNotesCubit, LessonNotesState>(
      'should keep note when delete fails',
      setUp: () => when(() => repo.deleteNote('a')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 403)),
      ),
      build: () => LessonNotesCubit(repo, 'l1'),
      seed: () => const LessonNotesState(
        status: LessonNotesStatus.success,
        notes: [_a],
      ),
      act: (c) => c.delete('a'),
      verify: (c) {
        expect(c.state.notes, [_a]);
        expect(c.state.actionFailure, isA<ServerFailure>());
      },
    );
  });
}
