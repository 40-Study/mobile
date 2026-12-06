import 'package:equatable/equatable.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/auth_response.dart';
import 'package:study/features/auth/data/models/organization_model.dart';

/// Phạm vi làm việc đọc được: tổ chức đã lưu + các tổ chức còn hoạt động.
class TeacherWorkplaceScope extends Equatable {
  const TeacherWorkplaceScope({
    required this.savedOrg,
    required this.organizations,
  });

  /// Tổ chức đang lưu trong phiên (null = cá nhân). Có thể không còn nằm
  /// trong [organizations] (đã rời tổ chức) — cubit chặn trường hợp đó.
  final OrganizationModel? savedOrg;
  final List<OrganizationModel> organizations;

  @override
  List<Object?> get props => [savedOrg, organizations];
}

/// Nơi làm việc của giáo viên: đọc phạm vi và xoay phiên khi đổi tổ chức.
abstract class TeacherWorkplaceRepository {
  /// Tổ chức đã lưu + mọi membership `active` (đủ mọi trang).
  Future<ApiResult<TeacherWorkplaceScope>> loadScope();

  /// POST /auth/select-org; trả phiên mới (đã gắn active profile hiện tại).
  /// Thiếu token → lỗi `teacher.noNewSession`. Chưa lưu phiên.
  Future<ApiResult<AuthResponse>> requestSession(OrganizationModel? org);

  /// Lưu phiên mới (tách riêng để cubit bỏ qua khi màn đã đóng).
  Future<ApiResult<void>> saveSession(AuthResponse session);
}
