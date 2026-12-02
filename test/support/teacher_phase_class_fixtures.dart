import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_attendance_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_editor.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_grade_entry_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_submission_detail.dart';

/// Màn mới nhóm Lớp; dùng TeacherFixtureApi chung, không gọi mạng thật.
List<Widget> createTeacherPhaseClassFixtures(TeacherApi api) => [
  TeacherGradeEntryScreen(
    api: api,
    classId: 'teacher-class',
    column: const {
      'id': 'grade-column',
      'name': 'Bài tập tuần 1',
      'grade_type': 'assignment',
      'max_score': 10,
      'weight': 1,
    },
  ),
  TeacherClassAttendanceScreen(
    api: api,
    classId: 'teacher-class',
    className: 'Toán tư duy · Lớp 6',
  ),
  TeacherSubmissionDetail(api: api, submissionId: 'submission'),
  TeacherAssignmentEditor(api: api, classId: 'teacher-class'),
];
