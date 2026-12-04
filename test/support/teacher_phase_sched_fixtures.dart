import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_review_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';

List<Widget> createTeacherPhaseSchedFixtures(TeacherApi api) => [
  TeacherLeaveRequestsScreen(api: api),
  TeacherLeaveRequestFormScreen(api: api, sessionId: 'teacher-session'),
  TeacherLeaveReviewDetailScreen(
    api: api,
    request: TeacherLeaveRequest(const {
      'id': 'leave-review',
      'class_name': 'Python cơ bản',
      'session_number': 9,
      'teacher_name': 'Lê Thu Hà',
      'reason': 'Ốm',
      'status': 'pending',
    }),
    currentUserId: () async => 'teacher-self',
  ),
  TeacherLiveSessionFormScreen(api: api, classId: 'teacher-class'),
];
