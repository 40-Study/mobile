import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/dio_error_mapper.dart';

/// Quan hệ backend chấp nhận (`oneof=parent guardian grandparent`).
const kFamilyLinkRelationships = ['parent', 'guardian', 'grandparent'];

/// Giới hạn lời nhắn theo DTO backend (`max=500`).
const kFamilyLinkMessageMaxLength = 500;

final _emailRegExp = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Check email cùng quy tắc với web trước khi gửi.
bool isValidFamilyLinkEmail(String email) =>
    _emailRegExp.hasMatch(email.trim());

final _birthDateRegExp = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Ngày sinh YYYY-MM-DD hợp lệ và không ở tương lai (backend kiểm thêm khoảng tuổi).
bool isValidFamilyLinkBirthDate(String? value) {
  if (value == null || !_birthDateRegExp.hasMatch(value)) return false;
  final date = DateTime.tryParse(value);
  return date != null && !date.isAfter(DateTime.now());
}

/// Mã lỗi nghiệp vụ backend `/family/*` (envelope {"message","code"}).
abstract final class FamilyLinkErrorCode {
  static const studentNotFound = 'STUDENT_NOT_FOUND';
  static const pendingExists = 'LINK_REQUEST_PENDING';
  static const alreadyActive = 'LINK_ALREADY_ACTIVE';
  static const circular = 'LINK_CIRCULAR';
  static const cooldown = 'LINK_REQUEST_COOLDOWN';
  static const dailyLimit = 'LINK_REQUEST_DAILY_LIMIT';
  static const linkSelf = 'LINK_SELF';
  static const parentRoleRequired = 'PARENT_ROLE_REQUIRED';
  static const parentRoleRevoked = 'PARENT_ROLE_REVOKED';
  static const requestNotFound = 'LINK_REQUEST_NOT_FOUND';
  static const requestNotPending = 'LINK_REQUEST_NOT_PENDING';
  static const linkNotFound = 'LINK_NOT_FOUND';
  static const validationFailed = 'VALIDATION_FAILED';
  // Học viên dưới 18 tuổi đã liên kết phụ huynh (chốt 2026-12-04)
  static const minorCannotUnlink = 'MINOR_CANNOT_UNLINK';
  static const minorPermissionsLocked = 'MINOR_PERMISSIONS_LOCKED';
  static const invalidStudentDob = 'INVALID_STUDENT_DOB';
}

/// Map exception sang [Failure], giữ statusCode + code backend.
Failure familyLinkFailureFrom(Object error) {
  if (error is Failure) return error;
  if (error is DioException) {
    final inner = error.error;
    final mapped = inner is Failure ? inner : DioErrorMapper.map(error);
    final body = error.response?.data;
    // Body không có message → bỏ default chung của mapper để dùng default theo code
    if (mapped is ServerFailure &&
        mapped.code != null &&
        !(body is Map &&
            (body['message'] is String || body['error'] is String))) {
      return ServerFailure(code: mapped.code, statusCode: mapped.statusCode);
    }
    return mapped;
  }
  return UnknownFailure(error.toString());
}

/// Failure cho biết danh sách local đã cũ → cần reload từ server.
bool familyLinkFailureIsStale(Failure failure) {
  if (failure is! ServerFailure) return false;
  return const {
    FamilyLinkErrorCode.requestNotFound,
    FamilyLinkErrorCode.requestNotPending,
    FamilyLinkErrorCode.parentRoleRevoked,
    FamilyLinkErrorCode.linkNotFound,
    FamilyLinkErrorCode.circular,
  }.contains(failure.code);
}
