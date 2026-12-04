import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

enum StudentSessionAbsenceStatus { loading, ready, failure }

class StudentSessionAbsenceState extends Equatable {
  const StudentSessionAbsenceState({
    this.status = StudentSessionAbsenceStatus.loading,
    this.request,
  });

  final StudentSessionAbsenceStatus status;

  /// Đơn của buổi (ai gửi cũng tính); null = chưa có.
  final AbsenceRequest? request;

  /// Còn gửi đơn mới được: chưa có đơn chờ duyệt/đã duyệt (backend 409).
  bool get canRequest =>
      status == StudentSessionAbsenceStatus.ready &&
      !(request?.isActive ?? false);

  @override
  List<Object?> get props => [status, request];
}

/// Đơn xin phép của một buổi trong chi tiết buổi học, lọc từ danh sách đơn
/// theo session_id (không có API theo buổi).
class StudentSessionAbsenceCubit extends Cubit<StudentSessionAbsenceState> {
  StudentSessionAbsenceCubit(this._repository, {required this.sessionId})
    : super(const StudentSessionAbsenceState());

  final StudentAbsenceRepository _repository;
  final String sessionId;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    emit(
      StudentSessionAbsenceState(
        status: StudentSessionAbsenceStatus.loading,
        request: state.request,
      ),
    );
    // Đơn mới nhất trước; buổi sắp tới nằm ở vài trang đầu
    final result = await _repository.getRequests(pageSize: 50);
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        final forSession = page.items.where(
          (r) =>
              r.sessionId == sessionId &&
              r.status != AbsenceRequestStatus.cancelled,
        );
        // Ưu tiên đơn còn hiệu lực, không thì đơn bị từ chối gần nhất
        final picked =
            forSession.where((r) => r.isActive).firstOrNull ??
            forSession.firstOrNull;
        emit(
          StudentSessionAbsenceState(
            status: StudentSessionAbsenceStatus.ready,
            request: picked,
          ),
        );
      },
      failure: (_) => emit(
        const StudentSessionAbsenceState(
          status: StudentSessionAbsenceStatus.failure,
        ),
      ),
    );
  }

  /// Đơn vừa gửi từ form: hiện ngay, không gọi lại API.
  void requestCreated(AbsenceRequest request) {
    if (isClosed) return;
    _request++;
    emit(
      StudentSessionAbsenceState(
        status: StudentSessionAbsenceStatus.ready,
        request: request,
      ),
    );
  }

  /// Huỷ đơn mình gửi còn chờ duyệt; trả lỗi (null = thành công/bỏ qua).
  Future<Failure?> cancel() async {
    final current = state.request;
    if (isClosed || current == null || !current.canStudentCancel) return null;
    final result = await _repository.cancelRequest(current.id);
    if (isClosed) return null;
    return result.when(
      success: (updated) {
        _request++;
        emit(
          StudentSessionAbsenceState(
            status: StudentSessionAbsenceStatus.ready,
            // Đã huỷ → buổi coi như chưa có đơn, xin lại được
            request: updated.status == AbsenceRequestStatus.cancelled
                ? null
                : updated,
          ),
        );
        return null;
      },
      failure: (failure) {
        // Đơn đã được xử lý → tải lại trạng thái thật
        load();
        return failure;
      },
    );
  }
}
