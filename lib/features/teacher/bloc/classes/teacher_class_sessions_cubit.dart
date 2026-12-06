import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_schedule_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Tab Buổi của lớp: buổi + lịch cố định, rồi ghi quyền sửa lịch vào
/// `detail.json['_schedule_write']` (đọc qua `canSchedule`).
class TeacherClassSessionsCubit
    extends TeacherLoadCubit<TeacherClassSessionsData> {
  TeacherClassSessionsCubit({
    required TeacherClassRepository classes,
    required TeacherScheduleRepository schedule,
    required TeacherClassData Function() detail,
  }) : _schedule = schedule,
       _detail = detail,
       super(() => _fetch(classes, detail));

  final TeacherScheduleRepository _schedule;

  /// Lớp hiện tại (màn lớp tải lại thì đổi object).
  final TeacherClassData Function() _detail;

  /// Xoá lịch cố định; thành công thì tải lại, lỗi trả về để hiện snack.
  Future<Failure?> deleteSchedule(String scheduleId) async {
    final result = await _schedule.deleteSchedule(_detail().id, scheduleId);
    final failure = result.errorOrNull;
    if (failure == null && !isClosed) await refresh();
    return failure;
  }

  static Future<ApiResult<TeacherClassSessionsData>> _fetch(
    TeacherClassRepository classes,
    TeacherClassData Function() detailOf,
  ) async {
    final result = await classes.classSessions(detailOf().id);
    if (result.valueOrNull == null) return result;
    final detail = detailOf();
    final write = await classes.scheduleWriteAccess(detail);
    final failure = write.errorOrNull;
    if (failure != null) return Result.failure(failure);
    detail.json['_schedule_write'] = write.valueOrNull;
    return result;
  }
}
