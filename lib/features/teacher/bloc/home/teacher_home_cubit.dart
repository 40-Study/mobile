import 'package:bloc/bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/home/teacher_home_data.dart';
import 'package:study/features/teacher/bloc/home/teacher_home_state.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_home_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

export 'teacher_home_data.dart';
export 'teacher_home_state.dart';

/// Tab Hôm nay: lịch trong ngày là chính (lỗi → lỗi cả màn); đơn chờ duyệt,
/// live đang phát và việc bài tập là phụ (lỗi → ẩn phần đó).
class TeacherHomeCubit extends Cubit<TeacherHomeState> {
  TeacherHomeCubit({
    required TeacherHomeRepository home,
    required TeacherRequestsRepository requests,
    required TeacherAssignmentTodoRepository todo,
    required String? organizationId,
    DateTime Function() now = DateTime.now,
  }) : _home = home,
       _requests = requests,
       _todo = todo,
       _organizationId = organizationId,
       _now = now,
       super(const TeacherHomeState());

  final TeacherHomeRepository _home;
  final TeacherRequestsRepository _requests;
  final TeacherAssignmentTodoRepository _todo;
  final String? _organizationId;
  final DateTime Function() _now;
  int _seq = 0;

  /// Tải lần đầu / thử lại (spinner toàn màn).
  Future<void> load() => _run(keepData: false, clearTodo: false);

  /// Tải lại sau khi quay về từ màn con hoặc kéo để làm mới: giữ dữ liệu,
  /// bỏ số việc bài tập tạm.
  Future<void> refresh() => _run(keepData: true, clearTodo: true);

  /// Số mới từ màn Việc bài tập.
  void todoCountsChanged(TeacherTodoCount counts) {
    if (isClosed) return;
    emit(state.copyWith(todoFresh: () => counts));
  }

  Future<void> _run({required bool keepData, required bool clearTodo}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.load.hasData;
    emit(
      state.copyWith(
        load: TeacherLoadState<TeacherHomeData>(
          status: TeacherLoadStatus.loading,
          data: keep ? state.load.data : null,
          hasData: keep,
        ),
        todoFresh: clearTodo ? () => null : null,
      ),
    );
    final result = await _fetch();
    // Bỏ response cũ khi đã có lần tải mới hơn
    if (isClosed || seq != _seq) return;
    emit(
      state.copyWith(
        load: result.when(
          success: (data) => TeacherLoadState<TeacherHomeData>(
            status: TeacherLoadStatus.success,
            data: data,
            hasData: true,
          ),
          failure: (failure) => state.load.copyWith(
            status: TeacherLoadStatus.failure,
            failure: () => failure,
          ),
        ),
      ),
    );
  }

  Future<ApiResult<TeacherHomeData>> _fetch() async {
    // Ngày theo giờ VN (khớp BE), không theo múi giờ máy
    final today = teacherVnToday(_now());
    final schedule = await _home.daySchedule(_organizationId, today);
    final failure = schedule.errorOrNull;
    if (failure != null) return Result.failure(failure);
    final (classes, rows) = schedule.valueOrNull!;
    final sessions = rows.where((s) => s.status != 'cancelled').toList();
    final scope = {for (final c in classes) c.id};
    final orgId = _organizationId;
    // Đếm mọi đơn chờ của lớp trong workplace, không chỉ lớp hôm nay
    final pending =
        (await _requests.absenceRequests(status: 'pending')).valueOrNull?.where(
          (r) => orgId == null || scope.contains(r.classId),
        ) ??
        const <TeacherAbsenceRequest>[];
    // Live đang phát có thể không thuộc lịch hôm nay (phòng mở tay)
    final lives =
        (await _home.liveNow()).valueOrNull?.where((e) {
          final classId = e['class_id']?.toString();

          return classId == null || classId.isEmpty
              ? orgId == null
              : scope.contains(classId);
        }) ??
        const <Map<String, dynamic>>[];
    final todo = (await _todo.todoCount()).valueOrNull;

    return Result.success(
      TeacherHomeData(
        sessions: sessions,
        pending: pending.toList(),
        lives: lives.toList(),
        todo: todo,
      ),
    );
  }
}
