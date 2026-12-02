import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekly_timetable_section.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';

void main() {
  group('timetableChildIds', () {
    final children = [
      FamilyScopeChild.sample(id: 'a', name: 'An'),
      FamilyScopeChild.sample(id: 'b', name: 'Bình'),
      FamilyScopeChild.sample(
        id: ParentScheduleRepositoryImpl.studentMinhId,
        name: 'Minh',
      ),
    ];

    test('should return all real children when none selected', () {
      final state = ParentScheduleState(
        selectedDate: DateTime(2026),
        currentMonth: DateTime(2026),
        children: children,
      );
      expect(timetableChildIds(state), ['a', 'b']);
    });

    test('should exclude sample Tung when list is the demo list', () {
      final state = ParentScheduleState(
        selectedDate: DateTime(2026),
        currentMonth: DateTime(2026),
        children: [
          ...children,
          FamilyScopeChild.sample(
            id: ParentScheduleRepositoryImpl.studentTungId,
            name: 'Tùng',
          ),
        ],
      );
      expect(timetableChildIds(state), ['a', 'b']);
    });

    test('should return only the selected child', () {
      final state = ParentScheduleState(
        selectedDate: DateTime(2026),
        currentMonth: DateTime(2026),
        children: children,
        selectedChildId: 'b',
      );
      expect(timetableChildIds(state), ['b']);
    });
  });
}
