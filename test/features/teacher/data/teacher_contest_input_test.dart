import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/models/teacher_contest_input.dart';

void main() {
  final start = DateTime.utc(2026, 12, 6, 1);
  final end = DateTime.utc(2026, 12, 6, 3);
  TeacherContestInput input({Map<String, dynamic>? initial}) =>
      TeacherContestInput(
        title: '  Thi thử  ',
        description: ' Mô tả ',
        quizId: 'q1',
        start: start,
        end: end,
        durationMinutes: 45,
        maxParticipants: 100,
        isPublic: false,
        initial: initial,
      );

  test('create payload trims text and uses UTC ISO times', () {
    final i = input();
    expect(i.contestId, isNull);
    expect(i.toMap(), {
      'title': 'Thi thử',
      'description': 'Mô tả',
      'quiz_id': 'q1',
      'start_time': '2026-12-06T01:00:00.000Z',
      'end_time': '2026-12-06T03:00:00.000Z',
      'duration_minutes': 45,
      'max_participants': 100,
      'is_public': false,
    });
  });

  test('edit payload keeps fields mobile does not edit', () {
    final i = input(
      initial: {
        'id': 'k1',
        'banner_url': 'https://cdn/x.png',
        'course_id': 'c1',
        'certificate_min_percentage': 80,
        'prizes': [
          {
            'rank_from': 1,
            'rank_to': 3,
            'grant_certificate': true,
            'voucher': {'id': 'v1'},
          },
          {'rank_from': 4, 'rank_to': 10, 'grant_certificate': false},
        ],
      },
    );
    expect(i.contestId, 'k1');
    final map = i.toMap();
    expect(map['banner_url'], 'https://cdn/x.png');
    expect(map['course_id'], 'c1');
    expect(map['certificate_min_percentage'], 80);
    expect(map['prizes'], [
      {
        'rank_from': 1,
        'rank_to': 3,
        'grant_certificate': true,
        'voucher_id': 'v1',
      },
      {
        'rank_from': 4,
        'rank_to': 10,
        'grant_certificate': false,
        'voucher_id': null,
      },
    ]);
  });

  test('empty banner is not sent', () {
    expect(
      input(initial: {'id': 'k', 'banner_url': ''}).toMap(),
      isNot(contains('banner_url')),
    );
  });
}
