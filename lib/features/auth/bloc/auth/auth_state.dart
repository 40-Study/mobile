part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user, this.activeProfile});

  final UserModel user;
  final ProfileModel? activeProfile;

  /// Returns the role name of active profile (e.g., 'TEACHER', 'STUDENT').
  String? get roleName => activeProfile?.roleName.toUpperCase();

  /// Check if current user is a teacher.
  bool get isTeacher => roleName?.contains('TEACHER') ?? false;

  /// Học viên: đúng STUDENT hoặc ORG_STUDENT (vai tự đặt như "STUDENT_ADMIN"
  /// không phải học viên).
  bool get isStudent => roleName == 'STUDENT' || roleName == 'ORG_STUDENT';

  /// Check if current user is a parent.
  bool get isParent => roleName?.contains('PARENT') ?? false;

  /// Chủ tổ chức (đúng ORG_OWNER); ORG_ADMIN/ACADEMIC/ACCOUNTANT không phải chủ.
  bool get isOrganizationOwner => roleName == 'ORG_OWNER';

  /// Quản trị hệ thống (đúng SYSTEM_ADMIN). Không so `contains('ADMIN')`:
  /// vai ORG_ADMIN hay vai tổ chức tự đặt tên "ADMIN" không phải admin
  /// hệ thống.
  bool get isAdmin => roleName == 'SYSTEM_ADMIN';

  @override
  List<Object?> get props => [user, activeProfile];
}

final class AuthUnauthenticated extends AuthState {}
