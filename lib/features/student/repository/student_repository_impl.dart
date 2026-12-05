import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/timetable_occurrence.dart';

class StudentRepositoryImpl implements StudentRepository {
  StudentRepositoryImpl({
    required StudentApiClient studentApi,
    required CourseApiClient courseApi,
    required AuthRepository authRepository,
    required LastAccessedCourseStorage lastAccessedStorage,
    required QuizResultStorage quizResultStorage,
    AuthStorage? quizAuthStorage,
  }) : _studentApi = studentApi,
       _courseApi = courseApi,
       _authRepository = authRepository,
       _lastAccessedStorage = lastAccessedStorage,
       _quizResultStorage = quizResultStorage,
       _quizAuthStorage = quizAuthStorage;

  final StudentApiClient _studentApi;
  final CourseApiClient _courseApi;
  final AuthRepository _authRepository;
  final LastAccessedCourseStorage _lastAccessedStorage;
  final QuizResultStorage _quizResultStorage;
  final AuthStorage? _quizAuthStorage;
  final Map<String, Object> _quizProgressRequests = {};

  Future<String?> _getCurrentUserId() async {
    final user = await _authRepository.getSavedUser();
    return user?.id;
  }

  @override
  Future<ApiResult<List<ScheduleItemModel>>> getTodaySchedule() {
    return getScheduleByDate(DateTime.now());
  }

