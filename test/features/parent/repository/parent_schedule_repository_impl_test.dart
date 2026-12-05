import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';

import '../support/fake_parent_api.dart';

void main() {
  group('ParentScheduleRepositoryImpl', () {
    FakeParentAdapter adapter() => FakeParentAdapter((o) {
      if (o.path == '/api/me/children') {
        return ok([
          {'id': 'c1', 'username': 'an', 'full_name': 'An'},
        ]);
      }
      return ok({
        'weekly_schedule': const <Object>[],
        'upcoming_sessions': [
          {
            'id': 'sess-1',
            'class_id': 'cls-1',
            'class_name': 'Toán 6',
            'topic': 'Phân số',
            'date': '2027-03-10T00:00:00Z',
            'start_time': '19:00:00',
            'end_time': '20:30:00',
            'instructor_id': '55555555-5555-4555-8555-555555555555',
            'instructor_name': 'Thầy Bình',
          },
          // Thiếu ngày => bỏ, không gán nhầm hôm nay
          {'id': 'sess-2', 'class_name': 'Văn', 'start_time': '08:00:00'},
        ],
      });
    });

    test('getSessionsForDate should place session on its real date', () async {
      final repo = ParentScheduleRepositoryImpl(
        apiClient: fakeParentApi(adapter()),
        enablePreviewFallback: false,
      );

      final sessions = await repo.getSessionsForDate(
        childId: 'c1',
        date: DateTime(2027, 3, 10),
      );

      expect(sessions, hasLength(1));
      expect(sessions.single.startTime, DateTime(2027, 3, 10, 19));
      expect(sessions.single.endTime, DateTime(2027, 3, 10, 20, 30));
      expect(sessions.single.lessonTopic, 'Phân số');
      // class_id dùng để tìm giáo viên của lớp
      expect(sessions.single.classId, 'cls-1');
      expect(
        sessions.single.instructorId,
        '55555555-5555-4555-8555-555555555555',
      );
      expect(sessions.single.instructorName, 'Thầy Bình');
    });

    test(
      'getSessionsForDate should not show sessions on today by default',
      () async {
        final repo = ParentScheduleRepositoryImpl(
          apiClient: fakeParentApi(adapter()),
          enablePreviewFallback: false,
        );

        final today = await repo.getSessionsForDate(
          childId: 'c1',
          date: DateTime.now(),
        );

        expect(today, isEmpty);
      },
    );

    test('getChildren should not add mock children in QA/prod', () async {
      final repo = ParentScheduleRepositoryImpl(
        apiClient: fakeParentApi(FakeParentAdapter((_) => ok(const []))),
        enablePreviewFallback: false,
      );

      expect(await repo.getChildren(), isEmpty);
    });
  });
}
