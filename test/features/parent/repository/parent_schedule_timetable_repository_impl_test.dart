import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/data/parent_timetable_api_client.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository_impl.dart';

import '../support/fake_parent_api.dart';

ParentTimetableApiClient _api(FakeParentAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return ParentTimetableApiClient(dio);
}

void main() {
  group('ParentScheduleTimetableRepositoryImpl', () {
    test('getTimetable should keep weekly entries sorted Mon→Sun', () async {
      final adapter = FakeParentAdapter(
        (_) => ok({
          'entries': [
            {
              'schedule_id': 's-sun',
              'class_name': 'Toán CN',
              'day_of_week': 0,
              'start_time': '08:00:00',
              'end_time': '09:30:00',
            },
            {
              'schedule_id': 's-mon',
              'class_name': 'Văn',
              'day_of_week': 1,
              'start_time': '19:00:00',
              'end_time': '20:30:00',
              'room': 'A1',
              'teacher_name': 'Cô Hà',
              'effective_from': '2026-09-01',
              'effective_until': '2027-01-15',
            },
            // Buổi livestream cụ thể => không phải lịch lặp
            {
              'session_id': 'live-1',
              'schedule_id': 's-x',
              'class_name': 'Live',
              'day_of_week': 2,
              'date': '2026-12-02',
              'start_time': '10:00',
              'end_time': '11:00',
            },
          ],
        }),
      );
      final repo = ParentScheduleTimetableRepositoryImpl(_api(adapter));

      final result = await repo.getTimetable('c1');

      final tt = result.valueOrNull!;
      expect(adapter.requests.single.path, '/api/parent/children/c1/timetable');
      expect(tt.denied, isFalse);
      expect(tt.entries.map((e) => e.scheduleId), ['s-mon', 's-sun']);
      expect(tt.entries.first.weekday, DateTime.monday);
      expect(tt.entries.first.startTime, '19:00');
      expect(tt.entries.first.room, 'A1');
      expect(tt.entries.first.effectiveUntil, DateTime(2027, 1, 15));
      expect(tt.entries.last.weekday, DateTime.sunday);
    });

    test('getTimetable should map 403 to denied instead of failure', () async {
      final adapter = FakeParentAdapter(
        (_) => error(403, 'ERR_CHILD_PERMISSION_DENIED'),
      );
      final result = await ParentScheduleTimetableRepositoryImpl(
        _api(adapter),
      ).getTimetable('c1');

      expect(
        result.valueOrNull?.access,
        ParentTimetableAccess.permissionDenied,
      );
      expect(result.valueOrNull?.entries, isEmpty);
    });

    test('getTimetable should map NOT_LINKED 403 separately', () async {
      final adapter = FakeParentAdapter(
        (_) => error(403, 'ERR_CHILD_NOT_LINKED'),
      );
      final result = await ParentScheduleTimetableRepositoryImpl(
        _api(adapter),
      ).getTimetable('c1');

      expect(result.valueOrNull?.access, ParentTimetableAccess.notLinked);
    });

    test('getTimetable should keep livestream sessions by date', () async {
      final adapter = FakeParentAdapter(
        (_) => ok({
          'entries': [
            {
              'session_id': 'live-2',
              'class_name': 'Toán',
              'day_of_week': 4,
              'date': '2026-12-10',
              'start_time': '20:00',
              'end_time': '21:00',
              'topic': 'Ôn tập',
              'status': 'scheduled',
            },
            {
              'session_id': 'live-1',
              'class_name': 'Văn',
              'day_of_week': 3,
              'date': '2026-12-09',
              'start_time': '19:00',
              'end_time': '20:00',
              'status': 'completed',
            },
          ],
        }),
      );
      final tt = (await ParentScheduleTimetableRepositoryImpl(
        _api(adapter),
      ).getTimetable('c1')).valueOrNull!;

      expect(tt.entries, isEmpty);
      expect(tt.liveSessions.map((l) => l.sessionId), ['live-1', 'live-2']);
      expect(tt.liveSessions.last.topic, 'Ôn tập');
      expect(tt.liveSessions.last.date, DateTime(2026, 12, 10));
      // Buổi đã xong không còn "sắp tới"
      expect(
        tt.liveSessions.first.isUpcomingOn(DateTime(2026, 12, 1)),
        isFalse,
      );
      expect(tt.liveSessions.last.isUpcomingOn(DateTime(2026, 12, 1)), isTrue);
    });

    test('getTimetable should return failure on server error', () async {
      final adapter = FakeParentAdapter((_) => error(500, 'ERR_INTERNAL'));
      final result = await ParentScheduleTimetableRepositoryImpl(
        _api(adapter),
      ).getTimetable('c1');

      expect(result.errorOrNull, isA<Failure>());
    });

    test('getTimetable should fail on malformed body', () async {
      final adapter = FakeParentAdapter((_) => ok({'foo': 1}));
      final result = await ParentScheduleTimetableRepositoryImpl(
        _api(adapter),
      ).getTimetable('c1');

      expect(result.errorOrNull, isA<UnknownFailure>());
    });
  });
}