  List<dynamic> _extractList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map) {
      // Check common wrapper keys
      for (final key in [
        'items',
        'data',
        'courses',
        'enrollments',
        'notifications',
        'badges',
        'certificates',
      ]) {
        final nested = data[key];
        if (nested is List) return nested;
      }
      // Handle Map with numeric string keys like {"0": ..., "1": ...}
      if (data.keys.every((k) => int.tryParse(k.toString()) != null)) {
        return data.values.toList();
      }
    }
    return [];
  }

  // Flatten nested instructor/category to top-level fields for CourseModel
  Map<String, dynamic> _normalizeCourse(Map<String, dynamic> json) {
    final result = Map<String, dynamic>.from(json);
    final instructor = json['instructor'];
    if (instructor is Map) {
      result['instructor_name'] ??= instructor['name'];
      // API returns 'avatar', model expects 'instructor_avatar'
      result['instructor_avatar'] ??=
          instructor['avatar'] ?? instructor['avatar_url'];
    }
    final category = json['category'];
    if (category is Map) {
      result['category_name'] ??= category['name'];
    }
    // Handle price as String from API
    if (result['price'] is String) {
      result['price'] = double.tryParse(result['price'] as String) ?? 0;
    }
    return result;
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<Map<Object?, Object?>> _timetable(DateTime from, DateTime to) async {
    final response = await _studentApi.getMyTimetable(
      sessionsFrom: _ymd(from),
      sessionsTo: _ymd(to),
    );
    final data = response.data['data'];
    return data is Map ? data : const {};
  }

  @override
  Future<ApiResult<List<ScheduleItemModel>>> getScheduleByDate(
    DateTime date,
  ) async {
    try {
      final data = await _timetable(date, date);
      final items = timetableOccurrencesOn(data, date).map((o) {
        final e = o.entry;
        DateTime at(String? hhmm) {
          final parts = (hhmm ?? '00:00:00').split(':');
          return DateTime(
            date.year,
            date.month,
            date.day,
            int.tryParse(parts[0]) ?? 0,
            parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0,
          );
        }

        return ScheduleItemModel(
          id: (e['session_id'] ?? e['schedule_id']) as String? ?? '',
          title: e['class_name'] as String? ?? 'Class',
          type: 'class',
          classId: e['class_id'] as String?,
          courseId: e['course_id'] as String?,
          lessonId: e['lesson_id'] as String?,
          // Backend gửi teacher_name (TimetableEntryDTO)
          instructorName:
              e['teacher_name'] as String? ?? e['instructor_name'] as String?,
          startTime: at(e['start_time'] as String?),
          endTime: at(e['end_time'] as String?),
          location: e['room'] as String?,
          sessionId: e['session_id'] as String?,
          topic: e['topic'] as String?,
          notes: e['notes'] as String?,
          cancelled: o.cancelled,
          extra: o.extra,
        );
      }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

      return Result.success(items);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<Set<DateTime>>> getEventDates(DateTime month) async {
    try {
      final firstDay = DateTime(month.year, month.month, 1);
      final lastDay = DateTime(month.year, month.month + 1, 0);
      final data = await _timetable(firstDay, lastDay);

      final dates = <DateTime>{};
      for (
        var d = firstDay;
        !d.isAfter(lastDay);
        d = DateTime(d.year, d.month, d.day + 1)
      ) {
        // Chỉ đánh dấu ngày còn buổi học (bỏ ngày chỉ có buổi huỷ)
        if (timetableOccurrencesOn(data, d).any((o) => !o.cancelled)) {
          dates.add(d);
        }
      }

      return Result.success(dates);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<List<AssignmentModel>>> getPendingAssignments() async {
    try {
      // Use enrollments to get pending assignments
      final data = await _allEnrollments();
      // Collect assignments from enrollments
      final assignments = <AssignmentModel>[];
      for (final enrollment in data) {
        final enrollmentId = enrollment['id'] as String?;
        final assignmentList = enrollment['pending_assignments'] as List? ?? [];
        for (final e in assignmentList) {
          final json = Map<String, dynamic>.from(e as Map);
          json['enrollment_id'] = enrollmentId;
          assignments.add(AssignmentModel.fromJson(json));
        }
      }
      return Result.success(assignments);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  static const _enrollmentPageSize = 100;

  /// Lấy hết enrollments (BE mặc định 20/trang, không lọc status)
  Future<List<dynamic>> _allEnrollments() async {
    final items = <dynamic>[];
    final seen = <String>{};
    for (var page = 1; page <= _maxAssignmentPages; page++) {
      final response = await _courseApi.getMyEnrollments(
        page: page,
        pageSize: _enrollmentPageSize,
      );
      final body = response.data['data'];
      final rows = _extractList(body);
      var added = 0;
      for (final row in rows) {
        final id = row is Map ? row['id']?.toString() : null;
        // Dedupe khi BE bỏ qua page và trả lại cùng trang
        if (id != null && !seen.add(id)) continue;
        items.add(row);
        added++;
      }
      final total = body is Map ? body['total'] : null;
      if (rows.isEmpty ||
          added == 0 ||
          (total is num && items.length >= total) ||
          (total is! num && rows.length < _enrollmentPageSize)) {
        break;
      }
    }
    return items;
  }

  static const _assignmentPageSize = 100;
  static const _maxAssignmentPages = 50;

  @override
  Future<ApiResult<List<StudentAssignment>>> getMyAssignments() async {
    try {
      final items = <StudentAssignment>[];
      for (var page = 1; page <= _maxAssignmentPages; page++) {
        final response = await _studentApi.getMyAssignments(
          page: page,
          pageSize: _assignmentPageSize,
        );
        final body = response.data;
        final raw = body is Map ? body['data'] : null;
        final list = raw is List ? raw : const <Object?>[];
        // Bỏ item lỗi format thay vì mất cả danh sách
        items.addAll(
          list.map(StudentAssignment.tryParse).whereType<StudentAssignment>(),
        );
        final total = body is Map ? (body['total'] as num?)?.toInt() : null;
        final done = total != null
            ? page * _assignmentPageSize >= total
            : list.length < _assignmentPageSize;
        if (done || list.isEmpty) return Result.success(items);
      }
      // Chặn vòng lặp vô hạn khi total sai
      return Result.failure(
        const UnknownFailure('Assignment lookup exceeded 50 pages'),
      );
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  // Transform flat course_* fields to nested course object
  Map<String, dynamic> _normalizeEnrollment(Map<String, dynamic> json) {
    final result = Map<String, dynamic>.from(json);
    // If no nested course but has course_* fields, build course object
    if (result['course'] == null && result['course_id'] != null) {
      final instructor = result['instructor'];
      String? instructorName;
      String? instructorAvatar;
      String? instructorId = result['instructor_id']?.toString();
      if (instructor is Map) {
        instructorName = instructor['name'] as String?;
        instructorAvatar =
            (instructor['avatar'] ?? instructor['avatar_url']) as String?;
        instructorId ??= instructor['id']?.toString();
      } else if (result['instructor_name'] is String) {
        instructorName = result['instructor_name'] as String?;
      } else if (result['course_instructor'] is String) {
        instructorName = result['course_instructor'] as String?;
      } else if (result['course_instructor_name'] is String) {
        instructorName = result['course_instructor_name'] as String?;
      }

      result['course'] = {
        'id': result['course_id'],
        'title': result['course_title'],
        'slug': result['course_slug'],
        'thumbnail_url': result['course_thumbnail'],
        'category_name': result['course_category'],
        'instructor_id': instructorId,
        'instructor_name': instructorName,
        'instructor_avatar': instructorAvatar,
      };
    } else if (result['course'] is Map<String, dynamic>) {
      final courseMap = Map<String, dynamic>.from(
        result['course'] as Map<String, dynamic>,
      );
      if (courseMap['instructor'] == null && result['instructor'] != null) {
        courseMap['instructor'] = result['instructor'];
      }
      if (courseMap['instructor_name'] == null &&
          result['instructor_name'] != null) {
        courseMap['instructor_name'] = result['instructor_name'];
      }
      // Normalize existing course (flatten instructor/category)
      result['course'] = _normalizeCourse(courseMap);
    }
    return result;
  }

  @override
  Future<ApiResult<List<EnrollmentModel>>> getActiveEnrollments() async {
    try {
      final list = await _allEnrollments();
      return Result.success(
        list
            .map(
              (e) => EnrollmentModel.fromJson(
                _normalizeEnrollment(e as Map<String, dynamic>),
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<EnrollmentModel?>> getContinueLearning() async {
    final result = await getActiveEnrollments();
    return result.when(
      success: (enrollments) {
        if (enrollments.isEmpty) return const Result.success(null);

        // Ưu tiên local storage
        final lastId = _lastAccessedStorage.getLastEnrollmentId();
        if (lastId != null) {
          final match = enrollments.where((e) => e.id == lastId).firstOrNull;
          if (match != null) return Result.success(match);
        }

        // Fallback: sort by lastAccessedAt từ API
        enrollments.sort((a, b) {
          final aTime = a.lastAccessedAt ?? DateTime(1970);
          final bTime = b.lastAccessedAt ?? DateTime(1970);
          return bTime.compareTo(aTime);
        });
        return Result.success(enrollments.first);
      },
      failure: Result.failure,
    );
  }

  @override
  Future<void> setLastAccessedCourse(String enrollmentId) async {
    await _lastAccessedStorage.setLastAccessed(enrollmentId);
  }

  @override
  Future<ApiResult<EnrollmentModel>> getCourseDetail(
    String enrollmentId,
  ) async {
    try {
      final response = await _courseApi.getEnrollment(enrollmentId);
      final enrollmentJson = response.data['data'] as Map<String, dynamic>;

      // Fetch course detail with sections/lessons if courseId exists
      final courseId = enrollmentJson['course_id'] as String?;
      if (courseId != null) {
        try {
          final courseResponse = await _courseApi.getCourse(courseId);
          final courseJson =
              courseResponse.data['data'] as Map<String, dynamic>?;
          if (courseJson != null) {
            // Normalize course to flatten instructor/category
            enrollmentJson['course'] = _normalizeCourse(courseJson);
          }
        } catch (_) {
          // Course fetch failed, continue with enrollment only
        }
      }

      return Result.success(
        EnrollmentModel.fromJson(_normalizeEnrollment(enrollmentJson)),
      );
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<LessonModel>> getLessonDetail(String lessonId) async {
    try {
      final response = await _courseApi.getLesson(lessonId);
      final data = response.data['data'] as Map<String, dynamic>;
      return Result.success(LessonModel.fromJson(data));
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<LessonCompletionResult>> markLessonComplete(
    String lessonId, {
    List<List<int>>? playedRanges,
    int? durationSeconds,
  }) async {
    try {
      final body = <String, dynamic>{
        'status': 'completed',
        'progress_percentage': 100,
      };
      if (playedRanges != null) body['played_ranges'] = playedRanges;
      if (durationSeconds != null) body['duration_seconds'] = durationSeconds;
      final response = await _courseApi.updateLessonProgress(lessonId, body);
      final data = response.data['data'];
      // Server bỏ qua status client gửi, chỉ tin status trả về
      return Result.success((
        lessonCompleted: data?['status'] == 'completed',
        courseCompleted: data?['course_completed'] == true,
      ));
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<void>> saveLessonPosition(
    String lessonId, {
    required int positionSeconds,
    int? durationSeconds,
  }) async {
    try {
      // Không gửi status: server giữ trạng thái, chỉ cập nhật vị trí
      await _courseApi.updateLessonProgress(lessonId, {
        'position_seconds': positionSeconds,
        'duration_seconds': ?durationSeconds,
      });
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  // Broadcast vì nhiều shell/badge cùng listen repo singleton
  final _notificationMutations = StreamController<void>.broadcast();

  @override
  Stream<void> get notificationMutations => _notificationMutations.stream;

  // Map DioException sang Failure có status (401/403/404) thay vì chuỗi lỗi thô
  Failure _notificationFailure(Object e) {
    if (e is DioException) {
      final mapped = e.error;
      return mapped is Failure ? mapped : DioErrorMapper.map(e);
    }
    return UnknownFailure(e.toString());
  }

  // Bỏ qua item lỗi format để một item hỏng không làm mất cả list
  NotificationModel? _parseNotification(dynamic e) {
    if (e is! Map<String, dynamic>) return null;
    try {
      return NotificationModel.fromJson(e);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<ApiResult<NotificationPage>> getNotifications({int page = 1}) async {
    const pageSize = 20;
    try {
      final response = await _studentApi.getNotifications(
        page: page,
        pageSize: pageSize,
      );
      final data = response.data['data'];
      final list = _extractList(data);
      final items = list
          .map(_parseNotification)
          .whereType<NotificationModel>()
          .toList();
      // Ưu tiên total từ NotificationListResponseDTO, fallback đủ page_size
      final total = data is Map ? (data['total'] as num?)?.toInt() : null;
      final hasMore = total != null
          ? page * pageSize < total
          : items.length >= pageSize;
      final unreadCount = data is Map
          ? (data['unread_count'] as num?)?.toInt()
          : null;
      return Result.success((
        items: items,
        hasMore: hasMore,
        unreadCount: unreadCount,
      ));
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<int>> getUnreadNotificationCount() async {
    try {
      final response = await _studentApi.getUnreadCount();
      // Backend trả data.unread_count
      final count =
          (response.data['data']?['unread_count'] as num?)?.toInt() ?? 0;
      return Result.success(count);
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<void>> markNotificationRead(String id) async {
    try {
      await _studentApi.markRead(id);
      _notificationMutations.add(null);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<void>> markAllNotificationsRead() async {
    try {
      await _studentApi.markAllRead();
      _notificationMutations.add(null);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<void>> deleteNotification(String id) async {
    try {
      await _studentApi.deleteNotification(id);
      _notificationMutations.add(null);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<List<BadgeModel>>> getBadges() async {
    try {
      final response = await _studentApi.getMyAchievements();
      final data = response.data['data'];
      // Backend returns array directly, not nested under 'badges'
      final list = _extractList(data);
      return Result.success(
        list
            .map((e) => BadgeModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<List<CertificateModel>>> getCertificates() async {
    const pageSize = 20;
    // Giới hạn an toàn khi backend trả total sai để không lặp vô hạn
    const maxPages = 50;
    try {
      final certificates = <CertificateModel>[];
      for (var page = 1; page <= maxPages; page++) {
        final response = await _courseApi.getMyCertificates(
          page: page,
          pageSize: pageSize,
        );
        final data = response.data['data'];
        final list = _extractList(data);
        certificates.addAll(
          list.map((e) => CertificateModel.fromJson(e as Map<String, dynamic>)),
        );
        final rawTotal = data is Map ? data['total'] : null;
        final total = rawTotal is num
            ? rawTotal.toInt()
            : int.tryParse(rawTotal?.toString() ?? '');
        final done = total != null
            ? certificates.length >= total
            : list.length < pageSize;
        if (list.isEmpty || done) break;
      }
      return Result.success(certificates);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<StudentStatsModel>> getStats() async {
    try {
      // Get userId from auth to fetch public profile stats
      final userId = await _getCurrentUserId();
      if (userId == null) {
        return const Result.success(StudentStatsModel());
      }
      final response = await _studentApi.getPublicProfile(userId);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data == null) {
        return const Result.success(StudentStatsModel());
      }
      final stats = data['stats'] as Map<String, dynamic>?;
      if (stats == null) {
        return const Result.success(StudentStatsModel());
      }
      return Result.success(StudentStatsModel.fromJson(stats));
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<List<QuizQuestionModel>>> getQuizQuestions(String quizId) =>
      _withQuizSession((_) => _loadQuizQuestions(quizId));

  Future<ApiResult<List<QuizQuestionModel>>> _loadQuizQuestions(
    String quizId,
  ) async {
    final response = await _studentApi.getQuizQuestions(quizId);
    final list = _extractList(response.data['data']);
    return Result.success(
      list
          .map((e) => QuizQuestionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Future<
    ApiResult<
      ({
        String attemptId,
        List<QuizQuestionModel> questions,
        int timeLimitMinutes,
      })
    >
  >
  startQuiz(String quizId) => _withQuizSession((session) async {
    try {
      final response = await _studentApi.startQuiz(quizId);
      final data = response.data['data'] as Map<String, dynamic>;
      final attemptId = data['attempt_id'] as String? ?? '';
      final list = _extractList(data['questions']);
      // Backend bỏ time_limit_minutes khi quiz không giới hạn → 0 = không đếm giờ
      final timeLimitMinutes =
          (data['time_limit_minutes'] as num?)?.toInt() ?? 0;
      // Nhớ lượt dở để mở lại bài thì làm tiếp (best effort)
      await _rememberActiveQuiz(
        session.userId,
        quizId,
        QuizActiveAttempt(
          attemptId: attemptId,
          timeLimitMinutes: timeLimitMinutes,
        ),
      );
      return Result.success((
        attemptId: attemptId,
        questions: list
            .map((e) => QuizQuestionModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        timeLimitMinutes: timeLimitMinutes,
      ));
    } on DioException catch (e) {
      final data = e.response?.data;
      // Ưu tiên code ổn định ERR_QUIZ_MAX_ATTEMPTS; chuỗi cũ cho backend cũ
      if (data is Map &&
          (data['code'] == 'ERR_QUIZ_MAX_ATTEMPTS' ||
              data['error'] == 'max attempts reached')) {
        return const Result.failure(ServerFailure(code: 'QUIZ_MAX_ATTEMPTS'));
      }
      rethrow;
    }
  });

  @override
  Future<ApiResult<QuizSubmitResult>> submitQuiz(
    String quizId,
    String attemptId,
    List<Map<String, dynamic>> answers,
  ) => _withQuizSession((session) async {
    final response = await _studentApi.submitQuiz(quizId, {
      'attempt_id': attemptId,
      'answers': answers,
    });
    await _forgetActiveQuiz(session.userId, quizId);
    return Result.success(
      QuizSubmitResult.fromJson(response.data['data'] as Map<String, dynamic>),
    );
  }, preserveSuccessfulResult: true);

  @override
  Future<ApiResult<List<QuizReviewItemModel>>> getQuizAttemptReview(
    String quizId,
    String attemptId,
    List<QuizQuestionModel> questions,
  ) => _withQuizSession(
    (_) => _loadQuizAttemptReview(quizId, attemptId, questions),
  );

  Future<ApiResult<List<QuizReviewItemModel>>> _loadQuizAttemptReview(
    String quizId,
    String attemptId,
    List<QuizQuestionModel> questions,
  ) async {
    final response = await _studentApi.getAttemptDetail(quizId, attemptId);
    final data = response.data['data'] as Map<String, dynamic>?;
    if (data == null) {
      return const Result.failure(
        ServerFailure(message: 'Không tìm thấy chi tiết bài làm'),
      );
    }
    final rawAnswers = _extractList(data['answers']);
    // answers_hidden: correct_answer_ids/is_correct/points_earned đều null
    final answersHidden = data['answers_hidden'] == true;

    // Index answers by question_id for fast lookup
    final answerMap = <String, Map<String, dynamic>>{};
    for (final a in rawAnswers) {
      if (a is Map<String, dynamic>) {
        final qId = a['question_id'] as String? ?? '';
        if (qId.isNotEmpty) {
          answerMap[qId] = a;
        }
      }
    }

    final reviewItems = <QuizReviewItemModel>[];
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final a = answerMap[q.id];

      final selectedIds =
          (a?['selected_answer_ids'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      final correctIds =
          (a?['correct_answer_ids'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [];
      final isCorrect = a?['is_correct'] == true;
      final isSkipped = selectedIds.isEmpty;
      final pointsEarned = (a?['points_earned'] as num?)?.toDouble() ?? 0.0;
      final explanation = a?['explanation'] as String? ?? q.explanation;

      reviewItems.add(
        QuizReviewItemModel(
          index: i + 1,
          questionId: q.id,
          questionText: q.question,
          answers: q.answers,
          selectedAnswerIds: selectedIds,
          correctAnswerIds: correctIds,
          isCorrect: isCorrect,
          isSkipped: isSkipped,
          pointsEarned: pointsEarned,
          explanation: answersHidden ? null : explanation,
          answersHidden: answersHidden,
        ),
      );
    }

    return Result.success(reviewItems);
  }

  @override
  Future<ApiResult<List<QuizReviewItemModel>>> getQuizReviewDetails(
    String quizId, {
    String? attemptId,
  }) => _withQuizSession((session) async {
    var targetAttemptId = attemptId ?? '';

    // 1. Nếu không có attemptId, fetch attempts từ server để tìm attempt gần nhất
    if (targetAttemptId.isEmpty) {
      final attemptsResponse = await _studentApi.getMyAttempts(quizId);
      // Server trả created_at DESC → sort lại theo completed_at, lấy lượt đã nộp mới nhất
      final progress = QuizProgress.fromAttempts(
        quizId,
        _extractList(attemptsResponse.data['data']),
        isVerified: true,
      );
      final latest = progress.attempts.firstOrNull;
      if (latest == null) {
        return const Result.failure(
          ServerFailure(message: 'Chưa có lịch sử làm bài kiểm tra này'),
        );
      }
      targetAttemptId = latest.id;
    }

    if (targetAttemptId.isEmpty) {
      return const Result.failure(
        ServerFailure(message: 'Không tìm thấy lượt làm bài'),
      );
    }

    // 2. Tải danh sách câu hỏi để có options và đáp án gốc
    if (session != await _quizSession()) {
      return const Result.failure(UnauthorizedFailure());
    }
    final questionsResult = await _loadQuizQuestions(quizId);
    List<QuizQuestionModel> questions = const [];
    if (questionsResult case Success(value: final qList)) {
      questions = qList;
    } else {
      return const Result.failure(
        ServerFailure(message: 'Không thể tải danh sách câu hỏi'),
      );
    }

    if (session != await _quizSession()) {
      return const Result.failure(UnauthorizedFailure());
    }
    // 3. Tải chi tiết attempt và map sang review items
    return await _loadQuizAttemptReview(quizId, targetAttemptId, questions);
  });

  @override
  Future<ApiResult<List<QuizModel>>> getQuizzesByLesson(String lessonId) =>
      _withQuizSession((_) async {
        final response = await _studentApi.getQuizzesByLesson(lessonId);
        final list = _extractList(response.data['data']);
        return Result.success(
          list
              .map((e) => QuizModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      });

  @override
  Future<ApiResult<List<CourseModel>>> searchCourses(String query) async {
    try {
      final response = await _studentApi.searchCourses(query: query);
      final list = _extractList(response.data['data']);
      return Result.success(
        list
            .map(
              (e) => CourseModel.fromJson(
                _normalizeCourse(e as Map<String, dynamic>),
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<List<CourseModel>>> getAllCourses({int page = 1}) async {
    try {
      final response = await _courseApi.getCourses(page: page);
      final list = _extractList(response.data['data']);
      return Result.success(
        list
            .map(
              (e) => CourseModel.fromJson(
                _normalizeCourse(e as Map<String, dynamic>),
              ),
            )
            .toList(),
      );
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<CourseModel>> getCourseById(String courseId) async {
    try {
      final response = await _courseApi.getCourse(courseId);
      final data = response.data['data'] as Map<String, dynamic>;
      return Result.success(CourseModel.fromJson(_normalizeCourse(data)));
    } catch (e) {
      return Result.failure(_notificationFailure(e));
    }
  }

  @override
  Future<ApiResult<List<ContributionModel>>> getContributions(
    String userId,
  ) async {
    try {
      final response = await _studentApi.getPublicProfile(userId);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data == null) return const Result.success([]);

      final activityList = data['activity'] as List<dynamic>? ?? [];
      final contributions = activityList
          .map((e) => ContributionModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success(contributions);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<String?>> getCourseIdFromClass(String classId) async {
    try {
      final response = await _studentApi.getClass(classId);
      final courseId = response.data['data']?['course_id'] as String?;
      return Result.success(courseId);
    } catch (e) {
      return Result.failure(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<ApiResult<QuizProgress>> getQuizProgress(String quizId) =>
      _withQuizSession((session) async {
        final request = Object();
        _quizProgressRequests[quizId] = request;
        try {
          final response = await _studentApi.getMyAttempts(quizId);
          final attempts = _extractList(response.data['data']);
          if (attempts.any(
            (row) =>
                row is Map &&
                row['user_id'] != null &&
                row['user_id'] != session.userId,
          )) {
            return const Result.failure(UnauthorizedFailure());
          }
          final progress = QuizProgress.fromAttempts(
            quizId,
            attempts,
            isVerified: true,
          );
          if (session != await _quizSession()) {
            return const Result.failure(UnauthorizedFailure());
          }
          if (identical(_quizProgressRequests[quizId], request)) {
            try {
              await _quizResultStorage.saveProgress(session.userId, progress);
            } catch (_) {
              // Cache lỗi vẫn dùng kết quả server.
            }
          }
          return Result.success(progress);
        } finally {
          if (identical(_quizProgressRequests[quizId], request)) {
            _quizProgressRequests.remove(quizId);
          }
        }
      });

  @override
  Future<QuizProgress?> getCachedQuizProgress(String quizId) async {
    try {
      final session = await _quizSession(requireToken: true);
      if (session == null) return null;
      final progress = await _quizResultStorage.getProgress(
        session.userId,
        quizId,
      );
      return session == await _quizSession() ? progress : null;
    } catch (_) {
      return null;
    }
  }

  Future<({String userId, String? role, String? profile})?> _quizSession({
    bool requireToken = false,
  }) async {
    final storage = _quizAuthStorage;
    if (requireToken && storage != null && !await storage.hasToken()) {
      return null;
    }
    final userId = await _getCurrentUserId();
    if (userId == null || userId.isEmpty) return null;
    final role = await _authRepository.getSavedRole();
    final profile = await _authRepository.getSavedProfile();
    // Identity theo user + role/profile, không dùng refresh token.
    return (
      userId: userId,
      role: role == null
          ? null
          : '${role.id}:${role.type}:${role.organizationId}',
      profile: profile == null
          ? null
          : '${profile.id}:${profile.organizationId}',
    );
  }

  @override
  Future<ApiResult<QuizResumeData?>> resumeQuiz(
    String quizId,
  ) => _withQuizSession((session) async {
    final QuizActiveAttempt? active;
    try {
      active = await _quizResultStorage.getActiveAttempt(
        session.userId,
        quizId,
      );
    } catch (_) {
      return const Result.success(null);
    }
    if (active == null) return const Result.success(null);

    final QuizAttemptDraft? draft;
    try {
      final response = await _studentApi.getAttemptProgress(active.attemptId);
      final body = response.data;
      draft = QuizAttemptDraft.tryParse(body is Map ? body['data'] : null);
    } on DioException catch (e) {
      final mapped = e.error is Failure
          ? e.error! as Failure
          : DioErrorMapper.map(e);
      if (mapped is ServerFailure &&
          (mapped.statusCode == 403 || mapped.statusCode == 404)) {
        // Lượt không còn dùng được → bỏ, để caller bắt đầu lượt mới
        await _forgetActiveQuiz(session.userId, quizId);
        if (mapped.code == quizLockedByContestCode) {
          return Result.failure(mapped);
        }
        return const Result.success(null);
      }
      return Result.failure(mapped);
    }
    // Thiếu started_at → không tính được giờ còn lại, coi như không làm tiếp
    if (draft == null ||
        draft.isCompleted ||
        draft.startedAt == null ||
        draft.attemptId != active.attemptId) {
      await _forgetActiveQuiz(session.userId, quizId);
      return const Result.success(null);
    }

    final questions = await _loadQuizQuestions(quizId);
    return switch (questions) {
      Success(value: final list) => Result.success(
        QuizResumeData(
          attemptId: active.attemptId,
          questions: list,
          timeLimitMinutes: active.timeLimitMinutes,
          savedAnswers: draft.savedAnswers,
          startedAt: draft.startedAt,
        ),
      ),
      FailureResult(:final error) => Result.failure(error),
    };
  });

  @override
  Future<ApiResult<void>> saveQuizAnswer(
    String attemptId,
    QuizSavedAnswer answer,
  ) => _withQuizSession((_) async {
    await _studentApi.saveAttemptAnswer(attemptId, answer.toJson());
    return const Result.success(null);
  });

  @override
  Future<void> forgetActiveQuiz(String quizId) async {
    final session = await _quizSession();
    if (session == null) return;
    await _forgetActiveQuiz(session.userId, quizId);
  }

  Future<void> _rememberActiveQuiz(
    String userId,
    String quizId,
    QuizActiveAttempt attempt,
  ) async {
    try {
      await _quizResultStorage.saveActiveAttempt(userId, quizId, attempt);
    } catch (_) {
      // Không lưu được thì chỉ mất khả năng làm tiếp
    }
  }

  Future<void> _forgetActiveQuiz(String userId, String quizId) async {
    try {
      await _quizResultStorage.clearActiveAttempt(userId, quizId);
    } catch (_) {
      // Bản nhớ cũ sẽ bị loại ở lần resume sau (progress đã nộp / 404)
    }
  }

  Future<ApiResult<T>> _withQuizSession<T>(
    Future<ApiResult<T>> Function(
      ({String userId, String? role, String? profile}),
    )
    load, {
    bool preserveSuccessfulResult = false,
  }) async {
    try {
      final session = await _quizSession(requireToken: true);
      // Type rõ T để caller so sánh/when đúng kiểu ApiResult<T>
      if (session == null) {
        return Result<T, Failure>.failure(const UnauthorizedFailure());
      }
      final result = await load(session).onError<DioException>((error, _) {
        final mapped = error.error;
        return Result<T, Failure>.failure(
          mapped is Failure ? mapped : DioErrorMapper.map(error),
        );
      });
      // Server nhận submit: giữ receipt để user không nộp lại.
      if (preserveSuccessfulResult && result is Success<T, Failure>) {
        return result;
      }
      if (session != await _quizSession()) {
        return Result<T, Failure>.failure(const UnauthorizedFailure());
      }
      return result;
    } catch (_) {
      return Result<T, Failure>.failure(const UnknownFailure());
    }
  }

  // === Family Link (Student side) ===

  @override
  Future<ApiResult<List<ParentLinkRequestModel>>>
  getIncomingLinkRequests() async {
    try {
      final response = await _studentApi.getIncomingLinkRequests();
      final list = _extractList(_familyLinkData(response.data));
      return Result.success(
        list
            .map(
              (e) => ParentLinkRequestModel.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      );
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<void>> respondLinkRequest(
    String id, {
    required bool accept,
  }) async {
    try {
      // Backend validate `action` oneof=accept|reject
      await _studentApi.respondLinkRequest(id, {
        'action': accept ? 'accept' : 'reject',
      });
      return const Result.success(null);
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<List<LinkedParentModel>>> getLinkedParents() async {
    try {
      final response = await _studentApi.getLinkedParents();
      final list = _extractList(_familyLinkData(response.data));
      return Result.success(
        list
            .map((e) => LinkedParentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<void>> unlinkParent(String id) async {
    try {
      await _studentApi.unlinkParent(id);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<LinkedParentModel>> updateParentPermissions(
    String parentId, {
    bool? canViewProgress,
    bool? canViewGrades,
    bool? canViewAttendance,
  }) async {
    try {
      final response = await _studentApi.updateParentPermissions(parentId, {
        'can_view_progress': ?canViewProgress,
        'can_view_grades': ?canViewGrades,
        'can_view_attendance': ?canViewAttendance,
      });
      final data = _familyLinkData(response.data);
      if (data is! Map<String, dynamic>) {
        return const Result.failure(UnknownFailure());
      }
      return Result.success(LinkedParentModel.fromJson(data));
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  // Envelope {"message","data"}; data null khi list rỗng
  dynamic _familyLinkData(dynamic body) => body is Map ? body['data'] : body;
}
