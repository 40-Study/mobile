import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/models/quiz_progress.dart';

/// Một lượt làm quiz trong GET /me/quiz-history (dto.QuizHistoryItemDTO).
final class QuizHistoryItem extends Equatable {
  const QuizHistoryItem({
    required this.id,
    required this.quizId,
    required this.mode,
    required this.quizTitle,
    required this.startedAt,
    this.completedAt,
    this.percentage,
    this.isPassed,
    this.timeSpentSeconds,
    this.lessonTitle,
    this.courseTitle,
  });

  final String id;
  final String quizId;
  final QuizAttemptMode mode;
  final String quizTitle;
  final DateTime startedAt;

  /// null = lượt chưa nộp (đang làm).
  final DateTime? completedAt;
  final double? percentage;
  final bool? isPassed;
  final int? timeSpentSeconds;
  final String? lessonTitle;

  /// Vắng khi quiz độc lập hoặc khoá đã xoá.
  final String? courseTitle;

  bool get isInProgress => completedAt == null;

  /// Mốc để xếp nhóm tháng và hiện giờ: giờ nộp, chưa nộp thì giờ bắt đầu.
  DateTime get shownAt => (completedAt ?? startedAt).toLocal();

  /// Trả null nếu thiếu id/quiz_id/started_at.
  static QuizHistoryItem? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _string(raw['id']);
    final quizId = _string(raw['quiz_id']);
    final startedAt = DateTime.tryParse(_string(raw['started_at']) ?? '');
    if (id == null || quizId == null || startedAt == null) return null;
    final spent = raw['time_spent_seconds'];
    return QuizHistoryItem(
      id: id,
      quizId: quizId,
      mode: QuizAttemptMode.parse(raw['mode']),
      quizTitle: _string(raw['quiz_title']) ?? '',
      startedAt: startedAt,
      completedAt: DateTime.tryParse(_string(raw['completed_at']) ?? ''),
      percentage: _decimal(raw['percentage']),
      isPassed: raw['is_passed'] is bool ? raw['is_passed'] as bool : null,
      timeSpentSeconds: spent is num ? spent.toInt() : null,
      lessonTitle: _string(raw['lesson_title']),
      courseTitle: _string(raw['course_title']),
    );
  }

  static String? _string(Object? v) {
    final s = v?.toString().trim();
    return s == null || s.isEmpty ? null : s;
  }

  // decimal.Decimal của Go ra JSON dạng chuỗi ("85.5"), có nơi ra số
  static double? _decimal(Object? v) => switch (v) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  @override
  List<Object?> get props => [
    id,
    quizId,
    mode,
    quizTitle,
    startedAt,
    completedAt,
    percentage,
    isPassed,
    timeSpentSeconds,
    lessonTitle,
    courseTitle,
  ];
}

/// Một trang lịch sử; [total] là tổng số lượt server đếm được.
final class QuizHistoryPage extends Equatable {
  const QuizHistoryPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<QuizHistoryItem> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  @override
  List<Object?> get props => [items, total, page, pageSize];
}

/// Lịch sử làm quiz của chính người gọi (mới nhất trước, không gồm lượt thi
/// cuộc thi). Backend kẹp page_size tối đa 100.
class QuizHistoryRepository {
  QuizHistoryRepository(this._dio);

  static const defaultPageSize = 20;

  final Dio _dio;

  Future<ApiResult<QuizHistoryPage>> fetch({
    int page = 1,
    int pageSize = defaultPageSize,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        '/api/me/quiz-history',
        queryParameters: {'page': page, 'page_size': pageSize},
      );
      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        return const Result.failure(UnknownFailure());
      }
      final items = <QuizHistoryItem>[
        for (final raw in body['data'] as List) ?QuizHistoryItem.tryParse(raw),
      ];
      final total = body['total'];
      return Result.success(
        QuizHistoryPage(
          items: items,
          total: total is num ? total.toInt() : items.length,
          page: page,
          pageSize: pageSize,
        ),
      );
    } on DioException catch (error) {
      final mapped = error.error;
      return Result.failure(
        mapped is Failure ? mapped : DioErrorMapper.map(error),
      );
    }
  }
}
