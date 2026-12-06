import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';

/// Một trang danh sách cuộc thi/người tham gia: dòng + tổng (`total_count`).
class TeacherContestPage {
  const TeacherContestPage(this.items, this.total);
  final List<Map<String, dynamic>> items;
  final int total;
}

/// Cuộc thi giáo viên quản lý: danh sách, chi tiết, người tham gia, bảng xếp
/// hạng, tạo/sửa bản nháp, gửi duyệt, xoá.
abstract class TeacherContestRepository {
  static const pageSize = 20;

  /// GET /contests/manage theo trang ([pageSize]/trang).
  Future<ApiResult<TeacherContestPage>> contests({int page = 1});

  /// GET /contests/manage/:id.
  Future<ApiResult<Map<String, dynamic>>> contest(String contestId);

  /// GET /contests/manage/:id/participants theo trang.
  Future<ApiResult<TeacherContestPage>> participants(
    String contestId, {
    int page = 1,
  });

  /// GET /contests/:id/leaderboard (đủ mọi trang): body trang cuối + `rows`.
  Future<ApiResult<Map<String, dynamic>>> leaderboard(String contestId);

  /// GET /contests/manage/quiz-options.
  Future<ApiResult<List<Map<String, dynamic>>>> quizOptions();

  /// POST /contests (tạo) | PUT /contests/:id (sửa).
  Future<ApiResult<void>> save(TeacherContestInput input);

  /// POST /contests/:id/submit-review.
  Future<ApiResult<void>> submitReview(String contestId);

  /// DELETE /contests/:id (bản nháp).
  Future<ApiResult<void>> delete(String contestId);
}
