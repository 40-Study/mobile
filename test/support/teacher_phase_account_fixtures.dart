import 'package:flutter/widgets.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_wallet_detail_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_public_profile_screen.dart';
import 'package:study/features/teacher/presentation/stats/teacher_analytics_screen.dart';
import 'package:study/features/teacher/presentation/stats/teacher_quiz_stats_screen.dart';

/// Dữ liệu GET cho nhóm Tài khoản + Thống kê; null = không thuộc nhóm này.
dynamic teacherAccountFixtureData(String path) {
  if (path == '/teachers/user/public-profile') {
    return {
      'id': 'user',
      'full_name': 'Nguyễn Thu',
      'bio': 'Đồng hành cùng học sinh xây dựng tư duy toán học.',
      'profile_hidden': false,
      'specialization': 'Toán THCS',
      'experience_years': 3,
      'stats': {
        'course_count': 1,
        'student_count': 12,
        'review_count': 1,
        'average_rating': '4.8',
      },
      'courses': [
        {
          'id': 'course',
          'title': 'Toán tư duy cho học sinh lớp 6',
          'price': '150000',
          'is_free': false,
          'average_rating': '4.8',
          'total_students': 12,
        },
      ],
    };
  }
  if (path == '/teachers/user/reviews') {
    return {
      'data': [
        {
          'id': 'review',
          'user_name': 'Minh An',
          'rating': 5,
          'comment': 'Cô giảng dễ hiểu.',
          'created_at': '2026-11-28T08:00:00Z',
        },
      ],
      'total': 1,
    };
  }
  if (path == '/analytics/livestream/live') {
    return {
      'total_viewers': 17,
      'peak_viewers': 15,
      'avg_watch_time_secs': 4260,
      'total_messages': 32,
    };
  }
  if (path == '/analytics/participants/live') {
    return {'total_joined': 17, 'active_count': 0};
  }
  if (path == '/me/quizzes') {
    return {
      'data': [
        {'id': 'quiz', 'title': 'Kiểm tra nhanh chương 1'},
      ],
      'total': 1,
    };
  }
  if (path == '/quizzes/quiz/statistics') {
    return {
      'title': 'Kiểm tra nhanh chương 1',
      'total_attempts': 24,
      'average_score': '7.4',
      'pass_rate': '81',
    };
  }
  if (path == '/quizzes/quiz/question-stats') {
    return {
      'items': [
        {
          'content': 'Phân số nào lớn hơn: 2/3 hay 3/5?',
          'attempts': 24,
          'wrong_rate': 0.58,
          'first_try_correct_rate': 0.4,
        },
        {
          'content': 'Rút gọn 6/8',
          'attempts': 24,
          'wrong_rate': 0.12,
          'first_try_correct_rate': 0.85,
        },
      ],
    };
  }
  if (path == '/teacher/courses/course/rewind-heatmap') {
    return {
      'duration_seconds': 600,
      'buckets': [
        for (var i = 0; i < 20; i++)
          {
            'from_seconds': i * 30,
            'to_seconds': i * 30 + 30,
            'rewind_count': i == 8 ? 12 : i % 5,
          },
      ],
    };
  }
  return null;
}

/// Màn mới nhóm Tài khoản + Thống kê; dùng fixture API chung.
List<Widget> createTeacherPhaseAccountFixtures(TeacherApi api) => [
  TeacherPublicProfileScreen(api: api, userId: 'user'),
  TeacherWalletDetailScreen(
    api: api,
    withdrawal: true,
    row: const {
      'id': 'withdrawal',
      'amount': '300000',
      'status': 'pending',
      'bank_name': 'Vietcombank',
      'bank_account_number': '0123456789',
      'bank_account_name': 'NGUYEN THU',
      'created_at': '2026-11-27T14:02:00Z',
    },
  ),
  TeacherAnalyticsScreen(api: api),
  TeacherQuizStatsScreen(
    api: api,
    quizId: 'quiz',
    title: 'Kiểm tra nhanh chương 1',
  ),
];
