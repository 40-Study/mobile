// Response thật của teacher1@demo.com (local backend, rút gọn 2 khoá)
const teacher1Id = '44f1aa36-007e-4b06-a6dc-cd55ad33634b';
const flutterCourseId = '0515ad8f-864f-40bf-a69a-d7680e3c2549';

Map<String, dynamic> teacher1Json({bool hidden = false}) => {
  'id': teacher1Id,
  'user_name': 'teacher1',
  'full_name': 'Nguyễn Văn A',
  'avatar_url': null,
  'bio': hidden
      ? null
      : 'Giảng viên Frontend, 8 năm kinh nghiệm React/Next.js.',
  'is_verified': !hidden,
  'joined_at': hidden ? null : '2026-11-27T17:24:47.909136+07:00',
  'profile_hidden': hidden,
  'specialization': hidden ? null : 'Lập trình Web (React, Next.js)',
  'education': hidden ? null : 'Thạc sĩ Khoa học Máy tính - ĐH Bách Khoa',
  'experience_years': hidden ? null : 8,
  'department': null,
  'stats': hidden
      ? null
      : {
          'course_count': 4,
          'student_count': 1,
          'review_count': 3,
          'average_rating': 4.67,
        },
  'courses': [
    {
      'id': flutterCourseId,
      'title': 'Flutter Mobile Development',
      'slug': 'flutter-mobile-development',
      'short_description': 'Một codebase, hai nền tảng iOS và Android.',
      'thumbnail_url':
          'https://picsum.photos/seed/flutter-mobile-development/800/450',
      'level': 'beginner',
      'price': 599000,
      'discount_price': null,
      'is_free': false,
      'average_rating': 4,
      'total_reviews': 1,
      'total_students': 1,
      'total_lessons': 4,
      'total_duration_minutes': 101,
      'published_at': '2026-10-28T17:24:48.010613+07:00',
    },
    {
      'id': '69f24b05-2a9c-4f34-b075-cc9147658e43',
      'title': 'React + Next.js từ cơ bản đến nâng cao',
      'slug': 'react-nextjs-tu-co-ban-den-nang-cao',
      'short_description': null,
      'thumbnail_url': null,
      'level': 'intermediate',
      'price': 999000,
      'discount_price': 499000,
      'is_free': false,
      'average_rating': 5,
      'total_reviews': 1,
      'total_students': 1,
      'total_lessons': 9,
      'total_duration_minutes': 172,
      'published_at': '2026-10-28T17:24:47.957159+07:00',
    },
  ],
};
