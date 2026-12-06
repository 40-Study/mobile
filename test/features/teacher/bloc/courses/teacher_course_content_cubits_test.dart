import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_detail_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_metadata_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_course_outline_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_exercise_editor_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_lesson_contents_cubit.dart';
import 'package:study/features/teacher/bloc/courses/teacher_quiz_editor_cubit.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';

class _Content extends Mock implements TeacherCourseContentRepository {}

class _Courses extends Mock implements TeacherCourseRepository {}

const _locked = ServerFailure(statusCode: 409, code: 'COURSE_PENDING_REVIEW');

final _sections = [
  {'id': 's1', 'title': 'A'},
  {'id': 's2', 'title': 'B'},
  {'id': 's3', 'title': 'C'},
];

void main() {
  late _Content content;
  late _Courses courses;

  setUpAll(() {
    registerFallbackValue(<Map<String, dynamic>>[]);
    registerFallbackValue(<String>[]);
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    content = _Content();
    courses = _Courses();
  });

  group('teacherCourseMoved', () {
    test('matches insert(to, removeAt(from))', () {
      List<String?> ids(List<Map<String, dynamic>> l) =>
          l.map((e) => e['id'] as String?).toList();
      expect(ids(teacherCourseMoved(_sections, 0, 1)), ['s2', 's1', 's3']);
      expect(ids(teacherCourseMoved(_sections, 2, 0)), ['s3', 's1', 's2']);
      expect(ids(_sections), ['s1', 's2', 's3']);
    });
  });

  group('TeacherCourseOutlineCubit', () {
    TeacherCourseOutlineCubit build() =>
        TeacherCourseOutlineCubit(content: content, courseId: 'c1');

    setUp(() {
      when(
        () => content.sections('c1'),
      ).thenAnswer((_) async => Result.success(_sections));
    });

    test('move sends the reordered list and reloads', () async {
      when(
        () => content.reorderSections('c1', any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = build();
      await cubit.load();
      await cubit.moveSection(_sections, 1, 0);
      final sent =
          verify(
                () => content.reorderSections('c1', captureAny()),
              ).captured.single
              as List<Map<String, dynamic>>;
      expect(sent.map((s) => s['id']), ['s2', 's1', 's3']);
      verify(() => content.sections('c1')).called(2);
      await cubit.close();
    });

    test('a second command while busy is dropped', () async {
      final gate = Completer<ApiResult<void>>();
      when(
        () => content.deleteSection('c1', 's1'),
      ).thenAnswer((_) => gate.future);
      final cubit = build();
      await cubit.load();
      final first = cubit.deleteSection('s1');
      expect(cubit.state.busy, isTrue);
      expect(await cubit.deleteLesson('l1'), isNull);
      gate.complete(const Result.success(null));
      await first;
      verifyNever(() => content.deleteLesson(any()));
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('failure keeps the outline and is cleared by refresh', () async {
      when(
        () => content.deleteLesson('l1'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      final cubit = build();
      await cubit.load();
      final result = await cubit.deleteLesson('l1');
      expect(result?.errorOrNull, _locked);
      expect(cubit.state.failure, _locked);
      expect(cubit.state.data, _sections);
      verify(() => content.sections('c1')).called(1);
      await cubit.refresh();
      expect(cubit.state.failure, isNull);
      await cubit.close();
    });
  });

  group('TeacherLessonContentsCubit', () {
    test('move/delete use the lesson id and reload on success', () async {
      final items = [
        {'id': 'x'},
        {'id': 'y'},
      ];
      when(
        () => content.lessonContents('l1'),
      ).thenAnswer((_) async => Result.success(items));
      when(
        () => content.reorderLessonContents('l1', any()),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => content.deleteLessonContent('l1', 'y'),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherLessonContentsCubit(
        content: content,
        lessonId: 'l1',
      );
      await cubit.load();
      await cubit.move(items, 0, 1);
      final sent =
          verify(
                () => content.reorderLessonContents('l1', captureAny()),
              ).captured.single
              as List<Map<String, dynamic>>;
      expect(sent.map((e) => e['id']), ['y', 'x']);
      await cubit.delete('y');
      verify(() => content.lessonContents('l1')).called(3);
      await cubit.close();
    });
  });

  group('TeacherQuizEditorCubit', () {
    setUp(() {
      when(
        () => content.quiz('q'),
      ).thenAnswer((_) async => Result.success({'id': 'q', 'title': 'Quiz'}));
      when(() => content.quiz('q2')).thenAnswer(
        (_) async => Result.success({'id': 'q2', 'title': 'Quiz (Copy)'}),
      );
    });

    test('without a quiz id nothing is loaded', () async {
      final cubit = TeacherQuizEditorCubit(content: content);
      await cubit.load();
      expect(cubit.state.load.status, TeacherLoadStatus.initial);
      verifyNever(() => content.quiz(any()));
      await cubit.close();
    });

    test('opened switches to the saved quiz', () async {
      final cubit = TeacherQuizEditorCubit(content: content);
      await cubit.opened('q');
      expect(cubit.quizId, 'q');
      expect(cubit.state.data?['title'], 'Quiz');
      await cubit.close();
    });

    test('duplicate opens the copy', () async {
      when(
        () => content.duplicateQuiz('q'),
      ).thenAnswer((_) async => const Result.success('q2'));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      final result = await cubit.duplicate();
      expect(result?.valueOrNull, 'q2');
      expect(cubit.quizId, 'q2');
      expect(cubit.state.data?['title'], 'Quiz (Copy)');
      expect(cubit.state.failure, isNull);
      await cubit.close();
    });

    test('duplicate failure is a manage note, quiz stays', () async {
      when(
        () => content.duplicateQuiz('q'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      await cubit.duplicate();
      expect(cubit.quizId, 'q');
      expect(cubit.state.failedCommand, TeacherQuizManageAction.duplicate);
      expect(cubit.state.failure, _locked);
      expect(cubit.state.data?['title'], 'Quiz');
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('delete: attempts errors are ignored; failure unlocks', () async {
      when(
        () => content.quizAttempts('q'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      when(
        () => content.deleteQuiz('q'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      expect(await cubit.deleteAttempts(), isNull);
      expect(cubit.state.busy, isFalse);
      final result = await cubit.deleteQuiz();
      expect(result?.isFailure, isTrue);
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.failedCommand, TeacherQuizManageAction.delete);
      await cubit.close();
    });

    test('delete success does not reload the deleted quiz', () async {
      when(
        () => content.deleteQuiz('q'),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      expect((await cubit.deleteQuiz())?.isSuccess, isTrue);
      verify(() => content.quiz('q')).called(1);
      await cubit.close();
    });

    test('attempts lookup clears the previous manage note', () async {
      when(
        () => content.duplicateQuiz('q'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      when(
        () => content.quizAttempts('q'),
      ).thenAnswer((_) async => const Result.success(3));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      await cubit.duplicate();
      expect(cubit.state.failure, _locked);
      expect(await cubit.deleteAttempts(), 3);
      expect(cubit.state.failure, isNull);
      await cubit.close();
    });

    test('moveQuestion sends reordered ids', () async {
      when(
        () => content.reorderQuestions('q', any()),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherQuizEditorCubit(content: content, quizId: 'q');
      await cubit.load();
      await cubit.moveQuestion(
        [
          {'id': 1},
          {'id': 2},
          {'id': 3},
        ],
        2,
        -1,
      );
      verify(() => content.reorderQuestions('q', ['1', '3', '2'])).called(1);
      await cubit.close();
    });
  });

  group('TeacherExerciseEditorCubit', () {
    setUp(() {
      when(() => content.exercise('e')).thenAnswer(
        (_) async => Result.success(
          const TeacherExerciseData({'id': 'e', 'title': 'Tổng'}, []),
        ),
      );
    });

    test('delete testcase failure is shown and data kept', () async {
      when(
        () => content.deleteTestcase('e', 't1'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      final cubit = TeacherExerciseEditorCubit(
        content: content,
        exerciseId: 'e',
      );
      await cubit.load();
      await cubit.deleteTestcase('t1');
      expect(cubit.state.failure, _locked);
      expect(cubit.title, 'Tổng');
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('delete exercise failure unlocks; success does not reload', () async {
      var calls = 0;
      when(() => content.deleteExercise('e')).thenAnswer(
        (_) async => calls++ == 0
            ? const Result.failure(NetworkFailure())
            : const Result.success(null),
      );
      final cubit = TeacherExerciseEditorCubit(
        content: content,
        exerciseId: 'e',
      );
      await cubit.load();
      expect((await cubit.deleteExercise())?.isFailure, isTrue);
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.failure, isNull);
      expect((await cubit.deleteExercise())?.isSuccess, isTrue);
      verify(() => content.exercise('e')).called(1);
      await cubit.close();
    });
  });

  group('TeacherCourseDetailCubit', () {
    test('sections failure is kept apart from the course', () async {
      when(() => courses.course('c1')).thenAnswer(
        (_) async => Result.success({'id': 'c1', 'status': 'draft'}),
      );
      when(
        () => content.sections('c1'),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = TeacherCourseDetailCubit(
        courses: courses,
        content: content,
        courseId: 'c1',
      );
      await cubit.load();
      expect(cubit.state.status, TeacherLoadStatus.success);
      expect(cubit.state.data?.status, 'draft');
      expect(cubit.state.data?.sections, isNull);
      expect(cubit.state.data?.sectionsFailure, const NetworkFailure());
      await cubit.close();
    });

    test('course failure fails the screen', () async {
      when(
        () => courses.course('c1'),
      ).thenAnswer((_) async => const Result.failure(_locked));
      when(
        () => content.sections('c1'),
      ).thenAnswer((_) async => Result.success(_sections));
      final cubit = TeacherCourseDetailCubit(
        courses: courses,
        content: content,
        courseId: 'c1',
      );
      await cubit.load();
      expect(cubit.state.status, TeacherLoadStatus.failure);
      expect(cubit.state.failure, _locked);
      await cubit.close();
    });
  });

  group('TeacherCourseMetadataCubit', () {
    test('loads categories and saves to the edited course', () async {
      when(() => courses.categories()).thenAnswer(
        (_) async => Result.success([
          {'id': 'k1', 'name': 'Lập trình'},
        ]),
      );
      when(
        () => courses.saveCourse(any(), courseId: any(named: 'courseId')),
      ).thenAnswer((_) async => const Result.success({'id': 'c1'}));
      final cubit = TeacherCourseMetadataCubit(
        courses: courses,
        courseId: 'c1',
      );
      await cubit.load();
      expect(cubit.state.data?.single['name'], 'Lập trình');
      final result = await cubit.save({'title': 'X'});
      expect(result.valueOrNull, {'id': 'c1'});
      verify(
        () => courses.saveCourse({'title': 'X'}, courseId: 'c1'),
      ).called(1);
      await cubit.close();
    });
  });
}
