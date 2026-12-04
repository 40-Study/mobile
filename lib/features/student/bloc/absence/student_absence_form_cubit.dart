import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/bloc/absence/student_absence_form_state.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

export 'student_absence_form_state.dart';

/// Lỗi nghiệp vụ không thử lại được: buổi không còn xin phép được.
const _blockingCodes = {
  kErrSessionAlreadyStarted,
  'ERR_SESSION_CANCELLED',
  'ERR_ABSENCE_REQUEST_DUPLICATE',
  'ERR_ABSENCE_ALREADY_APPROVED',
  'ERR_CLASS_ARCHIVED',
  'NOT_STUDENT',
};

bool _isBlocking(Failure failure) =>
    failure is ServerFailure &&
    (_blockingCodes.contains(failure.code) || failure.statusCode == 404);

/// Form học viên tự xin phép một buổi: preview cảnh báo khi mở, gửi kèm
/// `confirm_warnings` = đã hiện cảnh báo hay chưa.
class StudentAbsenceFormCubit extends Cubit<StudentAbsenceFormState> {
  StudentAbsenceFormCubit(this._repository, {required this.sessionId})
    : super(const StudentAbsenceFormState());

  final StudentAbsenceRepository _repository;
  final String sessionId;

  Future<void> loadPreview() async {
    if (isClosed) return;
    emit(
      state.copyWith(
        previewStatus: StudentAbsencePreviewStatus.loading,
        blockFailure: () => null,
      ),
    );
    final result = await _repository.preview(sessionId);
    if (isClosed) return;
    result.when(
      success: (preview) => emit(
        state.copyWith(
          previewStatus: StudentAbsencePreviewStatus.ready,
          preview: () => preview,
          stats: () => preview.stats,
        ),
      ),
      // Lỗi mạng/khác: vẫn cho gửi (chưa hiện cảnh báo → server trả 409 nếu có)
      failure: (failure) => emit(
        state.copyWith(
          previewStatus: _isBlocking(failure)
              ? StudentAbsencePreviewStatus.blocked
              : StudentAbsencePreviewStatus.ready,
          blockFailure: () => _isBlocking(failure) ? failure : null,
        ),
      ),
    );
  }

  Future<void> submit(String reason) async {
    final trimmed = reason.trim();
    if (isClosed ||
        !state.canSubmit ||
        trimmed.isEmpty ||
        trimmed.length > kAbsenceReasonMaxLength) {
      return;
    }
    final confirm = state.showsWarnings;
    emit(
      state.copyWith(
        submitStatus: StudentAbsenceSubmitStatus.submitting,
        submitFailure: () => null,
      ),
    );
    final result = await _repository.createRequest(
      sessionId: sessionId,
      reason: trimmed,
      confirmWarnings: confirm,
    );
    if (isClosed) return;
    result.when(
      success: (created) => emit(
        state.copyWith(
          submitStatus: StudentAbsenceSubmitStatus.success,
          created: () => created,
        ),
      ),
      failure: (error) {
        final blocking = _isBlocking(error.failure);
        emit(
          state.copyWith(
            submitStatus: StudentAbsenceSubmitStatus.failure,
            submitFailure: () => error.failure,
            // 409: số liệu vừa đổi → hiện cảnh báo mới, KHÔNG tự gửi lại
            stats: error.confirmStats == null ? null : () => error.confirmStats,
            previewStatus: blocking
                ? StudentAbsencePreviewStatus.blocked
                : null,
            blockFailure: blocking ? () => error.failure : null,
          ),
        );
      },
    );
  }
}
