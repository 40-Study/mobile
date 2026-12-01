// JSON mẫu đúng shape `dto/contestDTO.go` (decimal là số).
const contestId = '11111111-1111-1111-1111-111111111111';
const contestSlug = 'demo-thi-javascript-es6';
const attemptId = '22222222-2222-2222-2222-222222222222';
const q1 = 'aaaaaaaa-0000-0000-0000-000000000001';
const q2 = 'aaaaaaaa-0000-0000-0000-000000000002';
const q3 = 'aaaaaaaa-0000-0000-0000-000000000003';
const o1a = 'bbbbbbbb-0000-0000-0000-00000000001a';
const o1b = 'bbbbbbbb-0000-0000-0000-00000000001b';
const o2a = 'bbbbbbbb-0000-0000-0000-00000000002a';
const o2b = 'bbbbbbbb-0000-0000-0000-00000000002b';

Map<String, dynamic> contestSummaryJson({
  String id = contestId,
  String slug = contestSlug,
  String title = 'Thử thách JavaScript ES6+',
  String type = 'QUIZ',
  String phase = 'ACTIVE',
  Map<String, dynamic>? participation,
}) => {
  'id': id,
  'slug': slug,
  'title': title,
  'description': 'Mô tả cuộc thi',
  'banner_url': null,
  'type': type,
  'status': 'PUBLISHED',
  'phase': phase,
  'start_time': '2026-11-30T01:00:00Z',
  'end_time': '2026-11-30T05:00:00Z',
  'duration_minutes': 30,
  'max_participants': 100,
  'participant_count': 2,
  'is_public': true,
  'course': null,
  'question_count': 3,
  'total_points': 30,
  'has_voucher_prize': false,
  'creator_name': 'Giảng viên A',
  'finalized_at': null,
  'created_at': '2026-11-01T00:00:00Z',
  'updated_at': '2026-11-01T00:00:00Z',
  'prizes': [
    {
      'id': 'p1',
      'rank_from': 1,
      'rank_to': 1,
      'grant_certificate': true,
      'voucher': {'id': 'v1', 'name': 'Giảm 50%'},
    },
  ],
  'my_participation': ?participation,
};

Map<String, dynamic> participationJson({
  String status = 'NOT_STARTED',
  String? certificate,
  int? rank,
  num? score,
}) => {
  'joined_at': '2026-11-30T00:00:00Z',
  'attempt_id': status == 'NOT_STARTED' ? null : attemptId,
  'attempt_status': status,
  'started_at': null,
  'deadline_at': null,
  'submitted_at': status == 'SUBMITTED' ? '2026-11-30T02:00:00Z' : null,
  'score': score,
  'total_points': score == null ? null : 30,
  'percentage': score == null ? null : 66.67,
  'time_spent_seconds': score == null ? null : 754,
  'rank': rank,
  'award': certificate == null
      ? null
      : {
          'certificate_number': certificate,
          'voucher': {'id': 'v1', 'code': 'WIN50', 'name': 'Giảm 50%'},
        },
};

Map<String, dynamic> contestDetailJson({
  String type = 'QUIZ',
  String phase = 'ACTIVE',
  bool canJoin = false,
  String? blockReason,
  Map<String, dynamic>? participation,
}) => {
  ...contestSummaryJson(type: type, phase: phase),
  'server_time': '2026-11-30T02:00:00Z',
  'certificate_min_percentage': 80,
  'viewer': {
    'can_join': canJoin,
    'join_block_reason': blockReason,
    'my_participation': participation,
  },
};

Map<String, dynamic> pageJson(
  List<Map<String, dynamic>> items, {
  int page = 1,
  int totalPages = 1,
}) => {
  'items': items,
  'total_count': items.length,
  'page': page,
  'limit': 12,
  'total_pages': totalPages,
};

Map<String, dynamic> startJson({
  String deadline = '2026-11-30T02:30:00Z',
  String serverTime = '2026-11-30T02:00:00Z',
}) => {
  'attempt_id': attemptId,
  'deadline_at': deadline,
  'server_time': serverTime,
  'duration_minutes': 30,
  'questions': [
    {
      'id': q2,
      'question_text': 'Chọn các kiểu nguyên thuỷ',
      'question_type': 'multiple_choice',
      'points': 10,
      'display_order': 2,
      'answers': [
        {'id': o2b, 'answer_text': 'string', 'display_order': 2},
        {'id': o2a, 'answer_text': 'number', 'display_order': 1},
      ],
    },
    {
      'id': q1,
      'question_text': 'let có hoisting không?',
      'question_type': 'single_choice',
      'points': 10,
      'display_order': 1,
      'answers': [
        {'id': o1a, 'answer_text': 'Có', 'display_order': 1},
        {'id': o1b, 'answer_text': 'Không', 'display_order': 2},
      ],
    },
    {
      'id': q3,
      'question_text': 'Từ khoá khai báo hằng?',
      'question_type': 'fill_blank',
      'points': 10,
      'display_order': 3,
      'answers': <Object>[],
    },
  ],
};

Map<String, dynamic> myResultJson({bool answersOpen = false}) => {
  'my_participation': participationJson(
    status: 'SUBMITTED',
    score: 20,
    rank: answersOpen ? 1 : null,
    certificate: answersOpen ? 'CT-2026-0001' : null,
  ),
  'answers_available_at': '2026-11-30T05:00:30Z',
  'questions': answersOpen
      ? [
          {
            'id': 'r1',
            'question_id': q1,
            'question_text': 'let có hoisting không?',
            'selected_answer_ids': [o1a],
            'is_correct': true,
            'points_earned': 10,
            'correct_answer_ids': [o1a],
            'explanation': 'TDZ',
            'question_type': 'single_choice',
            'options': [
              {'id': o1a, 'answer_text': 'Có', 'display_order': 1},
              {'id': o1b, 'answer_text': 'Không', 'display_order': 2},
            ],
          },
        ]
      : null,
};

Map<String, dynamic> leaderboardJson({bool finalized = true}) => {
  ...pageJson([
    {
      'rank': 1,
      'user_name': 'Học viên A',
      'avatar_url': null,
      'score': 30,
      'total_points': 30,
      'percentage': 100,
      'time_spent_seconds': 600,
      'submitted_at': '2026-11-30T02:10:00Z',
      'is_me': false,
    },
    {
      'rank': 2,
      'user_name': 'Học viên B',
      'avatar_url': null,
      'score': 20,
      'total_points': 30,
      'percentage': 66.67,
      'time_spent_seconds': 754,
      'submitted_at': '2026-11-30T02:12:00Z',
      'is_me': true,
    },
  ]),
  'finalized': finalized,
};

Map<String, dynamic> certificateJson() => {
  'certificate_number': 'CT-2026-0001',
  'user_name': 'Học viên B',
  'contest_title': 'Thử thách JavaScript ES6+',
  'contest_slug': contestSlug,
  'rank': 1,
  'issued_at': '2026-11-30T06:00:00Z',
};
