import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contest_result_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_course_members_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_course_reviews_screen.dart';

List<Widget> createTeacherPhaseB2Fixtures(TeacherApi api) => [
  TeacherCourseMembersScreen(api: api, courseId: 'course'),
  TeacherCourseReviewsScreen(api: api, courseId: 'course'),
  TeacherContestResultScreen(
    api: api,
    contestId: 'contest',
    title: 'Toán tư duy',
  ),
];

Map<String, dynamic>? teacherPhaseB2Data(String path) => switch (path) {
  '/courses/course/enrollments' => {
    'enrollments': [
      {
        'user_id': 'learner',
        'user_name': 'Minh Anh',
        'enrolled_at': '2026-11-02',
        'progress_percentage': '64',
      },
    ],
    'total': 1,
  },
  '/courses/course/reviews' => {
    'data': [
      {
        'user_name': 'Minh Anh',
        'rating': 5,
        'comment': 'Bài giảng dễ hiểu.',
        'created_at': '2026-11-28',
      },
    ],
    'total': 1,
    'average_rating': 5,
    'rating_counts': {'5': 1},
  },
  '/contests/contest/leaderboard' => {
    'items': [
      {
        'rank': 1,
        'user_name': 'Minh Anh',
        'score': '19',
        'total_points': '20',
        'time_spent_seconds': 1230,
      },
    ],
    'total_count': 1,
  },
  _ => null,
};
