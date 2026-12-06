import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/auth_response.dart';
import 'package:study/features/auth/data/models/organization_model.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_error_mapper.dart';
import 'package:study/features/teacher/repository/teacher_workplace_repository.dart';

/// Bản xem trước chỉ có không gian cá nhân; không bao giờ xoay phiên thật.
class TeacherWorkplacePreviewRepository implements TeacherWorkplaceRepository {
  const TeacherWorkplacePreviewRepository();

  @override
  Future<ApiResult<TeacherWorkplaceScope>> loadScope() async =>
      const Result.success(
        TeacherWorkplaceScope(savedOrg: null, organizations: []),
      );

  @override
  Future<ApiResult<AuthResponse>> requestSession(
    OrganizationModel? org,
  ) async => Result.failure(
    teacherFailureOf(
      TeacherFormatException(TeacherErrorCode.workplaceUnavailable),
    ),
  );

  @override
  Future<ApiResult<void>> saveSession(AuthResponse session) async =>
      const Result.success(null);
}
