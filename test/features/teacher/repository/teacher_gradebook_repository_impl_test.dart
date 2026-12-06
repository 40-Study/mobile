import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherGradebookRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherGradebookRepositoryImpl(api);
    api.whenPost().thenAnswer((_) async => <String, dynamic>{});
    when(
      () => api.put(any(), data: any<dynamic>(named: 'data')),
    ).thenAnswer((_) async => <String, dynamic>{});
    when(() => api.delete(any())).thenAnswer((_) async => <String, dynamic>{});
  });

  void stubBook({bool finalized = false}) {
    api
        .whenGet('/classes/c1/grades')
        .thenAnswer(
          (_) async => {
            'data': {
              'is_finalized': finalized,
              'columns': [
                {
                  'id': 'g1',
                  'name': 'KT',
                  'grade_type': 'quiz',
                  'max_score': 10,
                  'weight': 1,
                },
              ],
              'students': [
                {
                  'student_id': 's1',
                  'student_name': 'An',
                  'grades': <dynamic>[],
                },
              ],
            },
          },
        );
    api
        .whenGet('/classes/c1/students')
        .thenAnswer(
          (_) async => {
            'students': [
              {'student_id': 's1', 'full_name': 'An'},
            ],
            'total': 1,
          },
        );
  }

  group('TeacherGradebookRepositoryImpl', () {
    test('gradebook exposes the finalized lock', () async {
      stubBook(finalized: true);
      final book = (await repo.gradebook('c1')).valueOrNull!;
      expect(book.locked, isTrue);
      expect(book.hasRealColumns, isTrue);
      expect(book.students.single['student_id'], 's1');
      expect(book.finalizedAt, isNull);
    });

    test(
      'withFinalizedAt reads the latest finalized_at, errors ignored',
      () async {
        stubBook();
        api
            .whenGet('/classes/c1/final-grades')
            .thenAnswer(
              (_) async => {
                'data': [
                  {'finalized_at': '2026-12-01T01:00:00Z'},
                  {'finalized_at': '2026-12-03T01:00:00Z'},
                ],
                'total': 2,
              },
            );
        final book = (await repo.gradebook(
          'c1',
          withFinalizedAt: true,
        )).valueOrNull!;
        expect(book.finalizedAt, DateTime.utc(2026, 12, 3, 1).toLocal());

        api
            .whenGet('/classes/c1/final-grades')
            .thenThrow(teacherDioError(500, null));
        final fallback = await repo.gradebook('c1', withFinalizedAt: true);
        expect(fallback.valueOrNull?.finalizedAt, isNull);
      },
    );

    test('save column posts when new and puts when editing', () async {
      await repo.saveGradeColumn('c1', {'name': 'KT'});
      verify(
        () => api.post('/classes/c1/grade-columns', data: {'name': 'KT'}),
      ).called(1);
      await repo.saveGradeColumn('c1', {'name': 'KT2'}, columnId: 'g1');
      verify(
        () => api.put('/classes/c1/grade-columns/g1', data: {'name': 'KT2'}),
      ).called(1);
    });

    test('delete / reorder columns', () async {
      await repo.deleteGradeColumn('c1', 'g1');
      verify(() => api.delete('/classes/c1/grade-columns/g1')).called(1);
      await repo.reorderGradeColumns('c1', ['g2', 'g1']);
      verify(
        () => api.put(
          '/classes/c1/grade-columns/reorder',
          data: {
            'column_ids': ['g2', 'g1'],
          },
        ),
      ).called(1);
    });

    test('insert bulk grades and update one score', () async {
      await repo.insertGrades('c1', [
        {'student_id': 's1', 'score': 8},
      ]);
      verify(
        () => api.post(
          '/classes/c1/grades/bulk',
          data: {
            'grades': [
              {'student_id': 's1', 'score': 8},
            ],
          },
        ),
      ).called(1);
      await repo.updateGrade('gr1', 7.5);
      verify(() => api.put('/grades/gr1', data: {'score': 7.5})).called(1);
    });

    test('finalize always recalculates first', () async {
      await repo.computeFinalGrades('c1', finalize: true);
      verifyInOrder([
        () => api.post('/classes/c1/final-grades/calculate'),
        () => api.post('/classes/c1/final-grades/finalize'),
      ]);
      await repo.computeFinalGrades('c1', finalize: false);
      verifyNever(() => api.post('/classes/c1/final-grades/finalize'));
    });

    test('calculate failure skips finalize', () async {
      api
          .whenPost('/classes/c1/final-grades/calculate')
          .thenThrow(teacherDioError(409, {'code': 'GRADES_FINALIZED'}));
      final result = await repo.computeFinalGrades('c1', finalize: true);
      expect(result.errorOrNull?.code, 'GRADES_FINALIZED');
      verifyNever(() => api.post('/classes/c1/final-grades/finalize'));
    });

    test('final grades count grade columns', () async {
      api
          .whenGet('/classes/c1/final-grades')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'f1', 'finalized_at': '2026-12-02T00:00:00Z'},
              ],
              'total': 1,
            },
          );
      api
          .whenGet('/classes/c1/grade-columns')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'g1'},
                {'id': 'g2'},
              ],
            },
          );
      final data = (await repo.finalGrades('c1')).valueOrNull!;
      expect(data.columnCount, 2);
      expect(data.finalizedAt, DateTime.utc(2026, 12, 2));
    });

    test('override puts the body on the row route', () async {
      await repo.overrideFinalGrade('c1', 'f1', {'letter_grade': 'B+'});
      verify(
        () => api.put(
          '/classes/c1/final-grades/f1',
          data: {'letter_grade': 'B+'},
        ),
      ).called(1);
    });

    test('maps GRADES_FINALIZED on grade writes', () async {
      when(
        () => api.put('/grades/gr1', data: any<dynamic>(named: 'data')),
      ).thenThrow(teacherDioError(409, {'code': 'GRADES_FINALIZED'}));
      final result = await repo.updateGrade('gr1', 9);
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'GRADES_FINALIZED', statusCode: 409),
      );
    });
  });
}
