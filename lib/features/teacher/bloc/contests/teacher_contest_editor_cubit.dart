import 'package:bloc/bloc.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';
import 'package:study/features/teacher/repository/teacher_contest_repository.dart';

export '../schedule/teacher_submit_state.dart';

/// Lưu bản nháp cuộc thi (tạo hoặc sửa theo `input.initial`); chặn bấm trùng.
class TeacherContestEditorCubit extends Cubit<TeacherSubmitState<void>> {
  TeacherContestEditorCubit({required TeacherContestRepository contests})
    : _repo = contests,
      super(const TeacherSubmitState<void>());

  final TeacherContestRepository _repo;

  /// Trả true khi đã lưu (màn pop `true`).
  Future<bool> save(TeacherContestInput input) async {
    if (isClosed || state.isSubmitting) return false;
    emit(TeacherSubmitState.submitting<void>());
    final result = await _repo.save(input);
    if (isClosed) return result.isSuccess;
    emit(
      result.when(
        success: (_) =>
            const TeacherSubmitState<void>(status: TeacherSubmitStatus.success),
        failure: (failure) => TeacherSubmitState<void>(
          status: TeacherSubmitStatus.failure,
          failure: failure,
        ),
      ),
    );

    return result.isSuccess;
  }
}
