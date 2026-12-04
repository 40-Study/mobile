import 'package:equatable/equatable.dart';

/// Mode attempt theo backend (`quiz_attempts.mode`).
enum QuizAttemptMode {
  official,
  practice,
  contest,
  unknown;

  static QuizAttemptMode parse(Object? raw) {
    // Cột NOT NULL default 'official' → thiếu field coi như official
    if (raw == null || raw == '') return QuizAttemptMode.official;
    return switch (raw.toString()) {
      'official' => QuizAttemptMode.official,
      'practice' => QuizAttemptMode.practice,
      'contest' => QuizAttemptMode.contest,
      _ => QuizAttemptMode.unknown,
    };
  }
}

/// Một lượt làm đã nộp (`GET /quizzes/:id/attempts`).
class QuizAttemptSummary extends Equatable {
  const QuizAttemptSummary({
    required this.id,
    required this.mode,
    required this.percentage,
    required this.isPassed,
    required this.completedAt,
    this.timeSpentSeconds = 0,
  });

  final String id;
  final QuizAttemptMode mode;
  final double percentage;
  final bool isPassed;
  final DateTime completedAt;
  final int timeSpentSeconds;

  /// Chỉ lượt official đạt mới chốt hoàn thành (khớp `completeLessonOnPass` backend).
  bool get countsTowardCompletion =>
      mode == QuizAttemptMode.official && isPassed;

  /// Trả null nếu attempt chưa nộp hoặc thiếu id.
  static QuizAttemptSummary? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id']?.toString() ?? '';
    final completedAt =
        DateTime.tryParse(raw['completed_at']?.toString() ?? '');
    if (id.isEmpty || completedAt == null) return null;
    return QuizAttemptSummary(
      id: id,
      mode: QuizAttemptMode.parse(raw['mode']),
      percentage: _toDouble(raw['percentage']),
      isPassed: raw['is_passed'] == true,
      completedAt: completedAt,
      timeSpentSeconds: (raw['time_spent_seconds'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'percentage': percentage,
        'is_passed': isPassed,
        'completed_at': completedAt.toIso8601String(),
        'time_spent_seconds': timeSpentSeconds,
      };

  static double _toDouble(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }

  @override
  List<Object?> get props =>
      [id, mode, percentage, isPassed, completedAt, timeSpentSeconds];
}

/// Trạng thái quiz của user hiện tại.
/// [isVerified] = true chỉ khi vừa lấy từ server; bản cache luôn false.
class QuizProgress extends Equatable {
  QuizProgress({
    required this.quizId,
    required List<QuizAttemptSummary> attempts,
    required this.isVerified,
  }) : attempts = List<QuizAttemptSummary>.unmodifiable(
          List<QuizAttemptSummary>.of(attempts)
            ..sort((a, b) => b.completedAt.compareTo(a.completedAt)),
        );

  /// Parse list attempt từ server; bỏ attempt chưa nộp.
  factory QuizProgress.fromAttempts(
    String quizId,
    List<dynamic> raw, {
    required bool isVerified,
  }) {
    return QuizProgress(
      quizId: quizId,
      attempts: raw
          .map(QuizAttemptSummary.tryParse)
          .whereType<QuizAttemptSummary>()
          .toList(),
      isVerified: isVerified,
    );
  }

  final String quizId;

  /// Attempt đã nộp, mới nhất trước.
  final List<QuizAttemptSummary> attempts;
  final bool isVerified;

  bool get hasSubmitted => attempts.isNotEmpty;

  bool get _hasPassedOfficial => attempts.any((a) => a.countsTowardCompletion);

  /// Hoàn thành chỉ tính từ dữ liệu server đã xác thực.
  bool get isCompleted => isVerified && _hasPassedOfficial;

  /// Attempt để hiển thị điểm: ưu tiên lượt official đạt mới nhất.
  QuizAttemptSummary? get displayAttempt {
    for (final a in attempts) {
      if (a.countsTowardCompletion) return a;
    }
    return attempts.isEmpty ? null : attempts.first;
  }

  QuizProgress asUnverified() =>
      QuizProgress(quizId: quizId, attempts: attempts, isVerified: false);

  @override
  List<Object?> get props => [quizId, attempts, isVerified];
}
