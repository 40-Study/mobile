import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/models/lesson_note.dart';
import 'package:study/features/course/repository/note_repository.dart';
import 'package:study/features/student/bloc/lesson_notes/lesson_notes_cubit.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/widgets/lesson_notes_section.dart';

class _Repo extends Mock implements NoteRepository {}

const _note = LessonNote(
  id: 'n1',
  content: 'Nhớ dispose()',
  timestampSeconds: 165,
);

void main() {
  group('LessonNotesSection', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
      ValueNotifier<int?>? position,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: BlocProvider(
              create: (_) => LessonNotesCubit(repo, 'l1')..load(),
              child: LessonNotesSection(positionSeconds: position),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void stubCreate(ApiResult<LessonNote> result) => when(
      () => repo.createNote(
        'l1',
        content: any(named: 'content'),
        timestampSeconds: any(named: 'timestampSeconds'),
      ),
    ).thenAnswer((_) async => result);

    testWidgets('should show server notes without sample data (vi)', (
      tester,
    ) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([_note]));

      await pump(tester);

      expect(find.text('Nhớ dispose()'), findsOneWidget);
      expect(find.text('02:45'), findsOneWidget);
      expect(find.text('Ghi chú của bạn (1)'), findsOneWidget);
      expect(find.textContaining('initState'), findsNothing);
    });

    testWidgets('should show empty state in English', (tester) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([]));

      await pump(tester, locale: const Locale('en'));

      expect(find.text('No notes yet'), findsOneWidget);
      expect(find.text('Your notes (0)'), findsOneWidget);
    });

    testWidgets('should show error and retry load', (tester) async {
      var calls = 0;
      when(() => repo.getLessonNotes('l1')).thenAnswer((_) async {
        calls++;
        return calls == 1
            ? const Result.failure(UnknownFailure())
            : const Result.success([_note]);
      });

      await pump(tester);
      expect(find.text('Không tải được ghi chú.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lesson_notes_retry')));
      await tester.pumpAndSettle();

      expect(find.text('Nhớ dispose()'), findsOneWidget);
    });

    testWidgets('should attach current video second and clear on success', (
      tester,
    ) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([]));
      stubCreate(
        const Result.success(
          LessonNote(id: 'n2', content: 'Mới', timestampSeconds: 75),
        ),
      );
      final position = ValueNotifier<int?>(75);
      addTearDown(position.dispose);

      await pump(tester, position: position);
      expect(find.text('Tại 01:15'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('lesson_notes_composer')),
        'Mới',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('lesson_notes_save')));
      await tester.pumpAndSettle();

      verify(
        () => repo.createNote('l1', content: 'Mới', timestampSeconds: 75),
      ).called(1);
      final field = tester.widget<TextField>(
        find.byKey(const Key('lesson_notes_composer')),
      );
      expect(field.controller!.text, isEmpty);
      expect(find.text('Đã lưu ghi chú'), findsOneWidget);
    });

    testWidgets('should keep typed text when save fails', (tester) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([]));
      stubCreate(const Result.failure(UnknownFailure()));

      await pump(tester);
      // Không có video thì không hiện mốc
      expect(find.textContaining('Tại '), findsNothing);
      await tester.enterText(
        find.byKey(const Key('lesson_notes_composer')),
        'Đang gõ',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('lesson_notes_save')));
      await tester.pumpAndSettle();

      verify(
        () => repo.createNote('l1', content: 'Đang gõ', timestampSeconds: 0),
      ).called(1);
      expect(find.text('Đang gõ'), findsOneWidget);
      expect(
        find.text('Không lưu được ghi chú. Nội dung bạn gõ vẫn được giữ lại.'),
        findsOneWidget,
      );
    });

    testWidgets('should block too long note with message', (tester) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([]));

      await pump(tester);
      await tester.enterText(
        find.byKey(const Key('lesson_notes_composer')),
        'a' * (kLessonNoteMaxLength + 1),
      );
      await tester.pump();

      expect(find.text('Ghi chú tối đa 2000 ký tự.'), findsOneWidget);
      final save = tester.widget<ButtonStyleButton>(
        find.byKey(const Key('lesson_notes_save')),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('should delete note only after confirmation', (tester) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([_note]));
      when(
        () => repo.deleteNote('n1'),
      ).thenAnswer((_) async => const Result.success(null));

      await pump(tester);
      await tester.tap(find.byKey(const Key('lesson_note_delete_n1')));
      await tester.pumpAndSettle();
      verifyNever(() => repo.deleteNote(any()));

      await tester.tap(find.byKey(const Key('lesson_notes_delete_confirm')));
      await tester.pumpAndSettle();

      verify(() => repo.deleteNote('n1')).called(1);
      expect(find.text('Nhớ dispose()'), findsNothing);
    });

    testWidgets('should save edited note content', (tester) async {
      when(
        () => repo.getLessonNotes('l1'),
      ).thenAnswer((_) async => const Result.success([_note]));
      when(() => repo.updateNote('n1', content: 'Sửa rồi')).thenAnswer(
        (_) async => Result.success(_note.copyWith(content: 'Sửa rồi')),
      );

      await pump(tester);
      await tester.tap(find.byKey(const Key('lesson_note_edit_n1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('lesson_note_editor_n1')),
        'Sửa rồi',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('lesson_note_save_n1')));
      await tester.pumpAndSettle();

      verify(() => repo.updateNote('n1', content: 'Sửa rồi')).called(1);
      expect(find.byKey(const Key('lesson_note_editor_n1')), findsNothing);
      expect(find.text('Sửa rồi'), findsOneWidget);
    });
  });
}
