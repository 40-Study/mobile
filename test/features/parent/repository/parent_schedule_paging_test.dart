import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository_impl.dart';
import 'package:study/features/parent/repository/child_schedule_pages.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';

import '../support/fake_parent_api.dart';

String _day(DateTime d) => '${childScheduleDate(d)}T00:00:00Z';

Map<String, Object?> _session(String id, DateTime day) => {
  'id': id,
  'class_id': 'cls-1',
  'class_name': 'Toán',
  'date': _day(day),
  'start_time': '19:00:00',
  'end_time': '20:00:00',
};

// /schedule giả: [total] buổi trên [day], cắt theo page/page_size thật
FakeParentAdapter _adapter(int total, DateTime day) => FakeParentAdapter((o) {
  if (o.path == '/api/me/children') {
    return ok([
      {'id': 'c1', 'username': 'an', 'full_name': 'An'},
    ]);
  }
  final page = int.parse('${o.queryParameters['page'] ?? 1}');
  final size = int.parse('${o.queryParameters['page_size'] ?? 20}');
  final start = (page - 1) * size;
  final end = (start + size).clamp(0, total);
  return ok({
    'weekly_schedule': const <Object>[],
    'upcoming_sessions': [
      for (var i = start; i < end; i++) _session('s$i', day),
    ],
    'upcoming_total': total,
    'page': page,
    'page_size': size,
  });
});

List<RequestOptions> _scheduleCalls(FakeParentAdapter a) =>
    a.requests.where((r) => r.path.endsWith('/schedule')).toList();

void main() {
  group('fetchAllChildUpcomingSessions', () {
    test('should page by upcoming_total instead of stopping at 20', () async {
      final adapter = _adapter(130, DateTime(2027, 3, 10));
      final api = fakeParentApi(adapter);

      final items = await fetchAllChildUpcomingSessions(
        (page, size) => api.getSchedule('c1', page: page, pageSize: size),
      );

      expect(items, hasLength(130));
      final calls = _scheduleCalls(adapter);
      expect(calls.map((c) => c.queryParameters['page']), [1, 2]);
      expect(calls.first.queryParameters['page_size'], 100);
    });
  });

  group('ParentScheduleRepositoryImpl paging', () {
    test(
      'should send the visible month range and keep sessions past 20',
      () async {
        final adapter = _adapter(45, DateTime(2027, 3, 10));
        final repo = ParentScheduleRepositoryImpl(
          apiClient: fakeParentApi(adapter),
          enablePreviewFallback: false,
        );

        final sessions = await repo.getSessionsForDate(
          childId: 'c1',
          date: DateTime(2027, 3, 10),
        );

        expect(sessions, hasLength(45));
        final q = _scheduleCalls(adapter).first.queryParameters;
        // Tháng 3/2027: thứ 2 01/03 → chủ nhật 04/04
        expect(q['from'], '2027-03-01');
        expect(q['to'], '2027-04-04');
      },
    );
  });

  group('ParentHomeRepositoryImpl paging', () {
    test('should load the rest of this week across pages', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final sunday = DateTime(
        today.year,
        today.month,
        today.day + 7 - today.weekday,
      );
      final adapter = _adapter(130, sunday);
      final repo = ParentHomeRepositoryImpl(
        apiClient: fakeParentApi(adapter),
        enablePreviewFallback: false,
      );

      final items = await repo.getSchedules(childId: 'c1');

      expect(items, hasLength(130));
      final q = _scheduleCalls(adapter).first.queryParameters;
      expect(q['from'], childScheduleDate(today));
      expect(q['to'], childScheduleDate(sunday));
    });
  });

  group('ChildAbsenceRepositoryImpl paging', () {
    test(
      'should offer every upcoming session, not only the first 20',
      () async {
        final adapter = _adapter(130, DateTime(2027, 3, 10));
        final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
          ..httpClientAdapter = adapter;
        final repo = ChildAbsenceRepositoryImpl(ParentAbsenceApiClient(dio));

        final options = (await repo.getSessionOptions('c1')).valueOrNull!;

        expect(options, hasLength(130));
        expect(_scheduleCalls(adapter).map((c) => c.queryParameters['page']), [
          1,
          2,
        ]);
      },
    );
  });
}
