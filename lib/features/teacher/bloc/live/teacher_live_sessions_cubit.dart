import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_command_cubit.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_live_repository.dart';

export '../common/teacher_command_cubit.dart';

/// Buổi live + id lớp GV đang dạy (host HOẶC GV của lớp được start/end,
/// khớp BE canManageSession; lỗi tải lớp → rỗng, chỉ host được thao tác).
class TeacherLiveSessionsData {
  const TeacherLiveSessionsData(this.items, this.classIds);
  final List<Map<String, dynamic>> items;
  final Set<String> classIds;
}

/// Một buổi live + id lớp GV đang dạy.
class TeacherLiveSessionDetail {
  const TeacherLiveSessionDetail(this.item, this.classIds);
  final Map<String, dynamic> item;
  final Set<String> classIds;
}

/// Tải id lớp một lần cho mỗi cubit (dùng lại khi tải lại danh sách).
Future<Set<String>> Function() _classIdsOnce(TeacherLiveRepository live) {
  Future<Set<String>>? ids;
  return () => ids ??= live.liveClassIds().then(
    (result) => result.valueOrNull ?? <String>{},
  );
}

typedef TeacherLiveSessionsState = TeacherCommandState<TeacherLiveSessionsData>;

/// Danh sách buổi live (đã sắp theo giờ). Luồng "Bắt đầu" (xác nhận → start
/// → vào phòng) chạy ở màn qua [startFlow]; xong thì tải lại.
class TeacherLiveSessionsCubit
    extends TeacherCommandCubit<TeacherLiveSessionsData> {
  factory TeacherLiveSessionsCubit({
    required TeacherLiveRepository live,
    String? classId,
  }) {
    final classIds = _classIdsOnce(live);
    return TeacherLiveSessionsCubit._(() async {
      final ids = classIds();
      final sessions = await live.sessions(classId: classId);
      final resolved = await ids;
      return sessions.map((items) => TeacherLiveSessionsData(items, resolved));
    });
  }

  TeacherLiveSessionsCubit._(super.fetch);

  /// Chạy luồng bắt đầu buổi (UI) với cờ bận; luôn tải lại sau đó.
  Future<void> startFlow(Future<void> Function() flow) =>
      run(() => teacherGuard(flow), refreshOnFailure: true);
}

typedef TeacherLiveSessionState = TeacherCommandState<TeacherLiveSessionDetail>;

/// Chi tiết một buổi live + lệnh kết thúc / xoá / vào phòng. Lỗi lệnh ghi
/// vào state để hiện ngay trên màn.
class TeacherLiveSessionCubit
    extends TeacherCommandCubit<TeacherLiveSessionDetail> {
  factory TeacherLiveSessionCubit({
    required TeacherLiveRepository live,
    required String sessionId,
  }) {
    final classIds = _classIdsOnce(live);
    return TeacherLiveSessionCubit._(live, sessionId, () async {
      final ids = classIds();
      final item = await live.session(sessionId);
      final resolved = await ids;
      return item.map((data) => TeacherLiveSessionDetail(data, resolved));
    });
  }

  TeacherLiveSessionCubit._(this._repo, this.sessionId, super.fetch);

  final TeacherLiveRepository _repo;
  final String sessionId;

  /// POST end; thành công thì tải lại.
  Future<ApiResult<void>?> end() => run(
    () async => (await _repo.end(sessionId)).map((_) {}),
    recordFailure: true,
  );

  /// DELETE buổi chưa bắt đầu; không tải lại (màn đóng khi xong).
  Future<ApiResult<void>?> delete() =>
      run(() => _repo.delete(sessionId), recordFailure: true, reload: false);

  /// Luồng UI có thể ném lỗi (vd vào phòng): lỗi → [Failure] trong state.
  Future<ApiResult<void>?> joinFlow(Future<void> Function() flow) =>
      run(() => teacherGuard(flow), recordFailure: true);

  /// Luồng bắt đầu (tự báo lỗi bằng snackbar): luôn tải lại.
  Future<void> startFlow(Future<void> Function() flow) =>
      run(() => teacherGuard(flow), refreshOnFailure: true);
}
