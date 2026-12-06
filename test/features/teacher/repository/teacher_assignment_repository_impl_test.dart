import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository_impl.dart';

import '_teacher_api_mock.dart';

void main() {
  late MockTeacherApi api;
  late TeacherAssignmentRepositoryImpl repo;

  setUp(() {
    api = MockTeacherApi();
    repo = TeacherAssignmentRepositoryImpl(api);
    api.whenPost().thenAnswer((_) async => {'data': <String, dynamic>{}});
  });

  dynamic postedData(String path) => verify(
    () => api.post(path, data: captureAny<dynamic>(named: 'data')),
  ).captured.single;

  group('TeacherAssignmentRepositoryImpl', () {
    test('publish / unpublish hit the right route without body', () async {
      await repo.setPublished('a1', published: true);
      await repo.setPublished('a1', published: false);
      verify(() => api.post('/assignments/a1/publish')).called(1);
      verify(() => api.post('/assignments/a1/unpublish')).called(1);
    });

    test('remind sends student_ids only for one student', () async {
      api
          .whenPost('/assignments/a1/reminders')
          .thenAnswer(
            (_) async => {
              'data': {
                'reminded': ['s1'],
                'skipped': <dynamic>[],
              },
            },
          );
      final all = await repo.remind('a1');
      expect(postedData('/assignments/a1/reminders'), <String, dynamic>{});
      expect(all.valueOrNull?.reminded, ['s1']);
      await repo.remind('a1', studentIds: ['s2']);
      expect(postedData('/assignments/a1/reminders'), {
        'student_ids': ['s2'],
      });
    });

    test('zero / undo / extend keep the backend payload', () async {
      await repo.zeroGrades('a1');
      expect(postedData('/assignments/a1/zero-grades'), <String, dynamic>{});
      await repo.undoZeroGrades('a1', ['s1']);
      expect(postedData('/assignments/a1/zero-grades/undo'), {
        'student_ids': ['s1'],
      });
      await repo.extend('a1', DateTime.utc(2026, 12, 20, 10));
      expect(postedData('/assignments/a1/extend'), {
        'end_time': '2026-12-20T10:00:00.000Z',
      });
    });

    test('finalize sends mode + dry_run', () async {
      await repo.finalize('a1', mode: 'accepted', dryRun: true);
      expect(postedData('/assignments/a1/finalize-grades'), {
        'mode': 'accepted',
        'dry_run': true,
      });
    });

    test('duplicate returns copied test case count', () async {
      api
          .whenPost('/assignments/a1/duplicate')
          .thenAnswer(
            (_) async => {
              'data': {'test_case_count': 4},
            },
          );
      final result = await repo.duplicate('a1', classId: 'c2', title: ' X ');
      expect(result.valueOrNull, 4);
      expect(postedData('/assignments/a1/duplicate'), {
        'class_id': 'c2',
        'title': 'X',
      });
    });

    test('approve / reject extension use the request route', () async {
      await repo.approveExtension('r1', note: ' ok ');
      expect(postedData('/extension-requests/r1/approve'), {'note': 'ok'});
      await repo.rejectExtension('r1');
      expect(postedData('/extension-requests/r1/reject'), <String, dynamic>{});
    });

    test('draft detail does not load roster/stats', () async {
      api
          .whenGet('/assignments/a1')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'a1', 'is_published': false},
            },
          );
      final result = await repo.assignmentDetail('a1');
      expect(result.valueOrNull?.published, isFalse);
      verifyNever(
        () => api.get('/assignments/a1/roster', query: any(named: 'query')),
      );
    });

    test('published detail keeps partial failures per tab', () async {
      api
          .whenGet('/assignments/a1')
          .thenAnswer(
            (_) async => {
              'data': {'id': 'a1', 'is_published': true, 'can_write': false},
            },
          );
      api
          .whenGet('/assignments/a1/roster')
          .thenAnswer(
            (_) async => {
              'data': {
                'items': [
                  {'student_id': 's1', 'state': 'not_submitted'},
                ],
                'total': 1,
              },
            },
          );
      api
          .whenGet('/assignments/a1/stats')
          .thenThrow(teacherDioError(500, {'code': 'X'}));
      api
          .whenGet('/assignments/a1/extension-requests')
          .thenAnswer((_) async => {'data': <dynamic>[]});
      final data = (await repo.assignmentDetail('a1')).valueOrNull!;
      expect(data.roster?.items.single.studentId, 's1');
      expect(data.stats, isNull);
      expect(data.statsFailure, isA<ServerFailure>());
      expect(data.extensions, isEmpty);
      // can_write phẳng của bài thắng quyền truyền vào
      expect(data.canWrite(true), isFalse);
      expect(data.zeroCandidates(DateTime.now()), 1);
    });

    test('submissions survive a roster failure', () async {
      api
          .whenGet('/submissions/assignment/a1')
          .thenAnswer(
            (_) async => {
              'data': [
                {'id': 'sub1'},
              ],
              'total': 1,
            },
          );
      api
          .whenGet('/classes/c1/students')
          .thenThrow(teacherDioError(403, {'code': 'ERR_FORBIDDEN'}));
      final data = (await repo.submissions('a1', classId: 'c1')).valueOrNull!;
      expect(data.rows.single['id'], 'sub1');
      expect(data.roster, isNull);
    });

    test('maps GRADES_FINALIZED to a ServerFailure code', () async {
      api
          .whenPost('/assignments/a1/zero-grades')
          .thenThrow(teacherDioError(409, {'code': 'GRADES_FINALIZED'}));
      final result = await repo.zeroGrades('a1');
      expect(
        result.errorOrNull,
        const ServerFailure(code: 'GRADES_FINALIZED', statusCode: 409),
      );
    });
  });
}
