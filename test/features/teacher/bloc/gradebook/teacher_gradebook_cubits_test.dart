import 'dart:async';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_final_grades_cubit.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_grade_columns_cubit.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_grade_entry_cubit.dart';
import 'package:study/features/teacher/bloc/gradebook/teacher_gradebook_cubit.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Gradebook extends Mock implements TeacherGradebookRepository {}

const _finalized = ServerFailure(statusCode: 409, code: 'GRADES_FINALIZED');
const _column = {
  'id': 'g1',
  'name': 'KT',
  'grade_type': 'quiz',
  'max_score': 10,
  'weight': 1,
};

TeacherGradebook _book({
  bool locked = false,
  List<Map<String, dynamic>> columns = const [_column],
}) => TeacherGradebook(
  columns: columns,
  students: const [
    {'student_id': 's1', 'student_name': 'An', 'grades': <dynamic>[]},
  ],
  locked: locked,
);

void main() {
  late _Gradebook repo;
  final l10n = lookupAppLocalizations(const Locale('vi'));

  setUpAll(() => registerFallbackValue(<Map<String, dynamic>>[]));

  setUp(() => repo = _Gradebook());

  group('TeacherGradebookCubit', () {
    TeacherGradebookCubit build() =>
        TeacherGradebookCubit(gradebook: repo, classId: 'c1');

    test('loads with finalized date and exposes the lock', () async {
      when(
        () => repo.gradebook('c1', withFinalizedAt: true),
      ).thenAnswer((_) async => Result.success(_book(locked: true)));
      final cubit = build();
      await cubit.load();
      expect(cubit.locked, isTrue);
      await cubit.close();
    });

    test('finalize skipped when only orphan columns exist', () async {
      when(() => repo.gradebook('c1', withFinalizedAt: true)).thenAnswer(
        (_) async => Result.success(
          _book(
            columns: const [
              {'id': 'orphan:x', 'orphan': true},
            ],
          ),
        ),
      );
      final cubit = build();
      await cubit.load();
      expect(await cubit.finalize(), isNull);
      verifyNever(
        () => repo.computeFinalGrades(any(), finalize: any(named: 'finalize')),
      );
      await cubit.close();
    });

    test('finalize blocks a double tap then reloads the locked book', () async {
      var locked = false;
      when(
        () => repo.gradebook('c1', withFinalizedAt: true),
      ).thenAnswer((_) async => Result.success(_book(locked: locked)));
      final completer = Completer<ApiResult<void>>();
      when(
        () => repo.computeFinalGrades('c1', finalize: true),
      ).thenAnswer((_) => completer.future);
      final cubit = build();
      await cubit.load();
      final first = cubit.finalize();
      expect(await cubit.finalize(), isNull);
      locked = true;
      completer.complete(const Result.success(null));
      expect((await first)?.isSuccess, isTrue);
      await pumpEventQueue();
      expect(cubit.locked, isTrue);
      verify(() => repo.computeFinalGrades('c1', finalize: true)).called(1);
      await cubit.close();
    });
  });

  group('TeacherGradeColumnsCubit', () {
    TeacherGradeColumnsCubit build() =>
        TeacherGradeColumnsCubit(gradebook: repo, classId: 'c1');

    setUp(() {
      when(() => repo.gradeColumns('c1')).thenAnswer(
        (_) async => const Result.success([
          {'id': 'g1'},
          {'id': 'g2'},
          {'id': 'g3'},
        ]),
      );
      when(
        () => repo.reorderGradeColumns('c1', any()),
      ).thenAnswer((_) async => const Result.success(null));
    });

    test('move swaps neighbours and reloads', () async {
      final cubit = build();
      await cubit.load();
      await cubit.move(1, up: true);
      verify(
        () => repo.reorderGradeColumns('c1', ['g2', 'g1', 'g3']),
      ).called(1);
      await pumpEventQueue();
      await cubit.move(1, up: false);
      verify(
        () => repo.reorderGradeColumns('c1', ['g1', 'g3', 'g2']),
      ).called(1);
      await pumpEventQueue();
      verify(() => repo.gradeColumns('c1')).called(3);
      await cubit.close();
    });

    test('move outside the list is ignored', () async {
      final cubit = build();
      await cubit.load();
      expect(await cubit.move(0, up: true), isNull);
      expect(await cubit.move(2, up: false), isNull);
      verifyNever(() => repo.reorderGradeColumns(any(), any()));
      await cubit.close();
    });

    test(
      'delete failure (finalized) is returned and nothing reloads',
      () async {
        when(
          () => repo.deleteGradeColumn('c1', 'g1'),
        ).thenAnswer((_) async => const Result.failure(_finalized));
        final cubit = build();
        await cubit.load();
        final result = await cubit.delete({'id': 'g1'});
        expect(
          teacherFailureMessage(result!.errorOrNull!, l10n: l10n),
          l10n.teacherGradeLockedError,
        );
        await pumpEventQueue();
        verify(() => repo.gradeColumns('c1')).called(1);
        await cubit.close();
      },
    );
  });

  group('TeacherFinalGradesCubit', () {
    test('calculate / finalize then reload', () async {
      when(() => repo.finalGrades('c1')).thenAnswer(
        (_) async => const Result.success(TeacherFinalGradesData([], 1)),
      );
      when(
        () => repo.computeFinalGrades('c1', finalize: any(named: 'finalize')),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = TeacherFinalGradesCubit(gradebook: repo, classId: 'c1');
      await cubit.load();
      await cubit.compute(finalize: false);
      await pumpEventQueue();
      await cubit.compute(finalize: true);
      await pumpEventQueue();
      verify(() => repo.computeFinalGrades('c1', finalize: false)).called(1);
      verify(() => repo.computeFinalGrades('c1', finalize: true)).called(1);
      verify(() => repo.finalGrades('c1')).called(3);
      await cubit.close();
    });

    test('finalized error surfaces the lock message', () async {
      when(() => repo.finalGrades('c1')).thenAnswer(
        (_) async => const Result.success(TeacherFinalGradesData([], 1)),
      );
      when(
        () => repo.computeFinalGrades('c1', finalize: true),
      ).thenAnswer((_) async => const Result.failure(_finalized));
      final cubit = TeacherFinalGradesCubit(gradebook: repo, classId: 'c1');
      await cubit.load();
      final failure = (await cubit.compute(finalize: true))!.errorOrNull!;
      expect(
        teacherFailureMessage(failure, l10n: l10n),
        l10n.teacherGradeLockedError,
      );
      await cubit.close();
    });
  });

  group('TeacherGradeEntryCubit', () {
    TeacherGradeEntryCubit build() => TeacherGradeEntryCubit(
      gradebook: repo,
      classId: 'c1',
      column: const {'id': 'g1', 'name': 'cũ'},
    );

    void stubBook({bool locked = false}) => when(
      () => repo.gradebook('c1'),
    ).thenAnswer((_) async => Result.success(_book(locked: locked)));

    test('picks the latest column from the server', () async {
      stubBook();
      final cubit = build();
      await cubit.load();
      expect(cubit.column['name'], 'KT');
      expect(cubit.state.load.data?.column['max_score'], 10);
      await cubit.close();
    });

    test('finalized book blocks saving', () async {
      stubBook(locked: true);
      final cubit = build();
      await cubit.load();
      expect(cubit.state.locked, isTrue);
      final outcome = await cubit.save(fresh: {'s1': '8'}, edited: const {});
      expect(outcome, TeacherGradeSaveOutcome.skipped);
      verifyNever(() => repo.insertGrades(any(), any()));
      await cubit.close();
    });

    test('saves bulk + edits, then reloads', () async {
      stubBook();
      when(
        () => repo.insertGrades('c1', any()),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.updateGrade('gr9', 7.5),
      ).thenAnswer((_) async => const Result.success(null));
      final cubit = build();
      await cubit.load();
      final outcome = await cubit.save(
        fresh: {'s1': '8'},
        edited: {'gr9': '7.5'},
      );
      expect(outcome, TeacherGradeSaveOutcome.saved);
      final grades =
          verify(() => repo.insertGrades('c1', captureAny())).captured.single
              as List<Map<String, dynamic>>;
      expect(grades.single, {
        'student_id': 's1',
        'title': 'KT',
        'grade_type': 'quiz',
        'score': 8,
        'max_score': 10,
        'weight': 1,
      });
      await pumpEventQueue();
      verify(() => repo.gradebook('c1')).called(2);
      await cubit.close();
    });

    test(
      'GRADES_FINALIZED on save locks the screen with the right message',
      () async {
        stubBook();
        when(
          () => repo.updateGrade('gr9', 6),
        ).thenAnswer((_) async => const Result.failure(_finalized));
        final cubit = build();
        await cubit.load();
        final outcome = await cubit.save(fresh: const {}, edited: {'gr9': '6'});
        expect(outcome, TeacherGradeSaveOutcome.failed);
        expect(cubit.state.locked, isTrue);
        expect(
          teacherFailureMessage(cubit.state.failure!, l10n: l10n),
          l10n.teacherGradeLockedError,
        );
        // Đã khoá → lần lưu sau bị chặn
        expect(
          await cubit.save(fresh: const {}, edited: {'gr9': '6'}),
          TeacherGradeSaveOutcome.skipped,
        );
        verify(() => repo.updateGrade('gr9', 6)).called(1);
        await cubit.close();
      },
    );

    test('bulk ok + put fails → partial, reload keeping drafts', () async {
      stubBook();
      when(
        () => repo.insertGrades('c1', any()),
      ).thenAnswer((_) async => const Result.success(null));
      when(() => repo.updateGrade('gr9', 5)).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 400)),
      );
      final cubit = build();
      await cubit.load();
      final outcome = await cubit.save(
        fresh: {'s1': '8'},
        edited: {'gr9': '5'},
        drafts: {'s1': '8', 's2': '5'},
      );
      expect(outcome, TeacherGradeSaveOutcome.partial);
      expect(cubit.state.issue, TeacherGradeSaveIssue.partial);
      await pumpEventQueue();
      verify(() => repo.gradebook('c1')).called(2);
      expect(cubit.state.load.data?.drafts, {'s1': '8', 's2': '5'});
      // Tải lại xong mới cho lưu tiếp
      expect(cubit.state.uncertain, isFalse);
      expect(cubit.state.issue, TeacherGradeSaveIssue.partial);
      await cubit.close();
    });

    test('network / 5xx on bulk → uncertain, save stays locked', () async {
      stubBook();
      when(
        () => repo.insertGrades('c1', any()),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = build();
      await cubit.load();
      expect(
        await cubit.save(fresh: {'s1': '8'}, edited: const {}),
        TeacherGradeSaveOutcome.uncertain,
      );
      expect(cubit.state.uncertain, isTrue);
      expect(
        await cubit.save(fresh: {'s1': '8'}, edited: const {}),
        TeacherGradeSaveOutcome.skipped,
      );
      verify(() => repo.insertGrades('c1', any())).called(1);
      await pumpEventQueue();
      verify(() => repo.gradebook('c1')).called(1);
      await cubit.close();
    });

    test('second tap while saving is ignored', () async {
      stubBook();
      final completer = Completer<ApiResult<void>>();
      when(
        () => repo.insertGrades('c1', any()),
      ).thenAnswer((_) => completer.future);
      final cubit = build();
      await cubit.load();
      final first = cubit.save(fresh: {'s1': '8'}, edited: const {});
      expect(cubit.state.saving, isTrue);
      expect(
        await cubit.save(fresh: {'s1': '8'}, edited: const {}),
        TeacherGradeSaveOutcome.skipped,
      );
      completer.complete(const Result.success(null));
      expect(await first, TeacherGradeSaveOutcome.saved);
      verify(() => repo.insertGrades('c1', any())).called(1);
      await cubit.close();
    });

    test(
      'keeps saving until reload ends; tap during reload is ignored',
      () async {
        stubBook();
        when(
          () => repo.insertGrades('c1', any()),
        ).thenAnswer((_) async => const Result.success(null));
        when(
          () => repo.updateGrade('gr-new', 9),
        ).thenAnswer((_) async => const Result.success(null));
        final cubit = build();
        await cubit.load();
        // Lần tải lại sau khi lưu treo tới khi test cho xong
        final reload = Completer<ApiResult<TeacherGradebook>>();
        when(() => repo.gradebook('c1')).thenAnswer((_) => reload.future);
        final first = cubit.save(fresh: {'s1': '8'}, edited: const {});
        await pumpEventQueue();
        expect(cubit.state.saving, isTrue);
        expect(cubit.state.load.isRefreshing, isTrue);
        // Bấm lưu lần 2 khi dòng chưa có grade id → không bulk lần hai
        expect(
          await cubit.save(fresh: {'s1': '8'}, edited: const {}),
          TeacherGradeSaveOutcome.skipped,
        );
        reload.complete(
          const Result.success(
            TeacherGradebook(
              columns: [_column],
              students: [
                {
                  'student_id': 's1',
                  'grades': [
                    {'id': 'gr-new', 'title': 'KT', 'grade_type': 'quiz'},
                  ],
                },
              ],
            ),
          ),
        );
        expect(await first, TeacherGradeSaveOutcome.saved);
        expect(cubit.state.saving, isFalse);
        verify(() => repo.insertGrades('c1', any())).called(1);
        // Sau tải lại dòng đã có grade → màn gửi PUT
        expect(
          await cubit.save(fresh: const {}, edited: {'gr-new': '9'}),
          TeacherGradeSaveOutcome.saved,
        );
        verify(() => repo.updateGrade('gr-new', 9)).called(1);
        verifyNever(() => repo.insertGrades('c1', any()));
        await cubit.close();
      },
    );

    test('retry after uncertain reloads, unlocks and keeps drafts', () async {
      stubBook();
      when(
        () => repo.insertGrades('c1', any()),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = build();
      await cubit.load();
      await cubit.save(
        fresh: {'s1': '8'},
        edited: const {},
        drafts: {'s1': '8'},
      );
      expect(cubit.state.uncertain, isTrue);
      await cubit.refresh();
      expect(cubit.state.uncertain, isFalse);
      expect(cubit.state.issue, isNull);
      expect(cubit.state.load.data?.drafts, {'s1': '8'});
      await cubit.close();
    });

    test('server lock is cleared by the next successful load', () async {
      stubBook();
      when(
        () => repo.updateGrade('gr9', 6),
      ).thenAnswer((_) async => const Result.failure(_finalized));
      final cubit = build();
      await cubit.load();
      await cubit.save(fresh: const {}, edited: {'gr9': '6'});
      expect(cubit.state.lockedByServer, isTrue);
      await cubit.refresh();
      expect(cubit.state.lockedByServer, isFalse);
      // Sổ thật chưa chốt → mở khoá lại
      expect(cubit.state.locked, isFalse);
      await cubit.close();
    });
  });
}
