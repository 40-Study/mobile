import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';
import 'package:study/features/student/data/models/recommended_course_item.dart';

/// Heuristic ranking dựa trên khóa học thật và lịch sử tìm kiếm.
class SearchRecommendationEngine {
  const SearchRecommendationEngine();

  /// Tính toán và sắp xếp danh sách khóa học đề xuất cá nhân hóa
  List<RecommendedCourseItem> generateRecommendations({
    required List<CourseModel> allCourses,
    required List<EnrollmentModel> activeEnrollments,
    required List<String> recentSearches,
    int limit = 5,
  }) {
    final candidateCourses = allCourses;

    final enrolledCourseIds = activeEnrollments
        .map((e) => e.courseId ?? e.course?.id)
        .whereType<String>()
        .toSet();

    final activeCategories = activeEnrollments
        .map((e) => e.course?.categoryName?.toLowerCase().trim())
        .whereType<String>()
        .where((c) => c.isNotEmpty)
        .toSet();

    final activeTitles = activeEnrollments
        .map((e) => e.course?.title.toLowerCase().trim())
        .whereType<String>()
        .toList();

    final normalizedSearches = recentSearches
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toList();

    final scoredItems = <RecommendedCourseItem>[];

    for (final course in candidateCourses) {
      final isEnrolled = enrolledCourseIds.contains(course.id);
      final courseTitleLower = course.title.toLowerCase();
      final courseCatLower = (course.categoryName ?? '').toLowerCase();
      final courseInstructorLower = (course.instructorName ?? '').toLowerCase();

      // 1. Learning Track Factor (w1 = 0.35)
      var sLearning = 0.0;
      String? learningReason;
      if (activeCategories.contains(courseCatLower)) {
        sLearning = 1.0;
        learningReason = 'learningTrack';
      } else {
        for (final title in activeTitles) {
          if (_hasCommonKeywords(title, courseTitleLower)) {
            sLearning = 0.8;
            learningReason = 'learningTrack';
            break;
          }
        }
      }

      // 2. Search History Factor (w2 = 0.25)
      var sSearch = 0.0;
      String? searchReason;
      for (final query in normalizedSearches) {
        if (courseTitleLower.contains(query) ||
            courseCatLower.contains(query) ||
            courseInstructorLower.contains(query)) {
          sSearch = 1.0;
          searchReason = 'searchHistory';
          break;
        }
      }

      // 3. Quality & Social Proof Factor (w3 = 0.25)
      final rating = course.averageRating;
      final students = course.totalStudents;
      final ratingScore = (rating / 5.0).clamp(0.0, 1.0) * 0.6;
      final studentsScore = (students / 500.0).clamp(0.0, 1.0) * 0.4;
      final sQuality = ratingScore + studentsScore;
      const qualityReason = 'topRated';

      // 4. Trend & Community Momentum (w4 = 0.15)
      final sTrend = (students >= 200 || rating >= 4.8) ? 1.0 : 0.6;
      const trendReason = 'discovery';

      // Weighted Total Score
      var totalScore =
          (0.35 * sLearning) +
          (0.25 * sSearch) +
          (0.25 * sQuality) +
          (0.15 * sTrend);

      if (isEnrolled) {
        totalScore -=
            2.0; // Phạt nặng khóa học đã sở hữu để ưu tiên khám phá mới
      }

      // Xác định MatchType và Lý do đề xuất tiêu biểu nhất
      final RecommendationMatchType matchType;
      final String reason;

      if (sSearch >= 0.9 && searchReason != null) {
        matchType = RecommendationMatchType.searchHistory;
        reason = searchReason;
      } else if (sLearning >= 0.8 && learningReason != null) {
        matchType = RecommendationMatchType.learningTrack;
        reason = learningReason;
      } else if (rating >= 4.8) {
        matchType = RecommendationMatchType.topRated;
        reason = qualityReason;
      } else {
        matchType = RecommendationMatchType.trending;
        reason = trendReason;
      }

      scoredItems.add(
        RecommendedCourseItem(
          course: course,
          reason: reason,
          score: totalScore,
          matchType: matchType,
        ),
      );
    }

    // Lọc các khóa học chưa đăng ký (score > 0)
    var results = scoredItems.where((item) => item.score > 0).toList();
    if (results.isEmpty) {
      results = scoredItems;
    }

    // Sắp xếp giảm dần theo điểm
    results.sort((a, b) => b.score.compareTo(a.score));

    return results.take(limit).toList();
  }

  bool _hasCommonKeywords(String textA, String textB) {
    final wordsA = textA
        .split(RegExp(r'\s+'))
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.length > 3)
        .toSet();
    final wordsB = textB
        .split(RegExp(r'\s+'))
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.length > 3)
        .toSet();
    return wordsA.intersection(wordsB).isNotEmpty;
  }
}
