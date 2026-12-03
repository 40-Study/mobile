import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/student/presentation/learning/widgets/lesson_video_player.dart';

void main() {
  group('formatVideoClock', () {
    test('should format mm:ss and h:mm:ss', () {
      expect(
        formatVideoClock(const Duration(minutes: 6, seconds: 12)),
        '06:12',
      );
      expect(
        formatVideoClock(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });

  group('LessonProgressModel', () {
    test('should read last_position_seconds from lesson summary', () {
      // Shape LessonProgressSummaryDTO (GET /lessons/:id, curriculum)
      final progress = LessonProgressModel.fromJson({
        'status': 'in_progress',
        'watched_pct': 44.2,
        'last_position_seconds': 372,
      });

      expect(progress.lastPositionSeconds, 372);
      expect(progress.progressPercentage, 44.2);
    });
  });
}
