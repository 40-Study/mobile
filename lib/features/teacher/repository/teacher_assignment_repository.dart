import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/teacher_assignment_manage_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Một bài tập trong màn Bài tập mọi lớp (kèm lớp của bài).
class TeacherAssignmentListItem {
  TeacherAssignmentListItem(this.json, this.classData);
  final Map<String, dynamic> json;
  final TeacherClassData classData;
  String get id => '${json['id']}';
  String get title => '${json['title'] ?? ''}';
  bool get published => json['is_published'] == true;
  DateTime? get deadline => DateTime.tryParse('${json['end_time']}')?.toLocal();

  /// 0 đang mở · 1 nháp · 2 đã đóng (quá hạn).
  int get state => !published
      ? 1
      : (deadline != null && deadline!.isBefore(DateTime.now()) ? 2 : 0);
}

/// Bài tập mọi lớp: lớp trong phạm vi + bài (hạn gần trước).
class TeacherAssignmentsOverview {
  const TeacherAssignmentsOverview(this.classes, this.rows);
  final List<TeacherClassData> classes;
  final List<TeacherAssignmentListItem> rows;
}

/// Chi tiết bài + roster/stats/gia hạn; mỗi phần lỗi riêng thì chỉ tab đó báo.
class TeacherAssignmentDetailData {
  const TeacherAssignmentDetailData(
    this.assignment, {
    this.roster,
    this.rosterFailure,
    this.stats,
    this.statsFailure,
    this.extensions,
    this.extensionsFailure,
  });
  final Map<String, dynamic> assignment;
  final AssignmentRoster? roster;
  final Failure? rosterFailure;
  final AssignmentStats? stats;
  final Failure? statsFailure;
  final List<ExtensionRequest>? extensions;
  final Failure? extensionsFailure;

  bool get published => assignment['is_published'] == true;

  /// Thông tin bài từ roster/stats (có class_name, kind, status).
  Map<String, dynamic> get ref => {
    ...?stats?.assignment,
    ...?roster?.assignment,
  };

  /// Ưu tiên `assignment.can_write` của /stats, rồi `can_write` phẳng của
  /// GET /assignments/:id; vắng cả hai → [fallback].
  bool canWrite(bool fallback) =>
      stats?.canWrite ??
      switch (assignment['can_write']) {
        final bool value => value,
        _ => fallback,
      };

  /// Học viên sẽ bị cho 0 điểm: chưa nộp, chưa có điểm, không có hạn riêng.
  int zeroCandidates(DateTime now) => (roster?.items ?? const <RosterRow>[])
      .where(
        (r) =>
            r.notSubmitted &&
            r.grade == null &&
            !(r.extension?.activeUntil?.isAfter(now) ?? false),
      )
      .length;
}

/// Bài nộp của bài + sĩ số lớp ([roster] null = không có lớp/lỗi sĩ số).
class TeacherSubmissionsData {
  const TeacherSubmissionsData(this.rows, this.roster);
  final List<Map<String, dynamic>> rows;
  final List<Map<String, dynamic>>? roster;
}

/// Bài tập của giáo viên: danh sách, sửa/tạo, quản lý (nhắc, chốt, 0 điểm,
/// gia hạn), testcase, bài nộp (bọc `teacher_assignment_manage_api.dart`).
abstract class TeacherAssignmentRepository {
  /// GET /classes/:id/assignments (đủ mọi trang).
  Future<ApiResult<List<Map<String, dynamic>>>> classAssignments(
    String classId,
  );

  /// Bài tập mọi lớp đang dạy trong [organizationId] (bỏ lớp lưu trữ).
  Future<ApiResult<TeacherAssignmentsOverview>> allAssignments({
    String? organizationId,
  });

  /// GET /assignments/:id; bài đã công bố tải thêm roster/stats/gia hạn.
  Future<ApiResult<TeacherAssignmentDetailData>> assignmentDetail(String id);

  /// POST /assignments/:id/publish | unpublish.
  Future<ApiResult<void>> setPublished(String id, {required bool published});

  /// POST /assignments (bản nháp).
  Future<ApiResult<void>> createAssignment(Map<String, dynamic> data);

  /// PUT /assignments/:id.
  Future<ApiResult<void>> updateAssignment(
    String id,
    Map<String, dynamic> data,
  );

  Future<ApiResult<RemindResult>> remind(String id, {List<String>? studentIds});

  /// [mode]: `accepted` | `auto_graded`.
  Future<ApiResult<FinalizeResult>> finalize(
    String id, {
    required String mode,
    required bool dryRun,
  });

  Future<ApiResult<ZeroResult>> zeroGrades(String id);

  Future<ApiResult<ZeroResult>> undoZeroGrades(
    String id,
    List<String> studentIds,
  );

  Future<ApiResult<void>> extend(String id, DateTime endTime);

  Future<ApiResult<void>> close(String id);

  Future<ApiResult<void>> reopen(String id);

  /// `{marked, started, finalized_grades}`.
  Future<ApiResult<Map<String, dynamic>>> regrade(String id);

  /// Sao bài sang lớp khác; trả số test case đã sao.
  Future<ApiResult<int>> duplicate(
    String id, {
    required String classId,
    String? title,
  });

  /// Lớp đích để sao bài: lớp được ghi, khác [currentClassId].
  Future<ApiResult<List<TeacherClassData>>> duplicateTargets(
    String? currentClassId,
  );

  Future<ApiResult<void>> approveExtension(
    String requestId, {
    DateTime? approvedUntil,
    String? note,
  });

  Future<ApiResult<void>> rejectExtension(String requestId, {String? note});

  /// GET /assignments/:id/testcases (đủ mọi trang).
  Future<ApiResult<List<Map<String, dynamic>>>> testcases(String id);

  Future<ApiResult<void>> addTestcase(String id, Map<String, dynamic> data);

  /// PUT chỉ trường đã đổi (BE chấm lại nếu đổi input/output/ẩn).
  Future<ApiResult<void>> updateTestcase(
    String id,
    String testcaseId,
    Map<String, dynamic> data,
  );

  Future<ApiResult<void>> deleteTestcase(String id, String testcaseId);

  /// Bài nộp + sĩ số lớp [classId] (sĩ số lỗi thì vẫn trả bài nộp).
  Future<ApiResult<TeacherSubmissionsData>> submissions(
    String id, {
    String? classId,
  });

  /// GET /submissions/:id.
  Future<ApiResult<TeacherSubmission>> submission(String submissionId);
}
