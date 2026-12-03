import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/session_detail/student_session_state.dart';
import 'package:study/features/student/data/sessions/session_attendance_record.dart';
import 'package:study/features/student/repository/session_checkin_repository.dart';

/// Trạng thái điểm danh + check-in/out của học viên cho một buổi.
class StudentSessionCubit extends Cubit<StudentSessionState> {
  StudentSessionCubit(this._repository, this.sessionId, {this.sessionDate})
    : super(const StudentSessionState());

  final SessionCheckInRepository _repository;
  final String sessionId;
  final DateTime? sessionDate;

  Future<void> load() async {
    final result = await _repository.getMyAttendance(
      sessionId,
      sessionDate: sessionDate,
    );
    if (isClosed) return;
    result.when(
      success: (record) => emit(
        StudentSessionState(status: StudentSessionStatus.ready, record: record),
      ),
      // Không tải được lịch sử: vẫn cho xem buổi, ẩn trạng thái điểm danh
      failure: (_) =>
          emit(const StudentSessionState(status: StudentSessionStatus.failure)),
    );
  }

  Future<void> checkIn() => _submit(_repository.checkIn);

  Future<void> checkOut() => _submit(_repository.checkOut);

  Future<void> _submit(
    Future<ApiResult<SessionAttendanceRecord>> Function(String) call,
  ) async {
    // Prevent duplicate request
    if (state.submitting) return;
    emit(state.copyWith(submitting: true));
    final result = await call(sessionId);
    if (isClosed) return;
    result.when(
      success: (record) => emit(
        StudentSessionState(status: StudentSessionStatus.ready, record: record),
      ),
      failure: (failure) => emit(
        StudentSessionState(
          status: state.status,
          record: state.record,
          error: _error(failure),
          errorCount: state.errorCount + 1,
        ),
      ),
    );
  }

  // 409: ngoài ngày học / buổi đã huỷ hoặc đã kết thúc (schedule_handler.go)
  SessionCheckError _error(Failure failure) => switch (failure) {
    ServerFailure(statusCode: 409) => SessionCheckError.closed,
    NetworkFailure() => SessionCheckError.network,
    _ => SessionCheckError.unknown,
  };
}
