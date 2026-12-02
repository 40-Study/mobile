import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_recording_screen.dart';

List<Widget> createTeacherPhaseLiveFixtures(TeacherApi api) => [
  TeacherLiveRecordingScreen(
    api: api,
    sessionId: 'live',
    session: const {
      'id': 'live',
      'title': 'Ôn tập phân số',
      'class_name': 'Toán tư duy · Lớp 6',
      'status': 'ended',
      'started_at': '2026-11-30T12:00:00Z',
      'ended_at': '2026-11-30T13:28:04Z',
    },
  ),
];
