import 'package:study/core/error/result.dart';
import 'package:study/features/course/data/dto/dto.dart';
import 'package:study/features/course/data/models/course_review.dart';
import 'package:study/features/course/data/models/lesson_attachment.dart';
import 'package:study/features/course/data/models/models.dart';

abstract class CourseRepository {
  // COURSE

  Future<List<CourseModel>> getCourses({
    int page = 1,
    int pageSize = 20,
    String? categoryId,
    String? level,
    String? keyword,
    bool? isFree,
  });

  Future<CourseModel> getCourseBySlug(String slug);

  Future<CourseModel> getCourse(String id);

  Future<CourseModel> createCourse(CreateCourseDto dto);

  Future<CourseModel> updateCourse(String id, CreateCourseDto dto);

  Future<void> deleteCourse(String id);

  // SECTION

  Future<SectionModel> createSection(String courseId, CreateSectionDto dto);

  Future<List<SectionModel>> getSections(String courseId);

  Future<SectionModel> getSection(String courseId, String sectionId);

  Future<void> reorderSections(String courseId, List<String> sectionIds);

  Future<SectionModel> updateSection(
    String courseId,
    String sectionId,
    CreateSectionDto dto,
  );

  Future<void> deleteSection(String courseId, String sectionId);

  // LESSON

  Future<LessonModel> createLesson(String sectionId, CreateLessonDto dto);

  Future<List<LessonModel>> getLessons(String sectionId);

  Future<void> reorderLessons(String sectionId, List<String> lessonIds);

  Future<LessonModel> getLesson(String id);

  Future<LessonModel> updateLesson(String id, CreateLessonDto dto);

  Future<void> deleteLesson(String id);

  Future<ApiResult<List<LessonAttachment>>> getLessonAttachments(
    String lessonId,
  );

  /// GET /courses/:slug/preview-lessons/:lesson_id/contents (khách xem thử)
  Future<ApiResult<List<LessonContentModel>>> getPreviewLessonContents(
    String courseSlug,
    String lessonId,
  );

  // ENROLLMENT

  Future<EnrollmentModel> enrollCourse(String courseId);

  Future<void> unenrollCourse(String courseId);

  // INTAKE (khoá theo lớp)

  /// true khi khoá còn ít nhất một lớp đang mở còn chỗ (`open-classes`).
  Future<ApiResult<bool>> hasOpenClassSeat(String courseId);

  /// `subscribed` hiện tại của đăng ký nhận thông báo khai giảng.
  Future<ApiResult<bool>> getIntakeSubscription(String courseId);

  /// Bật/tắt nhận thông báo khai giảng; trả `subscribed` server xác nhận.
  Future<ApiResult<bool>> setIntakeSubscription(
    String courseId, {
    required bool subscribed,
  });

  Future<List<EnrollmentModel>> getCourseEnrollments(
    String courseId, {
    int page = 1,
    int pageSize = 20,
  });

  Future<List<EnrollmentModel>> getMyEnrollments({
    int page = 1,
    int pageSize = 20,
    String? status,
  });

  Future<EnrollmentModel> getEnrollment(String id);

  Future<void> updateLessonProgress(String lessonId, UpdateProgressDto dto);

  // REVIEW

  /// `userId` (người đang xem) để server trả `user_reaction`; khách để null.
  Future<ApiResult<CourseReviewPage>> getCourseReviews(
    String courseId, {
    int page = 1,
    int pageSize = 10,
    String? userId,
  });

  Future<ApiResult<ReviewModel>> createReview(
    String courseId,
    CreateReviewDto dto,
  );

  Future<ApiResult<ReviewModel>> updateReview(String id, CreateReviewDto dto);

  Future<ApiResult<void>> deleteReview(String id);

  /// `reactionType`: `helpful` | `not_helpful`.
  Future<ApiResult<void>> reactToReview(
    String id, {
    String reactionType = 'helpful',
  });

  Future<ApiResult<void>> removeReviewReaction(String id);

  // CERTIFICATE

  Future<CertificateModel> verifyCertificate(String certificateNumber);

  Future<CertificateModel> issueCertificate(
    String courseId,
    String enrollmentId,
  );

  Future<List<CertificateModel>> getMyCertificates({
    int page = 1,
    int pageSize = 20,
  });

  Future<CertificateModel> getCertificate(String id);

  // CATEGORY & TAG

  Future<List<CategoryModel>> getCategories();

  Future<CategoryModel> getCategory(String id);

  Future<List<TagModel>> getTags();

  Future<TagModel> getTag(String id);
}

/// Tra cứu paginated data tại repository, tránh đưa API client vào bloc/widget.
extension CourseLearningAccess on CourseRepository {
  Future<EnrollmentModel?> findEnrollment({required String courseId}) async {
    const pageSize = 100;
    for (var page = 1; page <= 50; page++) {
      final items = await getMyEnrollments(page: page, pageSize: pageSize);
      for (final item in items) {
        if (item.courseId == courseId && item.id.isNotEmpty) return item;
      }
      if (items.length < pageSize) return null;
    }
    // Limit để server bỏ qua page không gây loop vô hạn hoặc trả false absence.
    throw StateError('Enrollment lookup exceeded 50 pages');
  }

  Future<CertificateModel?> findMyCertificate(String courseId) async {
    const pageSize = 20;
    for (var page = 1; page <= 50; page++) {
      final items = await getMyCertificates(page: page, pageSize: pageSize);
      for (final item in items) {
        if (item.courseId == courseId) return item;
      }
      if (items.length < pageSize) return null;
    }
    // Limit để server bỏ qua page không gây loop vô hạn hoặc trả false absence.
    throw StateError('Certificate lookup exceeded 50 pages');
  }
}
