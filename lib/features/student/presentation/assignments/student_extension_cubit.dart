import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/assignment_extension/assignment_extension_repository.dart';

/// Đơn xin gia hạn mới nhất của học viên cho một bài.
final class StudentExtensionState extends Equatable {
  const StudentExtensionState({
    this.loading = true,
    this.latest,
    this.loadFailure,
  });

  final bool loading;

  /// null = chưa gửi đơn nào.
  final StudentExtensionRequest? latest;

  /// Tải lỗi: ẩn nút gửi để không tạo đơn trùng khi chưa biết trạng thái.
  final Failure? loadFailure;

  /// Mỗi bài chỉ một đơn chờ; đã duyệt thì thôi (theo wireframe g1-ext).
  bool get canRequest =>
      !loading &&
      loadFailure == null &&
      latest?.status != ExtensionRequestStatus.pending &&
      latest?.status != ExtensionRequestStatus.approved;

  @override
  List<Object?> get props => [loading, latest, loadFailure];
}

class StudentExtensionCubit extends Cubit<StudentExtensionState> {
  StudentExtensionCubit(this._repository, this._assignmentId)
    : super(const StudentExtensionState());

  final AssignmentExtensionRepository _repository;
  final String _assignmentId;

  Future<void> load() async {
    emit(StudentExtensionState(latest: state.latest));
    final result = await _repository.list(_assignmentId);
    if (isClosed) return;
    result.when(
      success: (items) => emit(
        StudentExtensionState(
          loading: false,
          latest: items.isEmpty ? null : items.first,
        ),
      ),
      failure: (f) => emit(
        StudentExtensionState(
          loading: false,
          latest: state.latest,
          loadFailure: f,
        ),
      ),
    );
  }

  /// Gửi đơn; trả Failure để sheet hiện lỗi tại chỗ, null = thành công.
  Future<Failure?> submit({
    required String reason,
    required DateTime until,
  }) async {
    final result = await _repository.create(
      _assignmentId,
      reason: reason,
      until: until,
    );
    if (isClosed) return null;
    final failure = result.errorOrNull;
    if (failure == null) {
      emit(StudentExtensionState(loading: false, latest: result.valueOrNull));
      return null;
    }
    // Đã có đơn chờ ở nơi khác → tải lại để hiện trạng thái thật
    if (failure is ServerFailure && failure.code == ExtensionErrorCode.exists) {
      await load();
    }
    return failure;
  }
}
