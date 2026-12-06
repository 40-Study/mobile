import 'package:study/core/error/result.dart';

/// Một trang danh sách (khoá học, tag…): dòng của trang + tổng số dòng BE báo.
class TeacherCoursePage {
  const TeacherCoursePage(this.items, this.total);
  final List<Map<String, dynamic>> items;
  final int total;
}

/// Đánh giá khoá học (đủ mọi trang) + thống kê sao BE trả kèm.
class TeacherCourseReviews {
  const TeacherCourseReviews(this.rows, this.raw);
  final List<Map<String, dynamic>> rows;

  /// Body trang cuối (`total`, `average_rating`, `rating_counts`).
  final Map<String, dynamic> raw;

  int get total => int.tryParse('${raw['total']}') ?? rows.length;
  double get average => double.tryParse('${raw['average_rating']}') ?? 0;
  Map<String, dynamic> get ratingCounts => raw['rating_counts'] is Map
      ? Map<String, dynamic>.from(raw['rating_counts'] as Map)
      : <String, dynamic>{};
}

/// Khoá học của giáo viên: danh sách, chi tiết, metadata (danh mục, tag,
/// tạo/sửa), học viên ghi danh, đánh giá.
abstract class TeacherCourseRepository {
  static const pageSize = 20;

  /// GET /courses/mine (status/keyword rỗng = không lọc), [pageSize]/trang.
  Future<ApiResult<TeacherCoursePage>> myCourses({
    String status = '',
    String keyword = '',
    int page = 1,
  });

  /// GET /courses/:id.
  Future<ApiResult<Map<String, dynamic>>> course(String courseId);

  /// GET /categories.
  Future<ApiResult<List<Map<String, dynamic>>>> categories();

  /// POST /courses/ (tạo) | PUT /courses/:id; trả body thô của BE
  /// (làm giá trị pop của form).
  Future<ApiResult<dynamic>> saveCourse(
    Map<String, dynamic> payload, {
    String? courseId,
  });

  /// GET /tags/ theo trang, [pageSize]/trang.
  Future<ApiResult<TeacherCoursePage>> tags({
    int page = 1,
    String keyword = '',
  });

  /// GET /courses/:id/enrollments (đủ mọi trang, lọc ở client).
  Future<ApiResult<List<Map<String, dynamic>>>> enrollments(String courseId);

  /// GET /courses/:id/reviews (đủ mọi trang).
  Future<ApiResult<TeacherCourseReviews>> reviews(String courseId);
}
