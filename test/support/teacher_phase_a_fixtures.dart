import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignment_todo_screen.dart';
import 'package:study/features/teacher/presentation/classes/tools/teacher_assignments_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';

/// Màn mới phần A (drawer): đơn xin vắng, học viên, bài tập mọi lớp.
List<Widget> createTeacherPhaseAFixtures(TeacherApi api) => [
  TeacherAbsenceRequestsScreen(api: api),
  TeacherAbsenceRequestDetail(
    api: api,
    request: TeacherAbsenceRequest({
      'id': 'absence',
      'student_name': 'Trần Minh Anh',
      'parent_name': 'Nguyễn Thị Lan',
      'class_id': 'teacher-class',
      'class_name': 'Toán 9A',
      'session_number': 14,
      'session_date': '2026-12-04',
      'start_time': '19:00',
      'end_time': '20:30',
      'reason': 'Con bị sốt.',
      'status': 'pending',
      'created_at': '2026-12-02T00:40:00Z',
    }),
  ),
  TeacherStudentsScreen(api: api),
  TeacherStudentDetailScreen(
    api: api,
    student: TeacherStudent([
      {
        'id': 'student',
        'name': 'Nguyễn Minh An',
        'student_id': 'HS0012',
        'class_name': 'Toán 9A',
        'parent_name': 'Nguyễn Thị Lan',
        'parent_phone': '0912345456',
        'status': 'active',
      },
    ]),
  ),
  TeacherAssignmentsScreen(api: api),
  TeacherAssignmentTodoScreen(api: api),
];
