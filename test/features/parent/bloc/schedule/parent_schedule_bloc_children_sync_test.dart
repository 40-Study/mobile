import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_event.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';

class _Repo extends Mock implements ParentScheduleRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

ParentScheduleSession _sessionOf(String childId) => ParentScheduleSession(
  id: 's-$childId',
  childId: childId,
  childName: childId,
  childInitial: 'X',
  childBadgeColor: Colors.blue,
  subjectName: 'Toán',
  lessonTopic: 'topic',
  startTime: DateTime(2026, 11, 28, 9),
  endTime: DateTime(2026, 11, 28, 10),
  instructorName: 'GV',
  status: ParentSessionStatus.upcoming,
);

void main() {
  group('ParentScheduleBloc', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getSessionsForDate(
          childId: any(named: 'childId'),
          date: any(named: 'date'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getEventsMapByMonth(
          childId: any(named: 'childId'),
          month: any(named: 'month'),
        ),
      ).thenAnswer((_) async => {});
      when(
        () => repo.getSessionCountForWeek(
          childId: any(named: 'childId'),
          anchorDate: any(named: 'anchorDate'),
        ),
      ).thenAnswer((_) async => 0);
    });

    Future<void> startOnChild(ParentScheduleBloc bloc) async {
      bloc.add(const ParentScheduleStarted(childId: 'c1'));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ParentScheduleChildrenChanged());
    }

    blocTest<ParentScheduleBloc, ParentScheduleState>(
      'should move selection to remaining child after unlink',
      setUp: () {
        var calls = 0;
        when(
          () => repo.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      },
      build: () => ParentScheduleBloc(repo),
      act: startOnChild,
      verify: (bloc) {
        expect(bloc.state.status, ParentScheduleStatus.success);
        expect(bloc.state.children.map((c) => c.id), ['c2']);
        expect(bloc.state.selectedChildId, 'c2');
        // Mỗi lần tải gọi đếm tuần 1 lần (ngày/tuần gọi nhiều ngày)
        verify(
          () => repo.getSessionCountForWeek(
            childId: 'c2',
            anchorDate: any(named: 'anchorDate'),
          ),
        ).called(1);
      },
    );

    blocTest<ParentScheduleBloc, ParentScheduleState>(
      'should not keep unlinked child selected on pull refresh',
      setUp: () {
        var calls = 0;
        when(
          () => repo.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      },
      build: () => ParentScheduleBloc(repo),
      act: (bloc) async {
        bloc.add(const ParentScheduleStarted(childId: 'c1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentScheduleRefreshed());
      },
      verify: (bloc) {
        expect(bloc.state.selectedChildId, 'c2');
        // Mỗi lần tải gọi đếm tuần 1 lần (ngày/tuần gọi nhiều ngày)
        verify(
          () => repo.getSessionCountForWeek(
            childId: 'c2',
            anchorDate: any(named: 'anchorDate'),
          ),
        ).called(1);
      },
    );

    blocTest<ParentScheduleBloc, ParentScheduleState>(
      'should fall back to no child when last child is unlinked',
      setUp: () {
        var calls = 0;
        when(
          () => repo.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an] : []);
      },
      build: () => ParentScheduleBloc(repo),
      act: startOnChild,
      verify: (bloc) {
        expect(bloc.state.children, isEmpty);
        expect(bloc.state.selectedChildId, isNull);
      },
    );

    blocTest<ParentScheduleBloc, ParentScheduleState>(
      'should ignore children change before schedule started',
      build: () => ParentScheduleBloc(repo),
      act: (bloc) => bloc.add(const ParentScheduleChildrenChanged()),
      expect: () => <ParentScheduleState>[],
      verify: (_) => verifyNever(() => repo.getChildren()),
    );

    test('should drop late count of previous child when switching', () async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      final bloc = ParentScheduleBloc(repo)
        ..add(const ParentScheduleStarted(childId: 'c1'));
      await Future<void>.delayed(Duration.zero);

      final lateCount = Completer<int>();
      when(
        () => repo.getSessionCountForWeek(
          childId: 'c1',
          anchorDate: any(named: 'anchorDate'),
        ),
      ).thenAnswer((_) => lateCount.future);
      when(
        () => repo.getSessionCountForWeek(
          childId: 'c2',
          anchorDate: any(named: 'anchorDate'),
        ),
      ).thenAnswer((_) async => 2);

      bloc.add(ParentScheduleDateSelected(DateTime(2026, 11, 28)));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ParentScheduleChildChanged('c2'));
      await Future<void>.delayed(Duration.zero);
      // Response của An về sau Bình
      lateCount.complete(9);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.selectedChildId, 'c2');
      expect(bloc.state.totalSessionsInWeek, 2);
      expect(bloc.state.status, ParentScheduleStatus.success);
      await bloc.close();
    });
    group('when child switch is superseded', () {
      late Completer<List<ParentScheduleSession>> heldB;

      // An đã load xong; GET sessions đầu tiên của Bình bị treo
      Future<ParentScheduleBloc> startOnAnWithHeldB() async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
        when(
          () => repo.getSessionsForDate(
            childId: 'c1',
            date: any(named: 'date'),
          ),
        ).thenAnswer((_) async => [_sessionOf('c1')]);
        when(
          () => repo.getSessionCountForWeek(
            childId: 'c1',
            anchorDate: any(named: 'anchorDate'),
          ),
        ).thenAnswer((_) async => 1);
        when(
          () => repo.getEventsMapByMonth(
            childId: 'c1',
            month: any(named: 'month'),
          ),
        ).thenAnswer(
          (_) async => {
            DateTime(2026, 11, 1): ['c1'],
          },
        );
        heldB = Completer();
        var bCalls = 0;
        when(
          () => repo.getSessionsForDate(
            childId: 'c2',
            date: any(named: 'date'),
          ),
        ).thenAnswer(
          (_) =>
              bCalls++ == 0 ? heldB.future : Future.value([_sessionOf('c2')]),
        );
        when(
          () => repo.getSessionCountForWeek(
            childId: 'c2',
            anchorDate: any(named: 'anchorDate'),
          ),
        ).thenAnswer((_) async => 5);
        when(
          () => repo.getEventsMapByMonth(
            childId: 'c2',
            month: any(named: 'month'),
          ),
        ).thenAnswer(
          (_) async => {
            DateTime(2026, 11, 2): ['c2'],
          },
        );

        final bloc = ParentScheduleBloc(repo)
          ..add(
            ParentScheduleStarted(
              childId: 'c1',
              initialDate: DateTime(2026, 11, 28),
            ),
          );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentScheduleChildChanged('c2'));
        await Future<void>.delayed(Duration.zero);
        return bloc;
      }

      test(
        'should keep sessions of new child when month changes mid-load',
        () async {
          final bloc = await startOnAnWithHeldB();

          bloc.add(ParentScheduleMonthChanged(DateTime(2026, 12)));
          await Future<void>.delayed(Duration.zero);
          // Request tháng về trước, request đổi con về sau
          heldB.complete([_sessionOf('c2')]);
          await Future<void>.delayed(Duration.zero);

          expect(bloc.state.selectedChildId, 'c2');
          expect(bloc.state.status, ParentScheduleStatus.success);
          expect(bloc.state.sessions.map((s) => s.childId), ['c2']);
          expect(bloc.state.totalSessionsInWeek, 5);
          await bloc.close();
        },
      );

      test(
        'should keep events of new child when date changes mid-load',
        () async {
          final bloc = await startOnAnWithHeldB();

          // Cùng tháng → handler ngày không tự tải eventsMap
          bloc.add(ParentScheduleDateSelected(DateTime(2026, 11, 27)));
          await Future<void>.delayed(Duration.zero);
          heldB.complete([_sessionOf('c2')]);
          await Future<void>.delayed(Duration.zero);

          expect(bloc.state.selectedChildId, 'c2');
          expect(bloc.state.sessions.map((s) => s.childId), ['c2']);
          expect(bloc.state.eventsMap.values.expand((e) => e), ['c2']);
          await bloc.close();
        },
      );
    });
  });
}
