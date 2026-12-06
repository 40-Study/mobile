import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/dto/dto.dart';
import 'package:study/features/course/data/models/course_review.dart';
import 'package:study/features/course/data/models/lesson_attachment.dart';
import 'package:study/features/course/data/models/models.dart';
import 'package:study/features/course/repository/course_repository.dart';

@LazySingleton(as: CourseRepository)
class CourseRepositoryImpl implements CourseRepository {
  const CourseRepositoryImpl(this._apiClient);

  final CourseApiClient _apiClient;

  // COURSE

  @override
  Future<List<CourseModel>> getCourses({
    int page = 1,
    int pageSize = 20,
    String? categoryId,
    String? level,
    String? keyword,
    bool? isFree,
  }) async {
    final response = await _apiClient.getCourses(
      page: page,
      pageSize: pageSize,
      categoryId: categoryId,
      level: level,
      keyword: keyword,
      isFree: isFree,
    );
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<CourseModel> getCourseBySlug(String slug) async {
    final response = await _apiClient.getCourseBySlug(slug);
    return CourseModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CourseModel> getCourse(String id) async {
    final response = await _apiClient.getCourse(id);
    return CourseModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CourseModel> createCourse(CreateCourseDto dto) async {
    final response = await _apiClient.createCourse(dto.toJson());
    return CourseModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<CourseModel> updateCourse(String id, CreateCourseDto dto) async {
    final response = await _apiClient.updateCourse(id, dto.toJson());
    return CourseModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteCourse(String id) async {
    await _apiClient.deleteCourse(id);
  }

  // SECTION

  @override
  Future<SectionModel> createSection(
    String courseId,
    CreateSectionDto dto,
  ) async {
    final response = await _apiClient.createSection(courseId, dto.toJson());
    return SectionModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<SectionModel>> getSections(String courseId) async {
    final response = await _apiClient.getSections(courseId);
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<SectionModel> getSection(String courseId, String sectionId) async {
    final response = await _apiClient.getSection(courseId, sectionId);
    return SectionModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> reorderSections(String courseId, List<String> sectionIds) async {
    await _apiClient.reorderSections(courseId, {'section_ids': sectionIds});
  }

  @override
  Future<SectionModel> updateSection(
    String courseId,
    String sectionId,
    CreateSectionDto dto,
  ) async {
    final response = await _apiClient.updateSection(
      courseId,
      sectionId,
      dto.toJson(),
    );
    return SectionModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteSection(String courseId, String sectionId) async {
    await _apiClient.deleteSection(courseId, sectionId);
  }

  // LESSON

  @override
  Future<LessonModel> createLesson(
    String sectionId,
    CreateLessonDto dto,
  ) async {
    final response = await _apiClient.createLesson(sectionId, dto.toJson());
    return LessonModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<LessonModel>> getLessons(String sectionId) async {
    final response = await _apiClient.getLessons(sectionId);
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => LessonModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<void> reorderLessons(String sectionId, List<String> lessonIds) async {
    await _apiClient.reorderLessons(sectionId, {'lesson_ids': lessonIds});
  }

  @override
  Future<LessonModel> getLesson(String id) async {
    final response = await _apiClient.getLesson(id);
    return LessonModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<LessonModel> updateLesson(String id, CreateLessonDto dto) async {
    final response = await _apiClient.updateLesson(id, dto.toJson());
    return LessonModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteLesson(String id) async {
    await _apiClient.deleteLesson(id);
  }

  @override
  Future<ApiResult<List<LessonAttachment>>> getLessonAttachments(
    String lessonId,
  ) async {
    try {
      final response = await _apiClient.getLessonAttachments(lessonId);
      final items = response.data['data']['items'] as List;
      return Result.success(
        items
            .map(
              (item) => LessonAttachment.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
    } on DioException catch (error) {
      return Result.failure(DioErrorMapper.map(error));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<List<LessonContentModel>>> getPreviewLessonContents(
    String courseSlug,
    String lessonId,
  ) async {
    try {
      final response = await _apiClient.getPreviewLessonContents(
        courseSlug,
        lessonId,
      );
      final items = response.data['data'] as List? ?? const [];
      return Result.success(
        items
            .map(
              (item) =>
                  LessonContentModel.fromJson(item as Map<String, dynamic>),
            )
            .toList(),
      );
    } on DioException catch (error) {
      return Result.failure(DioErrorMapper.map(error));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  // ENROLLMENT

  @override
  Future<EnrollmentModel> enrollCourse(String courseId) async {
    final response = await _apiClient.enrollCourse(courseId);
    return EnrollmentModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<ApiResult<bool>> hasOpenClassSeat(String courseId) => _guard(() async {
    final response = await _apiClient.getOpenClasses(courseId);
    final items = response.data['data'];
    // Sai shape → lỗi, không đoán "hết chỗ"
    if (items is! List || items.any((e) => e is! Map)) {
      throw StateError('open-classes shape');
    }
    // `is_full` false (hoặc max_students null) → còn chỗ
    return items.any((e) => (e as Map)['is_full'] != true);
  });

  @override
  Future<ApiResult<bool>> getIntakeSubscription(String courseId) =>
      _guard(() async {
        final response = await _apiClient.getIntakeSubscription(courseId);
        return _subscribedOf(response.data);
      });

  @override
  Future<ApiResult<bool>> setIntakeSubscription(
    String courseId, {
    required bool subscribed,
  }) => _guard(() async {
    final response = subscribed
        ? await _apiClient.subscribeIntake(courseId)
        : await _apiClient.unsubscribeIntake(courseId);
    return _subscribedOf(response.data);
  });

  static bool _subscribedOf(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final value = data is Map ? data['subscribed'] : null;
    if (value is! bool) throw StateError('subscribed missing');
    return value;
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Result.success(await call());
    } on DioException catch (error) {
      return Result.failure(DioErrorMapper.map(error));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  @override
  Future<void> unenrollCourse(String courseId) async {
    await _apiClient.unenrollCourse(courseId);
  }

  @override
  Future<List<EnrollmentModel>> getCourseEnrollments(
    String courseId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.getCourseEnrollments(
      courseId,
      page: page,
      pageSize: pageSize,
    );
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<List<EnrollmentModel>> getMyEnrollments({
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    final response = await _apiClient.getMyEnrollments(
      page: page,
      pageSize: pageSize,
      status: status,
    );
    final payload = response.data['data'];
    final data = (payload is List ? payload : payload?['enrollments']) as List?;
    return data
            ?.map((e) => EnrollmentModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<EnrollmentModel> getEnrollment(String id) async {
    final response = await _apiClient.getEnrollment(id);
    return EnrollmentModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<void> updateLessonProgress(
    String lessonId,
    UpdateProgressDto dto,
  ) async {
    await _apiClient.updateLessonProgress(lessonId, dto.toJson());
  }

  // REVIEW

  @override
  Future<ApiResult<CourseReviewPage>> getCourseReviews(
    String courseId, {
    int page = 1,
    int pageSize = 10,
    String? userId,
  }) => _reviewGuard(() async {
    final response = await _apiClient.getCourseReviews(
      courseId,
      page: page,
      pageSize: pageSize,
      userId: userId,
    );
    // Envelope: {data: ReviewListDTO{data, total, page, ...}}
    final data = _reviewData(response.data);
    if (data is! Map<String, dynamic>) throw const FormatException('reviews');
    return CourseReviewPage.fromJson(data);
  });

  @override
  Future<ApiResult<ReviewModel>> createReview(
    String courseId,
    CreateReviewDto dto,
  ) => _reviewGuard(() async {
    final response = await _apiClient.createReview(courseId, dto.toJson());
    return _review(response.data);
  });

  @override
  Future<ApiResult<ReviewModel>> updateReview(String id, CreateReviewDto dto) =>
      _reviewGuard(() async {
        final response = await _apiClient.updateReview(id, dto.toJson());
        return _review(response.data);
      });

  @override
  Future<ApiResult<void>> deleteReview(String id) =>
      _reviewGuard(() => _apiClient.deleteReview(id));

  @override
  Future<ApiResult<void>> reactToReview(
    String id, {
    String reactionType = 'helpful',
  }) => _reviewGuard(
    () => _apiClient.reactToReview(id, {'reaction_type': reactionType}),
  );

  @override
  Future<ApiResult<void>> removeReviewReaction(String id) =>
      _reviewGuard(() => _apiClient.removeReviewReaction(id));

  static Object? _reviewData(Object? body) =>
      body is Map<String, dynamic> ? body['data'] : null;

  static ReviewModel _review(Object? body) {
    final data = _reviewData(body);
    if (data is! Map<String, dynamic>) throw const FormatException('review');
    return ReviewModel.fromJson(data);
  }

  static Future<ApiResult<T>> _reviewGuard<T>(Future<T> Function() run) async {
    try {
      return Result.success(await run());
    } on DioException catch (error) {
      return Result.failure(DioErrorMapper.map(error));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }

  // CERTIFICATE

  @override
  Future<CertificateModel> verifyCertificate(String certificateNumber) async {
    final response = await _apiClient.verifyCertificate(certificateNumber);
    return CertificateModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<CertificateModel> issueCertificate(
    String courseId,
    String enrollmentId,
  ) async {
    try {
      final response = await _apiClient.issueCertificate({
        'course_id': courseId,
        'enrollment_id': enrollmentId,
      });
      return CertificateModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (error) {
      final body = error.response?.data;
      if (error.response?.statusCode == 409 &&
          body is Map &&
          body['code'] == 'ALREADY_ISSUED') {
        final data = body['data'];
        final id = data is Map ? data['certificate_id'] : null;
        if (id is String && id.isNotEmpty) {
          try {
            return await getCertificate(id);
          } on DioException catch (loadError) {
            // GET 404 không phải lỗi điều kiện của POST cấp chứng chỉ.
            // Bọc Failure trong DioException như interceptor mạng, để
            // caller (bloc) đọc qua `DioException.error` như các lỗi khác.
            if (loadError.response?.statusCode == 404) {
              throw DioException(
                requestOptions: loadError.requestOptions,
                response: loadError.response,
                type: DioExceptionType.badResponse,
                error: const ServerFailure(
                  statusCode: 404,
                  code: 'CERTIFICATE_LOAD_FAILED',
                ),
              );
            }
            rethrow;
          }
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<CertificateModel>> getMyCertificates({
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _apiClient.getMyCertificates(
      page: page,
      pageSize: pageSize,
    );
    final payload = response.data['data'];
    final data = (payload is List ? payload : payload?['data']) as List?;
    return data
            ?.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<CertificateModel> getCertificate(String id) async {
    final response = await _apiClient.getCertificate(id);
    return CertificateModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  // CATEGORY & TAG

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _apiClient.getCategories();
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<CategoryModel> getCategory(String id) async {
    final response = await _apiClient.getCategory(id);
    return CategoryModel.fromJson(
      response.data['data'] as Map<String, dynamic>,
    );
  }

  @override
  Future<List<TagModel>> getTags() async {
    final response = await _apiClient.getTags();
    final data = response.data['data'] as List?;
    return data
            ?.map((e) => TagModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
  }

  @override
  Future<TagModel> getTag(String id) async {
    final response = await _apiClient.getTag(id);
    return TagModel.fromJson(response.data['data'] as Map<String, dynamic>);
  }
}
