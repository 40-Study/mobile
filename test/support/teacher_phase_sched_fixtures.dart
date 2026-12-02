import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_request_form_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_leave_requests_screen.dart';
import 'package:study/features/teacher/presentation/schedule/teacher_live_session_form_screen.dart';

List<Widget> createTeacherPhaseSchedFixtures(TeacherApi api) => [
  TeacherLeaveRequestsScreen(api: api),
  TeacherLeaveRequestFormScreen(api: api, sessionId: 'teacher-session'),
  TeacherLiveSessionFormScreen(api: api, classId: 'teacher-class'),
];
