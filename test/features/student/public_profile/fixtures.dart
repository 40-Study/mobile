Map<String, dynamic> publicProfileJson({bool private = false}) => {
  'user_id': 'student-1',
  'user_name': 'student',
  'full_name': 'Learner Name',
  'is_private': private,
  'joined_at': '2026-02-01T10:00:00Z',
  'stats': {
    'level': 4,
    'total_points': 120,
    'current_streak': 3,
    'courses_completed': 2,
  },
  'featured_achievements': [
    {
      'id': 'a1',
      'name': 'First milestone',
      'earned_at': '2026-03-01T10:00:00Z',
    },
    {'id': 'broken', 'name': 42},
  ],
  'completed_courses': [
    {'id': 'c1', 'title': 'Algebra', 'completed_at': '2026-04-01T10:00:00Z'},
    false,
  ],
  'activity': [
    {'date': '2026-11-29', 'count': 5},
    {'date': 'invalid', 'count': 4},
    {'date': '2026-11-28', 'count': -1},
  ],
};

Map<String, dynamic> certificateJson({
  bool valid = true,
  bool revoked = false,
}) => {
  'valid': valid,
  'revoked': revoked,
  'certificate_number': 'CERT-001',
  'user_name': 'Learner Name',
  'course_name': 'Algebra',
  'issued_at': '2026-04-01T10:00:00Z',
};
