import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/course_model.dart';

void main() {
  group('LessonProgressModel', () {
    test('should read watched_pct from lesson detail response', () {
      final progress = LessonProgressModel.fromJson({
        'status': 'in_progress',
        'watched_pct': 42.5,
        'last_position_seconds': 120,
      });
      expect(progress.progressPercentage, 42.5);
      expect(progress.status, 'in_progress');
    });

    test('should prefer progress_percentage when both exist', () {
      final progress = LessonProgressModel.fromJson({
        'progress_percentage': '80',
        'watched_pct': 10,
      });
      expect(progress.progressPercentage, 80);
    });

    test('should default to 0 when no progress field', () {
      expect(LessonProgressModel.fromJson({}).progressPercentage, 0);
    });
  });

  group('LessonContentModel', () {
    test('should not crash when backend omits title', () {
      final content = LessonContentModel.fromJson({
        'id': 'c1',
        'type': 'article',
        'article_body': '<p>Xin chào</p>',
      });
      expect(content.title, '');
      expect(content.articleBody, '<p>Xin chào</p>');
    });
  });
}
