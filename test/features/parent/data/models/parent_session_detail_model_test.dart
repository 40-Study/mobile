import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/data/models/parent_session_detail_model.dart';

ParentScheduleSession _session({
  required String childId,
  String childName = 'Minh',
  ParentSessionStatus status = ParentSessionStatus.completed,
}) => ParentScheduleSession(
  id: 's1',
  childId: childId,
  childName: childName,
  childInitial: 'M',
  childBadgeColor: Colors.blue,
  subjectName: 'Toán',
  lessonTopic: '',
  startTime: DateTime(2026, 11, 20, 18),
  endTime: DateTime(2026, 11, 20, 19, 30),
  instructorName: 'Cô Lan',
  status: status,
);

void main() {
  group('ParentSessionDetail.fromSession', () {
    test('should not build demo for real child named Minh', () {
      final detail = ParentSessionDetail.fromSession(
        _session(childId: '55555555-5555-4555-8555-555555555555'),
        previewEnabled: true,
      );

      expect(detail.isPreview, isFalse);
      expect(detail.studentCode, isNot('HS-10294'));
      expect(detail.completedAnalysis, isNull);
      expect(detail.sessionCode, isNull);
      expect(detail.schoolYear, isNull);
      // Buổi đã qua, chưa có API điểm danh → không bịa "Có mặt"
      expect(detail.attendanceInfo, isNull);
    });

    test('should not build demo for sample child when preview is off', () {
      final detail = ParentSessionDetail.fromSession(
        _session(childId: ParentSessionDetail.previewChildMinhId),
        previewEnabled: false,
      );

      expect(detail.isPreview, isFalse);
      expect(detail.completedAnalysis, isNull);
      expect(detail.materials, isEmpty);
    });

    test('should build demo only for sample child id with preview on', () {
      final detail = ParentSessionDetail.fromSession(
        _session(
          childId: ParentSessionDetail.previewChildLanId,
          childName: 'X',
        ),
        previewEnabled: true,
      );

      expect(detail.isPreview, isTrue);
      expect(detail.completedAnalysis, isNotNull);
    });
  });
}
