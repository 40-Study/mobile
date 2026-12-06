import 'package:bloc/bloc.dart';
import 'package:study/features/teacher/bloc/shell/teacher_shell_badges_state.dart';
import 'package:study/features/teacher/data/assignment_todo_api.dart';
import 'package:study/features/teacher/repository/teacher_assignment_todo_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

export 'teacher_shell_badges_state.dart';

/// Badge drawer: "Bài tập" (todo) và "Đơn xin vắng" (chờ duyệt).
class TeacherShellBadgesCubit extends Cubit<TeacherShellBadgesState> {
  TeacherShellBadgesCubit({
    required TeacherRequestsRepository requests,
    required TeacherAssignmentTodoRepository todo,
  }) : _requests = requests,
       _todo = todo,
       super(const TeacherShellBadgesState());

  final TeacherRequestsRepository _requests;
  final TeacherAssignmentTodoRepository _todo;

  /// Số đơn xin vắng chờ duyệt; lỗi thì 0.
  Future<void> loadPendingAbsence() async {
    final result = await _requests.absenceRequests(status: 'pending');
    if (isClosed) return;
    emit(state.copyWith(pendingAbsence: result.valueOrNull?.length ?? 0));
  }

  /// `badge_count` của /todo/count; lỗi thì 0.
  Future<void> loadTodoBadge() async {
    final result = await _todo.todoCount();
    if (isClosed) return;
    emit(state.copyWith(todoBadge: result.valueOrNull?.badgeCount ?? 0));
  }

  /// Số mới từ màn Việc bài tập / Hôm nay.
  void todoCountsChanged(TeacherTodoCount counts) {
    if (isClosed) return;
    emit(state.copyWith(todoBadge: counts.badgeCount));
  }
}
