import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';

import '../support/fake_parent_api.dart';

String _day(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}T00:00:00Z';

void main() {
  group('ParentHomeRepositoryImpl upcoming schedule', () {
    final today = DateTime.now();
    final in2Days = DateTime(today.year, today.month, today.day + 2);
    final in5Days = DateTime(today.year, today.month, today.day + 5);
    final yesterday = DateTime(today.year, today.month, today.day - 1);

    ParentHomeRepositoryImpl repo() => ParentHomeRepositoryImpl(
      apiClient: fakeParentApi(
        FakeParentAdapter(
          (_) => ok({
            'upcoming_sessions': [
              {
                'id': 's5',
                'class_name': 'Văn',
                'date': _day(in5Days),
                'start_time': '08:00:00',
                'end_time': '09:30:00',
              },
              {
                'id': 'old',
                'class_name': 'Sử',
                'date': _day(yesterday),
                'start_time': '08:00:00',
                'end_time': '09:00:00',
              },
              {
                'id': 's2',
                'class_id': 'cls-2',
                'class_name': 'Toán',
                'topic': 'Phân số',
                'date': _day(in2Days),
                'start_time': '19:00:00',
                'end_time': '20:30:00',
                'room': 'A1',
                'instructor_id': '55555555-5555-4555-8555-555555555555',
                'instructor_name': 'Thầy Bình',
              },
              // Thiếu ngày => bỏ
              {'id': 'nodate', 'class_name': 'Lý', 'start_time': '10:00:00'},
            ],
          }),
        ),
      ),
      enablePreviewFallback: false,
    );

    test('getSchedules should use real date, drop past and sort', () async {
      final items = await repo().getSchedules(childId: 'c1');

      expect(items.map((i) => i.id), ['s2', 's5']);
      final first = items.first;
      expect(
        first.startAt,
        DateTime(in2Days.year, in2Days.month, in2Days.day, 19),
      );
      expect(
        first.endAt,
        DateTime(in2Days.year, in2Days.month, in2Days.day, 20, 30),
      );
      expect(first.childId, 'c1');
      expect(first.lessonTopic, 'Phân số');
      // Không gắn cứng "Sắp bắt đầu"
      expect(first.statusLabel, isEmpty);
      expect(first.toSession().startTime, first.startAt);
      expect(first.toSession().classId, 'cls-2');
      expect(
        first.toSession().instructorId,
        '55555555-5555-4555-8555-555555555555',
      );
      expect(first.toSession().instructorName, 'Thầy Bình');
      expect(items.last.toSession().classId, isNull);
    });
  });

  group('ParentHomeRepositoryImpl all children schedule', () {
    final today = DateTime.now();
    final d1 = DateTime(today.year, today.month, today.day + 1);
    final d2 = DateTime(today.year, today.month, today.day + 2);

    late FakeParentAdapter adapter;
    late ParentHomeRepositoryImpl repo;

    int calls(String suffix) =>
        adapter.requests.where((r) => r.path.endsWith(suffix)).length;

    setUp(() {
      adapter = FakeParentAdapter((o) {
        if (o.path == '/api/me/children') {
          return ok([
            {'id': 'a', 'username': 'a', 'full_name': 'An'},
            {'id': 'b', 'username': 'b', 'full_name': 'Bình'},
          ]);
        }
        final isA = o.path.contains('/a/');
        return ok({
          'upcoming_sessions': [
            {
              'id': isA ? 'a2' : 'b1',
              'class_name': isA ? 'Toán' : 'Văn',
              'date': _day(isA ? d2 : d1),
              'start_time': '18:00:00',
              'end_time': '19:00:00',
            },
          ],
        });
      });
      repo = ParentHomeRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: false,
      );
    });

    test(
      'getSchedules(null) should merge every child sorted by time',
      () async {
        final items = await repo.getSchedules();

        expect(items.map((i) => i.id), ['b1', 'a2']);
        expect(items.map((i) => i.childName), ['Bình', 'An']);
        expect(items.map((i) => i.childId), ['b', 'a']);
      },
    );

    test(
      'should reuse children list fetched by bloc: 1 /schedule per child',
      () async {
        await repo.getChildren();
        adapter.requests.clear();

        await repo.getSchedules();

        expect(calls('/api/me/children'), 0);
        expect(calls('/a/schedule'), 1);
        expect(calls('/b/schedule'), 1);
      },
    );

    test(
      'getSchedules(childId) should fill child name from children list',
      () async {
        await repo.getChildren();
        final items = await repo.getSchedules(childId: 'b');
        expect(items.single.childName, 'Bình');
      },
    );
  });

  group('ParentScheduleItem.statusAt', () {
    final item = ParentScheduleItem(
      startTime: '19:00',
      childName: '',
      subjectName: 'Toán',
      locationOrLink: '',
      teacherOrRoom: '',
      mode: ParentScheduleMode.offline,
      statusLabel: '',
      startAt: DateTime(2027, 1, 1, 19),
      endAt: DateTime(2027, 1, 1, 20, 30),
    );

    test('should be upcoming before start', () {
      expect(
        item.statusAt(DateTime(2027, 1, 1, 18, 59)),
        ParentSessionStatus.upcoming,
      );
    });

    test('should be in progress between start and end', () {
      expect(
        item.statusAt(DateTime(2027, 1, 1, 19, 30)),
        ParentSessionStatus.inProgress,
      );
    });

    test('should be completed at end', () {
      expect(
        item.statusAt(DateTime(2027, 1, 1, 20, 30)),
        ParentSessionStatus.completed,
      );
    });
  });
}
