import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User Model - theo API 3.1 GET /auth/me
@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    required String id,
    @Default('') String email,
    String? username,
    @JsonKey(name: 'full_name') String? fullName,
    String? phone,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'date_of_birth') String? dateOfBirth,
    String? bio,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'password_changed_at') String? passwordChangedAt,
    // false: tài khoản Google/Facebook chưa có mật khẩu → xoá bằng OTP email.
    // null: bản cache/backend cũ chưa có field → giữ luồng mật khẩu
    @JsonKey(name: 'has_password') bool? hasPassword,
    // true: học viên đang liên kết phụ huynh nên không tự sửa ngày sinh được
    // (chỉ GET /auth/me trả field này).
    @JsonKey(name: 'date_of_birth_locked')
    @Default(false)
    bool dateOfBirthLocked,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
