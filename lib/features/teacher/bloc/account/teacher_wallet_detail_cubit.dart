import 'package:bloc/bloc.dart';
import 'package:study/features/teacher/bloc/schedule/teacher_submit_state.dart';
import 'package:study/features/teacher/repository/teacher_account_repository.dart';

export '../schedule/teacher_submit_state.dart';

/// Chi tiết giao dịch / yêu cầu rút: huỷ yêu cầu đang chờ.
class TeacherWalletDetailCubit extends Cubit<TeacherSubmitState<void>> {
  TeacherWalletDetailCubit({
    required TeacherAccountRepository account,
    required this.withdrawalId,
  }) : _repo = account,
       super(const TeacherSubmitState<void>());

  final TeacherAccountRepository _repo;
  final String withdrawalId;

  /// Huỷ yêu cầu rút; đang gửi thì bỏ qua.
  Future<void> cancel() async {
    if (isClosed || state.isSubmitting) return;
    emit(TeacherSubmitState.submitting<void>());
    final result = await _repo.cancelWithdrawal(withdrawalId);
    if (isClosed) return;
    emit(
      TeacherSubmitState<void>(
        status: result.isSuccess
            ? TeacherSubmitStatus.success
            : TeacherSubmitStatus.failure,
        failure: result.errorOrNull,
      ),
    );
  }
}
