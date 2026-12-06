import 'package:study/features/teacher/bloc/common/teacher_paged_cubit.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';

export '../common/teacher_paged_cubit.dart';

typedef TeacherContestsState = TeacherPagedState<TeacherContestPage>;

/// Cuộc thi giáo viên quản lý, phân trang phía BE
/// ([TeacherContestRepository.pageSize]/trang).
class TeacherContestsCubit extends TeacherPagedCubit<TeacherContestPage> {
  TeacherContestsCubit({required TeacherContestRepository contests})
    : super((page) => contests.contests(page: page));
}

/// Người tham gia một cuộc thi (sheet trong chi tiết), phân trang phía BE.
class TeacherContestParticipantsCubit
    extends TeacherPagedCubit<TeacherContestPage> {
  TeacherContestParticipantsCubit({
    required TeacherContestRepository contests,
    required String contestId,
  }) : super((page) => contests.participants(contestId, page: page));
}
