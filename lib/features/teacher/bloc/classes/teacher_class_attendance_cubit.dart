import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Chuyên cần cả kỳ của lớp (chỉ xem).
class TeacherClassAttendanceCubit
    extends TeacherLoadCubit<TeacherClassAttendance> {
  TeacherClassAttendanceCubit({
    required TeacherClassRepository classes,
    required String classId,
  }) : super(() => classes.classAttendance(classId));
}
