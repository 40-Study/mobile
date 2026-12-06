import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Danh sách lớp trong phạm vi + số đơn xin vắng chờ duyệt theo lớp.
class TeacherClassesData {
  const TeacherClassesData(this.classes, this.pending);
  final List<TeacherClassData> classes;

  /// classId → số đơn xin vắng chờ duyệt.
  final Map<String, int> pending;
}

/// Lớp được phân công (tab 0) hoặc lớp được truy cập (tab 1), lọc theo
/// phạm vi tổ chức đang chọn (null = cá nhân).
class TeacherClassesCubit extends TeacherLoadCubit<TeacherClassesData> {
  factory TeacherClassesCubit({
    required TeacherClassRepository classes,
    required TeacherRequestsRepository requests,
    required String? organizationId,
  }) {
    final query = _Query();
    return TeacherClassesCubit._(
      query,
      () => _fetch(classes, requests, organizationId, managed: query.managed),
    );
  }

  TeacherClassesCubit._(this._query, super.fetch);

  final _Query _query;

  /// true = tab "Được truy cập" (GET /classes).
  bool get managed => _query.managed;

  /// Đổi tab rồi tải lại (giữ dữ liệu cũ khi đang tải).
  Future<void> showManaged(bool managed) {
    _query.managed = managed;
    return refresh();
  }

  static Future<ApiResult<TeacherClassesData>> _fetch(
    TeacherClassRepository classes,
    TeacherRequestsRepository requests,
    String? organizationId, {
    required bool managed,
  }) async {
    final result = managed
        ? await classes.accessibleClasses()
        : await classes.assignedClasses();
    final rows = result.valueOrNull;
    if (rows == null) return Result.failure(result.errorOrNull!);
    // Đơn chờ duyệt chỉ để gắn chấm cam; lỗi thì bỏ qua
    final pending = <String, int>{};
    for (final r
        in (await requests.absenceRequests(status: 'pending')).valueOrNull ??
            const <TeacherAbsenceRequest>[]) {
      pending.update(r.classId, (n) => n + 1, ifAbsent: () => 1);
    }
    return Result.success(
      TeacherClassesData(
        rows
            // Dòng dạy thay chưa mở cũng lọc theo phạm vi: BE chưa trả
            // organization_id cho dòng này thì chỉ hiện ở phạm vi cá nhân,
            // tránh lộ tên lớp sang tổ chức khác
            .where((c) => c.inScope(organizationId))
            .toList(),
        pending,
      ),
    );
  }
}

class _Query {
  bool managed = false;
}
