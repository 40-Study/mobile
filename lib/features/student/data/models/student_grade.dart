import 'package:equatable/equatable.dart';

class StudentGrade extends Equatable {
  const StudentGrade({
    required this.id,
    required this.classId,
    required this.title,
    required this.score,
    required this.maxScore,
    this.className,
    this.feedback,
    this.gradedByName,
    this.gradedAt,
  });

  final String id;
  final String classId;
  final String title;
  final double score;
  final double maxScore;
  final String? className;
  final String? feedback;
  final String? gradedByName;
  final DateTime? gradedAt;

  static StudentGrade? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final classId = _text(raw['class_id']);
    final title = _text(raw['title']);
    // Decimal Go có thể serialize thành string hoặc number.
    final score = double.tryParse('${raw['score']}');
    final maxScore = double.tryParse('${raw['max_score']}');
    if (id == null ||
        classId == null ||
        title == null ||
        score == null ||
        maxScore == null ||
        !score.isFinite ||
        !maxScore.isFinite ||
        maxScore <= 0 ||
        score < 0 ||
        score > maxScore) {
      return null;
    }
    return StudentGrade(
      id: id,
      classId: classId,
      title: title,
      score: score,
      maxScore: maxScore,
      className: _text(raw['class_name']),
      feedback: _text(raw['feedback']),
      gradedByName: _text(raw['graded_by_name']),
      gradedAt: DateTime.tryParse('${raw['graded_at']}'),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    id,
    classId,
    title,
    score,
    maxScore,
    className,
    feedback,
    gradedByName,
    gradedAt,
  ];
}
