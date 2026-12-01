part of 'role_registration_cubit.dart';

enum RoleRegistrationStatus {
  initial,
  loading,
  loadFailure,
  ready,
  submitting,
  submitFailure,
  sessionExpired,
  success,
}

/// Lỗi client-side không có message server; UI map sang l10n.
enum RoleRegistrationError { loadFailed, submitFailed, loginIncomplete }

final class RoleRegistrationState extends Equatable {
  const RoleRegistrationState({
    this.status = RoleRegistrationStatus.initial,
    this.roles = const [],
    this.selectedRoleId,
    this.failure,
    this.error,
  });

  final RoleRegistrationStatus status;
  final List<RoleModel> roles;
  final String? selectedRoleId;

  /// Lỗi gốc; ServerFailure.message chỉ là message thật từ server.
  final Failure? failure;
  final RoleRegistrationError? error;

  /// Đang gửi hoặc đã lưu session → không cho rời màn để tránh ghi phiên mồ côi.
  bool get isLocked =>
      status == RoleRegistrationStatus.submitting ||
      status == RoleRegistrationStatus.success;

  /// Chỉ cho chọn/gửi khi đã có danh sách và chưa gửi xong.
  bool get canEdit =>
      status == RoleRegistrationStatus.ready ||
      status == RoleRegistrationStatus.submitFailure;

  RoleRegistrationState copyWith({
    RoleRegistrationStatus? status,
    List<RoleModel>? roles,
    String? selectedRoleId,
    Failure? failure,
    RoleRegistrationError? error,
  }) {
    return RoleRegistrationState(
      status: status ?? this.status,
      roles: roles != null ? List.of(roles) : this.roles,
      selectedRoleId: selectedRoleId ?? this.selectedRoleId,
      failure: failure ?? this.failure,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, roles, selectedRoleId, failure, error];
}
