import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/data/models/teacher_review.dart';

/// Hồ sơ giảng viên công khai; không cache để luôn khớp web.
abstract class TeacherProfileRepository {
  /// Id rỗng → `ServerFailure(statusCode: 404)` mà không gọi API.
  Future<ApiResult<PublicTeacherProfile>> getPublicProfile(String teacherId);

  /// Đánh giá theo giảng viên; id rỗng → 404 mà không gọi API.
  Future<ApiResult<TeacherReviewPage>> getReviews(
    String teacherId, {
    int page = 1,
    int pageSize = 10,
  });
}
