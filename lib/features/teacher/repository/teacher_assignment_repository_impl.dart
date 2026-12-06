import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/data/tool_pagination.dart';
import 'package:study/features/teacher/repository/teacher_assignment_repository.dart';

class TeacherAssignmentRepositoryImpl implements TeacherAssignmentRepository {
  TeacherAssignmentRepositoryImpl(this._api);

  final TeacherApi _api;

  TeacherAssignmentManageApi _manage(String id) =>
      TeacherAssignmentManageApi(_api, id);

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> classAssignments(
    String classId,
  ) => teacherGuard(() => toolPages(_api, '/classes/$classId/assignments'));

  @override
  Future<ApiResult<TeacherAssignmentsOverview>> allAssignments({
    String? organizationId,
  }) => teacherGuard(() async {
    final classes = (await teacherAssignedClasses(
      _api,
    )).where((c) => c.inScope(organizationId) && !c.archived).toList();
    // BE chưa có API gộp → tải song song từng lớp
    final lists = await Future.wait(
      classes.map(
        (c) async => (await toolPages(
          _api,
          '/classes/${c.id}/assignments',
        )).map((j) => TeacherAssignmentListItem(j, c)).toList(),
      ),
    );
    final rows = lists.expand((e) => e).toList()
      ..sort(
        (a, b) => (a.deadline ?? DateTime(9999)).compareTo(
          b.deadline ?? DateTime(9999),
        ),
      );
    return TeacherAssignmentsOverview(classes, rows);
  });

  @override
  Future<ApiResult<TeacherAssignmentDetailData>> assignmentDetail(String id) =>
      teacherGuard(() async {
        final assignment = toolPayload(await _api.get('/assignments/$id'));
        if (assignment['is_published'] != true) {
          return TeacherAssignmentDetailData(assignment);
        }
        final manage = _manage(id);
        // Mỗi phần tải riêng: lỗi một phần chỉ hiện trong tab của nó
        final (roster, stats, extensions) = await (
          teacherGuard(manage.roster),
          teacherGuard(manage.stats),
          teacherGuard(manage.extensionRequests),
        ).wait;
        return TeacherAssignmentDetailData(
          assignment,
          roster: roster.valueOrNull,
          rosterFailure: roster.errorOrNull,
          stats: stats.valueOrNull,
          statsFailure: stats.errorOrNull,
          extensions: extensions.valueOrNull,
          extensionsFailure: extensions.errorOrNull,
        );
      });

  @override
  Future<ApiResult<void>> setPublished(String id, {required bool published}) =>
      teacherGuard(
        () => _api.post(
          '/assignments/$id/${published ? 'publish' : 'unpublish'}',
        ),
      );

  @override
  Future<ApiResult<void>> createAssignment(Map<String, dynamic> data) =>
      teacherGuard(() => _api.post('/assignments', data: data));

  @override
  Future<ApiResult<void>> updateAssignment(
    String id,
    Map<String, dynamic> data,
  ) => teacherGuard(() => _api.put('/assignments/$id', data: data));

  @override
  Future<ApiResult<RemindResult>> remind(
    String id, {
    List<String>? studentIds,
  }) => teacherGuard(() => _manage(id).remind(studentIds: studentIds));

  @override
  Future<ApiResult<FinalizeResult>> finalize(
    String id, {
    required String mode,
    required bool dryRun,
  }) => teacherGuard(() => _manage(id).finalize(mode: mode, dryRun: dryRun));

  @override
  Future<ApiResult<ZeroResult>> zeroGrades(String id) =>
      teacherGuard(() => _manage(id).zeroGrades());

  @override
  Future<ApiResult<ZeroResult>> undoZeroGrades(
    String id,
    List<String> studentIds,
  ) => teacherGuard(() => _manage(id).undoZeroGrades(studentIds));

  @override
  Future<ApiResult<void>> extend(String id, DateTime endTime) =>
      teacherGuard(() => _manage(id).extend(endTime));

  @override
  Future<ApiResult<void>> close(String id) =>
      teacherGuard(() => _manage(id).close());

  @override
  Future<ApiResult<void>> reopen(String id) =>
      teacherGuard(() => _manage(id).reopen());

  @override
  Future<ApiResult<Map<String, dynamic>>> regrade(String id) =>
      teacherGuard(() => _manage(id).regrade());

  @override
  Future<ApiResult<int>> duplicate(
    String id, {
    required String classId,
    String? title,
  }) => teacherGuard(() async {
    final r = await _manage(id).duplicate(classId: classId, title: title);
    return num.tryParse('${r['test_case_count']}')?.toInt() ?? 0;
  });

  @override
  Future<ApiResult<List<TeacherClassData>>> duplicateTargets(
    String? currentClassId,
  ) => teacherGuard(
    () async => (await teacherAssignedClasses(
      _api,
    )).where((c) => c.canManage && c.id != currentClassId).toList(),
  );

  @override
  Future<ApiResult<void>> approveExtension(
    String requestId, {
    DateTime? approvedUntil,
    String? note,
  }) => teacherGuard(
    // Route gia hạn không theo bài nên id bài để trống
    () => _manage(
      '',
    ).approveExtension(requestId, approvedUntil: approvedUntil, note: note),
  );

  @override
  Future<ApiResult<void>> rejectExtension(String requestId, {String? note}) =>
      teacherGuard(() => _manage('').rejectExtension(requestId, note: note));

  @override
  Future<ApiResult<List<Map<String, dynamic>>>> testcases(String id) =>
      teacherGuard(() => toolPages(_api, '/assignments/$id/testcases'));

  @override
  Future<ApiResult<void>> addTestcase(String id, Map<String, dynamic> data) =>
      teacherGuard(() => _api.post('/assignments/$id/testcases', data: data));

  @override
  Future<ApiResult<void>> updateTestcase(
    String id,
    String testcaseId,
    Map<String, dynamic> data,
  ) => teacherGuard(
    () => _api.put('/assignments/$id/testcases/$testcaseId', data: data),
  );

  @override
  Future<ApiResult<void>> deleteTestcase(String id, String testcaseId) =>
      teacherGuard(() => _api.delete('/assignments/$id/testcases/$testcaseId'));

  @override
  Future<ApiResult<TeacherSubmissionsData>> submissions(
    String id, {
    String? classId,
  }) => teacherGuard(() async {
    // Sĩ số tải song song, lỗi thì vẫn hiện bài nộp
    final roster = classId == null || classId.isEmpty
        ? Future<List<Map<String, dynamic>>?>.value()
        : teacherAllPages(_api, '/classes/$classId/students', 'students')
              .then<List<Map<String, dynamic>>?>((r) => r)
              .catchError((Object _) => null);
    final rows = await toolPages(_api, '/submissions/assignment/$id');
    return TeacherSubmissionsData(rows, await roster);
  });

  @override
  Future<ApiResult<TeacherSubmission>> submission(String submissionId) =>
      teacherGuard(
        () async => TeacherSubmission(
          toolPayload(await _api.get('/submissions/$submissionId')),
        ),
      );
}
