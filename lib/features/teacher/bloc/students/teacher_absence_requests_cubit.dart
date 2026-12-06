import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

export '../common/teacher_load_cubit.dart';

/// Đơn xin vắng của học sinh (mọi trạng thái); tab/lớp lọc ở màn.
class TeacherAbsenceRequestsCubit
    extends TeacherLoadCubit<List<TeacherAbsenceRequest>> {
  TeacherAbsenceRequestsCubit({required TeacherRequestsRepository requests})
    : super(() => requests.absenceRequests());
}
