import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';

/// Lựa chọn trong ô chọn đối tượng (buổi live / bài kiểm tra / khoá / bài học).
class TeacherStatsOption {
  const TeacherStatsOption(this.id, this.title);
  final String id;
  final String title;
}

num _num(dynamic v) => num.tryParse('${v ?? ''}') ?? 0;

/// Buổi live của GV — GET /livestream (BE tự giới hạn theo người gọi).
Future<List<TeacherStatsOption>> teacherStatsLiveSessions(
  TeacherApi api,
) async {
  final rows = await teacherAllPages(api, '/livestream', 'data');
  return [
    for (final r in rows)
      if ('${r['id'] ?? ''}'.isNotEmpty)
        TeacherStatsOption('${r['id']}', '${r['title'] ?? ''}'),
  ];
}

/// Số liệu một buổi live.
class TeacherLiveStats {
  const TeacherLiveStats({
    required this.totalViewers,
    required this.peakViewers,
    required this.avgWatchSecs,
    required this.totalMessages,
    required this.totalJoined,
    required this.activeCount,
  });
  final int totalViewers;
  final int peakViewers;
  final int avgWatchSecs;
  final int totalMessages;
  final int totalJoined;
  final int activeCount;
  bool get isEmpty => totalViewers == 0 && totalJoined == 0;
}

/// GET /analytics/livestream/:id + /analytics/participants/:id.
Future<TeacherLiveStats> teacherLiveStats(TeacherApi api, String id) async {
  final r = await Future.wait([
    api.get('/analytics/livestream/$id'),
    api.get('/analytics/participants/$id'),
  ]);
  final a = teacherPayload(r[0]);
  final p = teacherPayload(r[1]);
  return TeacherLiveStats(
    totalViewers: _num(a['total_viewers']).toInt(),
    peakViewers: _num(a['peak_viewers']).toInt(),
    avgWatchSecs: _num(a['avg_watch_time_secs']).toInt(),
    totalMessages: _num(a['total_messages']).toInt(),
    totalJoined: _num(p['total_joined']).toInt(),
    activeCount: _num(p['active_count']).toInt(),
  );
}

/// Bài kiểm tra GV tạo — GET /me/quizzes.
Future<List<TeacherStatsOption>> teacherStatsQuizzes(TeacherApi api) async {
  // BE /me/quizzes chỉ nhận page_size ≤ 50
  final rows = await teacherAllPages(api, '/me/quizzes', 'data', pageSize: 50);
  return [
    for (final r in rows)
      if ('${r['id'] ?? ''}'.isNotEmpty)
        TeacherStatsOption('${r['id']}', '${r['title'] ?? ''}'),
  ];
}

/// Thống kê một câu (BE không có phân bố lựa chọn).
class TeacherQuestionStat {
  const TeacherQuestionStat({
    required this.index,
    required this.content,
    required this.attempts,
    required this.wrongRate,
    required this.firstTryCorrectRate,
  });

  /// Thứ tự câu trong bài (1-based).
  final int index;
  final String content;
  final int attempts;

  /// 0..1
  final double wrongRate;
  final double firstTryCorrectRate;
}

class TeacherQuizStats {
  const TeacherQuizStats({
    required this.title,
    required this.totalAttempts,
    required this.averageScore,
    required this.passRate,
    required this.questions,
    this.maxScore,
  });
  final String title;
  final int totalAttempts;
  final num averageScore;

  /// Tổng điểm bài (lấy từ lượt làm); null khi không có.
  final num? maxScore;

  /// 0..100 (BE trả phần trăm).
  final num passRate;
  final List<TeacherQuestionStat> questions;

  /// Câu sai nhiều nhất trước; bỏ câu chưa ai làm.
  List<TeacherQuestionStat> get mostWrong =>
      questions.where((q) => q.attempts > 0 && q.wrongRate > 0).toList()
        ..sort((a, b) => b.wrongRate.compareTo(a.wrongRate));
}

