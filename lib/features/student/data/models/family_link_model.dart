import 'package:freezed_annotation/freezed_annotation.dart';

part 'family_link_model.freezed.dart';
part 'family_link_model.g.dart';

/// Thông tin rút gọn của user trong yêu cầu liên kết
@freezed
abstract class LinkUserModel with _$LinkUserModel {
  const factory LinkUserModel({
    required String id,
    @Default('') String username,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @Default('') String email,
  }) = _LinkUserModel;

  factory LinkUserModel.fromJson(Map<String, dynamic> json) =>
      _$LinkUserModelFromJson(json);
}

/// Yêu cầu liên kết từ phụ huynh (student side)
@freezed
abstract class ParentLinkRequestModel with _$ParentLinkRequestModel {
  const factory ParentLinkRequestModel({
    required String id,
    @Default('pending') String status,
    @Default('parent') String relationship,
    String? message,
    @JsonKey(name: 'student_email') @Default('') String studentEmail,
    // Ngày sinh (YYYY-MM-DD) phụ huynh khai cho con; con chấp nhận thì ghi đè
    // ngày con tự khai. Null ở yêu cầu cũ.
    @JsonKey(name: 'student_date_of_birth') String? studentDateOfBirth,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'responded_at') String? respondedAt,
    LinkUserModel? parent,
    LinkUserModel? student,
  }) = _ParentLinkRequestModel;

  factory ParentLinkRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ParentLinkRequestModelFromJson(json);
}

/// Phụ huynh đã liên kết với học sinh
@freezed
abstract class LinkedParentModel with _$LinkedParentModel {
  const factory LinkedParentModel({
    required String id,
    @Default('') String username,
    @JsonKey(name: 'full_name') String? fullName,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @Default('') String email,
    @Default('parent') String relationship,
    @JsonKey(name: 'linked_at') String? linkedAt,
    // Quyền xem của phụ huynh này với dữ liệu học viên; server mặc định bật
    @JsonKey(name: 'can_view_progress') @Default(true) bool canViewProgress,
    @JsonKey(name: 'can_view_grades') @Default(true) bool canViewGrades,
    @JsonKey(name: 'can_view_attendance') @Default(true) bool canViewAttendance,
    // Học viên dưới 18 tuổi (hoặc chưa có ngày sinh): không tự huỷ liên kết,
    // không tắt quyền xem; chỉ phụ huynh huỷ được.
    @JsonKey(name: 'managed_by_parent') @Default(false) bool managedByParent,
  }) = _LinkedParentModel;

  factory LinkedParentModel.fromJson(Map<String, dynamic> json) =>
      _$LinkedParentModelFromJson(json);
}
