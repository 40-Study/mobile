import 'package:bloc/bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_schedule_data.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_session_state.dart';
import 'package:study/features/teacher/data/schedule_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export '../common/teacher_load_state.dart';
export 'teacher_schedule_data.dart';
export 'teacher_session_state.dart';

/// Chi tiết buổi: lớp + quyền sửa lịch, buổi, đơn xin vắng, điểm danh (buổi
/// đã xong); huỷ buổi và tạo buổi thật từ lịch lặp.
class TeacherSessionCubit extends Cubit<TeacherSessionState> {
  TeacherSessionCubit({
    required TeacherClassRepository classes,
    required TeacherScheduleRepository schedule,
    required this.classId,
    required String? sessionId,
    this.occurrence,
    DateTime Function() now = DateTime.now,
  }) : _classes = classes,
       _schedule = schedule,
       _now = now,
       super(TeacherSessionState(sessionId: sessionId));

  final TeacherClassRepository _classes;
  final TeacherScheduleRepository _schedule;
  final String classId;

  /// Dòng lịch đã mở màn (buổi chiếu dùng json của nó).
  final TeacherOccurrence? occurrence;
  final DateTime Function() _now;
  int _seq = 0;

  /// Tải lần đầu / thử lại.
  Future<void> load() => _run(keepData: false);

  /// Tải lại, giữ nội dung đang hiện.
  Future<void> refresh() => _run(keepData: true);

  /// Màn sửa trả id buổi mới tạo → dùng buổi đó (gọi [refresh] sau).
  void useSession(String id) {
    if (isClosed) return;
    emit(state.copyWith(sessionId: () => id));
  }

  /// Huỷ buổi kèm lý do.
  Future<void> cancel(String reason) async {
    final id = state.sessionId;
    if (id == null) return;
    await _command(
      () => _schedule.cancelSession(classId, id, reason: reason),
      onSuccess: (_) {},
    );
  }

  /// Tạo buổi thật của ngày [date] từ lịch lặp [scheduleId] (giữ schedule_id).
  Future<void> createFromSchedule({
    required String scheduleId,
    required DateTime date,
  }) => _command(
    () => _schedule.createSessionFromSchedule(
      classId: classId,
      scheduleId: scheduleId,
      date: date,
    ),
    onSuccess: (id) {
      if (id != null) emit(state.copyWith(sessionId: () => id));
    },
  );

  Future<void> _command<T>(
    Future<ApiResult<T>> Function() call, {
    required void Function(T value) onSuccess,
  }) async {
    if (isClosed) return;
    emit(state.copyWith(saving: true, actionFailure: () => null));
    final result = await call();
    if (isClosed) return;
    final failure = result.errorOrNull;
    if (failure != null) {
      emit(state.copyWith(saving: false, actionFailure: () => failure));
      return;
    }
    onSuccess(result.valueOrNull as T);
    emit(state.copyWith(saving: false));
    await refresh();
  }

  Future<void> _run({required bool keepData}) async {
    if (isClosed) return;
    final seq = ++_seq;
    final keep = keepData && state.load.hasData;
    emit(
      state.copyWith(
        load: TeacherLoadState<TeacherSessionData>(
          status: TeacherLoadStatus.loading,
          data: keep ? state.load.data : null,
          hasData: keep,
        ),
      ),
    );
    final result = await _fetch(state.sessionId);
    if (isClosed || seq != _seq) return;
    emit(
      state.copyWith(
        load: result.when(
          success: (data) => TeacherLoadState<TeacherSessionData>(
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

  Future<ApiResult<TeacherSessionData>> _fetch(String? id) async {
    final detailResult = await _classes.classDetail(classId);
    final detail = detailResult.valueOrNull;
    if (detail == null) return Result.failure(detailResult.errorOrNull!);
    final write = await _classes.scheduleWriteAccess(detail);
    final writeFailure = write.errorOrNull;
    if (writeFailure != null) return Result.failure(writeFailure);
    detail.json['_schedule_write'] = write.valueOrNull;
    if (id == null) {
      return Result.success(
        TeacherSessionData(detail: detail, session: occurrence!.json),
      );
    }
    final sessionResult = await _schedule.session(classId, id);
    final session = sessionResult.valueOrNull;
    if (session == null) return Result.failure(sessionResult.errorOrNull!);
    // Phần phụ: lỗi không chặn màn chính
    final absences =
        (await _schedule.sessionAbsences(
          classId: classId,
          sessionId: id,
        )).valueOrNull ??
        const [];
    Map<String, TeacherSavedAttendance>? attendance;
    if (_done(session)) {
      attendance = (await _schedule.sessionAttendances(id)).valueOrNull;
    }
    return Result.success(
      TeacherSessionData(
        detail: detail,
        session: session,
        absences: absences,
        attendance: attendance,
      ),
    );
  }

  /// Buổi thật đã xong (completed hoặc quá giờ kết thúc, không tính huỷ).
  bool _done(Map<String, dynamic> s) {
    final status = '${s['status'] ?? 'scheduled'}';
    if (status == 'cancelled') return false;
    if (status == 'completed') return true;
    final date =
        DateTime.tryParse('${s['date']}') ?? occurrence?.date ?? _now();
    return !_now().isBefore(teacherAt(date, teacherTime(s['end_time'])));
  }
}