/// GET /quizzes/:id/statistics + /quizzes/:id/question-stats.
Future<TeacherQuizStats> teacherQuizStats(TeacherApi api, String id) async {
  final r = await Future.wait([
    api.get('/quizzes/$id/statistics'),
    api.get('/quizzes/$id/question-stats'),
  ]);
  final s = teacherPayload(r[0]);
  final items = teacherList(r[1], keys: const ['items']);
  // average_score là điểm thô → cần tổng điểm để hiện "x/y"; lỗi thì bỏ qua
  num? maxScore;
  try {
    final attempts = teacherList(
      await api.get('/quizzes/$id/results'),
      keys: const ['attempts'],
    );
    final total = attempts
        .map((a) => num.tryParse('${a['total_points'] ?? ''}'))
        .firstWhere((v) => v != null && v > 0, orElse: () => null);
    maxScore = total;
  } catch (_) {}
  return TeacherQuizStats(
    maxScore: maxScore,
    title: '${s['title'] ?? ''}',
    totalAttempts: _num(s['total_attempts']).toInt(),
    averageScore: _num(s['average_score']),
    passRate: _num(s['pass_rate']),
    questions: [
      for (var i = 0; i < items.length; i++)
        TeacherQuestionStat(
          index: i + 1,
          content: '${items[i]['content'] ?? ''}',
          attempts: _num(items[i]['attempts']).toInt(),
          wrongRate: _num(items[i]['wrong_rate']).toDouble(),
          firstTryCorrectRate: _num(
            items[i]['first_try_correct_rate'],
          ).toDouble(),
        ),
    ],
  );
}

/// Khoá của GV — GET /courses/mine.
Future<List<TeacherStatsOption>> teacherStatsCourses(TeacherApi api) async {
  final rows = teacherList(
    await api.get('/courses/mine', query: {'page_size': 100}),
    keys: const ['courses'],
  );
  return [
    for (final r in rows)
      if ('${r['id'] ?? ''}'.isNotEmpty)
        TeacherStatsOption('${r['id']}', '${r['title'] ?? ''}'),
  ];
}

/// Bài học của khoá (gộp mọi chương) — GET /courses/:id/sections/.
Future<List<TeacherStatsOption>> teacherStatsLessons(
  TeacherApi api,
  String courseId,
) async {
  final sections = teacherList(
    await api.get('/courses/$courseId/sections/'),
    keys: const ['sections'],
  );
  return [
    for (final s in sections)
      for (final l in teacherList(s['lessons']))
        if ('${l['id'] ?? ''}'.isNotEmpty)
          TeacherStatsOption('${l['id']}', '${l['title'] ?? ''}'),
  ];
}

class TeacherRewindBucket {
  const TeacherRewindBucket(this.from, this.to, this.count);
  final int from;
  final int to;
  final int count;
}

class TeacherRewindHeatmap {
  const TeacherRewindHeatmap(this.durationSeconds, this.buckets);
  final int durationSeconds;
  final List<TeacherRewindBucket> buckets;
  int get maxCount => buckets.fold(0, (m, b) => b.count > m ? b.count : m);

  /// Đoạn bị tua lại nhiều nhất; null khi chưa có lượt tua.
  TeacherRewindBucket? get hottest {
    if (maxCount == 0) return null;
    return buckets.firstWhere((b) => b.count == maxCount);
  }
}

/// GET /teacher/courses/:courseId/rewind-heatmap?lesson_id=
Future<TeacherRewindHeatmap> teacherRewindHeatmap(
  TeacherApi api,
  String courseId,
  String lessonId,
) async {
  final d = teacherPayload(
    await api.get(
      '/teacher/courses/$courseId/rewind-heatmap',
      query: {'lesson_id': lessonId},
    ),
  );
  return TeacherRewindHeatmap(_num(d['duration_seconds']).toInt(), [
    for (final b in teacherList(d['buckets']))
      TeacherRewindBucket(
        _num(b['from_seconds']).toInt(),
        _num(b['to_seconds']).toInt(),
        _num(b['rewind_count']).toInt(),
      ),
  ]);
}
