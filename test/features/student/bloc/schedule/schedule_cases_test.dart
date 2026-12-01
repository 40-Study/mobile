import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_event.dart';
import 'package:study/features/student/bloc/schedule/schedule_state.dart';
import 'package:study/features/student/data/models/schedule_item_model.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repository extends Mock implements StudentRepository {}

void main() {
  group('ScheduleBloc', () {
    setUpAll(() => registerFallbackValue(DateTime(2000)));
    final day = DateTime(2026, 12, 1);
    late _Repository repository;
    setUp(() => repository = _Repository());
    ScheduleSuccess initial({Map<String, String> notes = const {}}) =>
        ScheduleSuccess(
          currentMonth: DateTime(2026, 12),
          selectedDate: day,
          dailyNotes: notes,
        );
    blocTest<ScheduleBloc, ScheduleState>(
      'should trim note and preserve another date',
      build: () => ScheduleBloc(repository),
      seed: () => initial(notes: {'2026-12-02': 'Bài khác'}),
      act: (bloc) => bloc.add(
        ScheduleNoteSaved(date: day, note: '  Ôn tập 🎓 <script>  '),
      ),
      expect: () => [
        initial(
          notes: {'2026-12-02': 'Bài khác', '2026-12-01': 'Ôn tập 🎓 <script>'},
        ),
      ],
    );
    blocTest<ScheduleBloc, ScheduleState>(
      'should remove whitespace note for selected day only',
      build: () => ScheduleBloc(repository),
      seed: () => initial(notes: {'2026-12-01': 'X', '2026-12-02': 'Y'}),
      act: (bloc) => bloc.add(ScheduleNoteSaved(date: day, note: ' \n\t ')),
      expect: () => [
        initial(notes: {'2026-12-02': 'Y'}),
      ],
    );
    blocTest<ScheduleBloc, ScheduleState>(
      'should delete note without deleting other dates',
      build: () => ScheduleBloc(repository),
      seed: () => initial(notes: {'2026-12-01': 'X', '2026-12-02': 'Y'}),
      act: (bloc) => bloc.add(ScheduleNoteDeleted(day)),
      expect: () => [
        initial(notes: {'2026-12-02': 'Y'}),
      ],
    );
    group('Stale date response', () {
      blocTest<ScheduleBloc, ScheduleState>(
        'should keep newest selected date when older response arrives last',
        build: () => ScheduleBloc(repository),
        seed: initial,
        act: (bloc) async {
          final old = Completer<ApiResult<List<ScheduleItemModel>>>();
          final newer = day.add(const Duration(days: 1));
          final entered = Completer<void>();
          when(() => repository.getScheduleByDate(day)).thenAnswer((_) {
            entered.complete();
            return old.future;
          });
          when(
            () => repository.getScheduleByDate(newer),
          ).thenAnswer((_) async => const Result.success([]));
          bloc.add(ScheduleDateSelected(day));
          await entered.future;
          final done = bloc.stream.firstWhere(
            (s) =>
                s is ScheduleSuccess &&
                s.selectedDate == newer &&
                !s.isLoadingDay,
          );
          bloc.add(ScheduleDateSelected(newer));
          await done;
          old.complete(const Result.success([]));
          // Response cũ bị bỏ qua nên không có state mới để chờ.
          await Future<void>.delayed(Duration.zero);
          expect((bloc.state as ScheduleSuccess).selectedDate, newer);
        },
      );
    });

    group('Concurrent month/refresh', () {
      Future<void> pumpEvents() => Future<void>.delayed(Duration.zero);

      test(
        'should keep newly selected day when slow month response arrives',
        () async {
          final bloc = ScheduleBloc(repository)..emit(initial());
          addTearDown(bloc.close);
          final month = Completer<ApiResult<Set<DateTime>>>();
          final other = DateTime(2026, 12, 5);
          when(
            () => repository.getEventDates(any()),
          ).thenAnswer((_) => month.future);
          when(
            () => repository.getScheduleByDate(other),
          ).thenAnswer((_) async => const Result.success([]));
          bloc.add(ScheduleMonthChanged(DateTime(2027, 1)));
          await pumpEvents();
          bloc.add(ScheduleDateSelected(other));
          await bloc.stream.firstWhere(
            (s) =>
                s is ScheduleSuccess &&
                s.selectedDate == other &&
                !s.isLoadingDay,
          );
          month.complete(Result.success({DateTime(2027, 1, 3)}));
          await pumpEvents();
          final state = bloc.state as ScheduleSuccess;
          expect(state.selectedDate, other);
          expect(state.isLoadingDay, isFalse);
          expect(state.currentMonth, DateTime(2027, 1));
        },
      );

      test('should ignore old day response after refresh', () async {
        final bloc = ScheduleBloc(repository)..emit(initial());
        addTearDown(bloc.close);
        final old = Completer<ApiResult<List<ScheduleItemModel>>>();
        final other = DateTime(2026, 12, 5);
        when(
          () => repository.getScheduleByDate(other),
        ).thenAnswer((_) => old.future);
        when(
          () => repository.getTodaySchedule(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repository.getEventDates(any()),
        ).thenAnswer((_) async => const Result.success(<DateTime>{}));
        bloc.add(ScheduleDateSelected(other));
        await pumpEvents();
        bloc.add(const ScheduleStarted());
        await bloc.stream.firstWhere((s) => s is ScheduleSuccess);
        old.complete(const Result.success([]));
        await pumpEvents();
        final now = DateTime.now();
        final state = bloc.state as ScheduleSuccess;
        expect(state.selectedDate, DateTime(now.year, now.month, now.day));
        expect(state.isLoadingDay, isFalse);
      });
    });
  });
}
