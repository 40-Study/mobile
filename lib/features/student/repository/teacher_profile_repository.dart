import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';

/// Hồ sơ giảng viên công khai; không cache để luôn khớp web.
abstract class TeacherProfileRepository {
  /// Id rỗng → `ServerFailure(statusCode: 404)` mà không gọi API.
  Future<ApiResult<PublicTeacherProfile>> getPublicProfile(String teacherId);
}
