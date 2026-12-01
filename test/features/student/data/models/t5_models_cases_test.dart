@Timeout(Duration(seconds: 60))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/data/models/badge_model.dart';
import 'package:study/features/student/data/models/student_stats_model.dart';

void main() {
  group('StudentStatsModel', () {
    test('should map weekly study minutes and large study totals', () {
      final stats = StudentStatsModel.fromJson({
        'total_study_time_minutes': 1000000001,
        'weekly_study_minutes': [0, 15, 90, 0, 120, 180, 240],
      });
      expect(stats.totalStudyHours, closeTo(16666666.683333, 0.00001));
      expect(stats.weeklyStudyMinutes, [0, 15, 90, 0, 120, 180, 240]);
      expect(stats.toJson()['total_study_time_minutes'], 1000000001);
    });
    test(
      'should default explicit null counters without fabricating weekly data',
      () {
        final stats = StudentStatsModel.fromJson({
          'total_points': null,
          'level': null,
          'total_study_time_minutes': null,
        });
        expect(stats.currentXp, 0);
        expect(stats.totalStudyHours, 0);
        expect(stats.weeklyStudyMinutes, isEmpty);
        // Sai shape (không đủ 7 ngày) → rỗng, không parse lỗi.
        expect(
          StudentStatsModel.fromJson({
            'weekly_study_minutes': [1, 2],
          }).weeklyStudyMinutes,
          isEmpty,
        );
      },
    );
  });
  group('BadgeModel', () {
    test(
      'should map unlocked and earned_at without inferring earned status',
      () {
        final badge = BadgeModel.fromJson({
          'id': 'b',
          'name': 'Chăm học 🏆 <script>',
          'unlocked': false,
          'earned_at': '2026-11-29T10:15:00Z',
          'category': 'habit',
        });
        expect(badge.isEarned, isFalse);
        expect(badge.earnedAt, DateTime.utc(2026, 11, 29, 10, 15));
        expect(badge.name, 'Chăm học 🏆 <script>');
        expect(badge.toJson()['unlocked'], false);
        expect(badge.toJson()['category'], 'habit');
      },
    );
    test('should leave optional badge fields absent', () {
      final badge = BadgeModel.fromJson({'id': 'b', 'name': 'Badge'});
      expect(badge.description, isNull);
      expect(badge.iconUrl, isNull);
      expect(badge.earnedAt, isNull);
      expect(badge.isEarned, isFalse);
    });
  });
  group('CertificateModel', () {
    test('should map revoked certificate fields and UTC dates', () {
      final certificate = CertificateModel.fromJson({
        'id': 'c',
        'certificate_number': 'CERT-001',
        'user_id': 'student',
        'course_name': 'Toán 📚',
        'instructor_name': 'Giáo viên',
        'issued_at': '2026-02-01T10:15:00Z',
        'expiry_date': '2027-02-01T10:15:00Z',
        'is_valid': false,
        'certificate_url': 'https://qa.example/c/CERT-001',
      });
      expect(certificate.isValid, isFalse);
      expect(certificate.courseTitle, 'Toán 📚');
      expect(certificate.issueDate, DateTime.utc(2026, 2, 1, 10, 15));
      expect(certificate.expiryDate, DateTime.utc(2027, 2, 1, 10, 15));
      expect(certificate.toJson()['certificate_number'], 'CERT-001');
      expect(certificate.toJson()['is_valid'], false);
    });
  });
}
