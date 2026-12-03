import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';

class _Repo extends Mock implements ParentHomeRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

void main() {
  group('ParentHomeBloc', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getAlerts(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getAnalyticsList(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
    });

    String? selectedOf(ParentHomeState s) =>
        s is ParentHomeSuccess ? s.selectedChildId : null;

    blocTest<ParentHomeBloc, ParentHomeState>(
      'should switch to first remaining child when selected child is unlinked',
      setUp: () {
        var calls = 0;
        when(
          () => repo.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      },
      build: () => ParentHomeBloc(repo),
      act: (bloc) async {
        bloc.add(const ParentHomeStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentHomeChildSelected('c1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentHomeChildrenChanged());
      },
      verify: (bloc) {
        final state = bloc.state as ParentHomeSuccess;
        expect(state.children.map((c) => c.id), ['c2']);
        expect(selectedOf(state), 'c2');
        // Lần 1: "cả nhà" tải cảnh báo từng con; lần 2: reload theo con mới
        verify(() => repo.getAlerts(childId: 'c2')).called(2);
      },
    );

    blocTest<ParentHomeBloc, ParentHomeState>(
      'should clear selection when last child is unlinked',
      setUp: () {
        var calls = 0;
        when(
          () => repo.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an] : []);
      },
      build: () => ParentHomeBloc(repo),
      act: (bloc) async {
        bloc.add(const ParentHomeStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentHomeChildSelected('c1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentHomeChildrenChanged());
      },
      verify: (bloc) {
        final state = bloc.state as ParentHomeSuccess;
        expect(state.children, isEmpty);
        expect(state.selectedChildId, isNull);
      },
    );

    blocTest<ParentHomeBloc, ParentHomeState>(
      'should ignore children change before dashboard started',
      build: () => ParentHomeBloc(repo),
      act: (bloc) => bloc.add(const ParentHomeChildrenChanged()),
      expect: () => <ParentHomeState>[],
      verify: (_) => verifyNever(() => repo.getChildren()),
    );

    ParentAlertItem alertFor(String childId) => ParentAlertItem(
      type: ParentAlertType.announcement,
      childId: childId,
      childName: childId,
      subjectName: 'Toán',
      detail: 'detail',
      metaText: 'meta',
      tagLabel: 'tag',
    );

    test('should drop late alerts of unlinked child after switching', () async {
      var calls = 0;
      when(
        () => repo.getChildren(),
      ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      final bloc = ParentHomeBloc(repo)..add(const ParentHomeStarted());
      await Future<void>.delayed(Duration.zero);

      // GET alerts của An treo lại
      final lateAlerts = Completer<List<ParentAlertItem>>();
      when(
        () => repo.getAlerts(childId: 'c1'),
      ).thenAnswer((_) => lateAlerts.future);
      when(
        () => repo.getAlerts(childId: 'c2'),
      ).thenAnswer((_) async => [alertFor('c2')]);
      bloc.add(const ParentHomeChildSelected('c1'));
      await Future<void>.delayed(Duration.zero);

      // Unlink An → sync sang Bình, sau đó response An mới về
      bloc.add(const ParentHomeChildrenChanged());
      await Future<void>.delayed(Duration.zero);
      lateAlerts.complete([alertFor('c1')]);
      await Future<void>.delayed(Duration.zero);

      final state = bloc.state as ParentHomeSuccess;
      expect(state.selectedChildId, 'c2');
      expect(state.alerts.map((a) => a.childId), ['c2']);
      await bloc.close();
    });

    test('should sync children list on pull-to-refresh', () async {
      var calls = 0;
      when(
        () => repo.getChildren(),
      ).thenAnswer((_) async => calls++ == 0 ? [] : [_an]);
      final bloc = ParentHomeBloc(repo)..add(const ParentHomeStarted());
      await Future<void>.delayed(Duration.zero);
      expect((bloc.state as ParentHomeSuccess).children, isEmpty);

      // Con accept trên web, phụ huynh kéo làm mới
      bloc.add(const ParentHomeRefreshed());
      await Future<void>.delayed(Duration.zero);

      expect((bloc.state as ParentHomeSuccess).children.map((c) => c.id), [
        'c1',
      ]);
      await bloc.close();
    });
    test(
      'should keep old children and expose sync failure when refresh fails',
      () async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
        final bloc = ParentHomeBloc(repo)..add(const ParentHomeStarted());
        await Future<void>.delayed(Duration.zero);

        // GET children lỗi, 3 khối nội dung vẫn thành công
        when(
          () => repo.getChildren(),
        ).thenThrow(const NetworkFailure('offline'));
        bloc.add(const ParentHomeRefreshed());
        await Future<void>.delayed(Duration.zero);

        var state = bloc.state as ParentHomeSuccess;
        expect(state.children.map((c) => c.id), ['c1']);
        expect(state.childrenSyncFailure, const NetworkFailure('offline'));
        expect(state.alertsStatus, HomeSectionStatus.success);

        // Retry thành công → xoá lỗi sync
        when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
        bloc.add(const ParentHomeRefreshed());
        await Future<void>.delayed(Duration.zero);

        state = bloc.state as ParentHomeSuccess;
        expect(state.children.map((c) => c.id), ['c1', 'c2']);
        expect(state.childrenSyncFailure, isNull);
        await bloc.close();
      },
    );
  });
}
