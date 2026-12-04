import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/students/teacher_alert_thresholds_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_student_insight_screen.dart';

/// Dữ liệu mẫu theo dõi học viên (cảnh báo, chỉ số, hồ sơ, ngưỡng).
const _student = {'id': 'student', 'name': 'Nguyễn Minh An', 'user_name': 'an'};
const _class = {'id': 'teacher-class', 'name': 'Toán 9A'};
const _metrics = {
  'attendance_rate': 62.5,
  'submission_rate': 40.0,
  'avg_score': 51.0,
};
const _alert = {
  'id': 'alert',
  'signal': 'absent_streak',
  'student_alert_level': 'high',
  'student_open_alerts': 2,
  'status': 'open',
  'reason': 'Vắng 3 buổi liên tiếp (gần nhất ngày 03/12/2026).',
  'detected_at': '2026-12-03T00:00:00Z',
  'student': _student,
  'class': _class,
  'parents': [
    {'id': 'parent', 'name': 'Nguyễn Thị Lan', 'relationship': 'mother'},
  ],
};
const _thresholds = {
  'absent_enabled': true,
  'absent_consecutive': 2,
  'missed_enabled': true,
  'missed_consecutive': 2,
  'score_drop_enabled': true,
  'score_drop_percent': 20,
  'score_window': 3,
  'inactive_enabled': true,
  'inactive_days': 7,
  'ai_needs_attention_enabled': true,
  'no_parent_enabled': false,
};

/// Trả `data` cho path thuộc theo dõi học viên; null nếu không phải.
dynamic teacherInsightFixtureData(String path) {
  if (path.startsWith('/teachers/me/alert-thresholds')) {
    return {
      'scope': 'teacher',
      'values': {..._thresholds.map((k, _) => MapEntry(k, null))},
      'inherited': _thresholds,
      'effective': _thresholds,
      'defaults': _thresholds,
      'sources': {for (final k in _thresholds.keys) k: 'default'},
    };
  }
  if (path == '/teachers/me/student-alerts') {
    return {
      'items': [
        _alert,
        {..._alert, 'id': 'alert-2', 'signal': 'missed_assignments'},
      ],
      'total': 2,
      'by_signal': {'absent_streak': 1, 'missed_assignments': 1},
      'by_level': {'high': 2},
    };
  }
  if (path == '/teachers/me/student-insights') {
    return {
      'items': [
        {
          'student': _student,
          'class': _class,
          'metrics': _metrics,
          'alert_level': 'high',
          'open_alerts': 2,
          'signals': ['absent_streak', 'missed_assignments'],
          'current_streak': 0,
          'has_parent': true,
        },
      ],
      'total': 1,
    };
  }
  if (path == '/teachers/me/student-insights/student') {
    return {
      'student': _student,
      'classes': [
        {
          'class': _class,
          'class_status': 'active',
          'enrolled_at': '2026-09-02T00:00:00Z',
          'metrics': _metrics,
          'alert_level': 'high',
          'open_alerts': [_alert],
        },
      ],
      'streak': {'current_streak': 0, 'last_active_date': '2026-11-26'},
      'parents': _alert['parents'],
      'has_parent': true,
    };
  }
  if (path.startsWith('/teachers/me/student-insights/student/')) {
    return {'items': <dynamic>[], 'total': 0, 'classes': <dynamic>[]};
  }
  return null;
}

List<Widget> createTeacherInsightFixtures(TeacherApi api) => [
  TeacherStudentInsightScreen(
    api: api,
    studentId: 'student',
    classId: 'teacher-class',
    studentName: 'Nguyễn Minh An',
  ),
  TeacherAlertThresholdsScreen(api: api),
];
