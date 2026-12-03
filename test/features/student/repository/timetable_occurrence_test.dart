import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/student/repository/timetable_occurrence.dart';

void main() {
  group('timetableEntryOccursOn', () {
    // Thứ 2 hằng tuần, hiệu lực 2026-10-30..2027-01-22 (giống seed demo)
    const monday = <String, Object?>{
      'day_of_week': 1,
      'effective_from': '2026-10-30',
      'effective_until': '2027-01-22',
      'status': 'active',
    };

    test('should match weekday inside effective range', () {
      expect(timetableEntryOccursOn(monday, DateTime(2026, 12, 7)), isTrue);
    });

    test('should include the last effective day', () {
      // 2027-01-18 là thứ 2 trong range; until là thứ 6 nên check cả biên
      expect(timetableEntryOccursOn(monday, DateTime(2027, 1, 18)), isTrue);
      expect(
        timetableEntryOccursOn({
          ...monday,
          'effective_until': '2027-01-18',
        }, DateTime(2027, 1, 18, 19)),
        isTrue,
      );
    });

    test('should not match after effective_until', () {
      expect(timetableEntryOccursOn(monday, DateTime(2027, 2, 1)), isFalse);
    });

    test('should not match before effective_from', () {
      expect(timetableEntryOccursOn(monday, DateTime(2026, 10, 26)), isFalse);
    });

    test('should not match another weekday', () {
      expect(timetableEntryOccursOn(monday, DateTime(2026, 12, 8)), isFalse);
    });

    test('should map Sunday to day_of_week 0', () {
      const sunday = {'day_of_week': 0, 'status': 'active'};
      expect(timetableEntryOccursOn(sunday, DateTime(2026, 12, 6)), isTrue);
    });

    test('should skip cancelled or inactive entries', () {
      for (final status in ['cancelled', 'inactive']) {
        expect(
          timetableEntryOccursOn({
            ...monday,
            'status': status,
          }, DateTime(2026, 12, 7)),
          isFalse,
        );
      }
    });

    test('should match one-off session only on its date', () {
      const session = {'day_of_week': 1, 'date': '2026-12-09'};
      expect(timetableEntryOccursOn(session, DateTime(2026, 12, 9)), isTrue);
      expect(timetableEntryOccursOn(session, DateTime(2026, 12, 7)), isFalse);
    });
  });

  group('timetableOccurrencesOn', () {
    // Shape GET /me/timetable?sessions_from&sessions_to (TimetableResponseDTO)
    const weekly = {
      'schedule_id': 'sch-1',
      'class_name': 'PY-12',
      'day_of_week': 4,
      'start_time': '19:00:00',
      'end_time': '20:30:00',
      'status': 'active',
    };
    final thursday = DateTime(2026, 12, 3);

    test('should mark weekly occurrence cancelled on cancelled date', () {
      final result = timetableOccurrencesOn({
        'entries': [weekly],
        'cancelled_occurrences': [
          {'schedule_id': 'sch-1', 'date': '2026-12-03'},
        ],
      }, thursday);

      expect(result.single.cancelled, isTrue);
      expect(
        timetableOccurrencesOn({
          'entries': [weekly],
          'cancelled_occurrences': [
            {'schedule_id': 'sch-1', 'date': '2026-12-03'},
          ],
        }, DateTime(2026, 12, 10)).single.cancelled,
        isFalse,
      );
    });

    test('should prefer concrete session over its weekly entry', () {
      final result = timetableOccurrencesOn({
        'entries': [
          weekly,
          {
            ...weekly,
            'session_id': 'ses-1',
            'date': '2026-12-03',
            'status': 'scheduled',
          },
        ],
      }, thursday);

      expect(result.single.entry['session_id'], 'ses-1');
      expect(result.single.extra, isFalse);
    });

    test('should flag session without schedule_id as extra', () {
      final result = timetableOccurrencesOn({
        'entries': [
          {
            'session_id': 'ses-2',
            'class_name': 'PY-12',
            'day_of_week': 6,
            'date': '2026-12-05',
            'start_time': '14:00:00',
            'end_time': '15:00:00',
            'status': 'scheduled',
          },
        ],
      }, DateTime(2026, 12, 5));

      expect(result.single.extra, isTrue);
      expect(result.single.cancelled, isFalse);
    });
  });
}
