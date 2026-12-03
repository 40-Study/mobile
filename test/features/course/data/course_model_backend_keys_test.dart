import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/course_model.dart';

void main() {
  group('CourseModel', () {
    // Key theo courseDTO.go của backend
    test('should read rating count and duration from backend keys', () {
      final course = CourseModel.fromJson(const {
        'id': 'c1',
        'title': 'Git',
        'total_reviews': 12,
        'total_duration_minutes': 95,
      });

      expect(course.totalRatings, 12);
      expect(course.totalDurationMins, 95);
    });
  });
}
