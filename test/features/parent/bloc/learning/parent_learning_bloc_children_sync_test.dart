import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Repo extends Mock implements ParentLearningRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');
const _anHub = ParentLearningHubData(childId: 'c1', childName: 'An');
const _binhHub = ParentLearningHubData(childId: 'c2', childName: 'Bình');

void main() {
  group('ParentLearningBloc', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      var calls = 0;
      when(
        () => repo.getChildren(),
      ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      when(() => repo.getAllLearningHubData()).thenAnswer(
        (_) async =>
            calls <= 1 ? {'c1': _anHub, 'c2': _binhHub} : {'c2': _binhHub},
      );
    });

    blocTest<ParentLearningBloc, ParentLearningState>(
      'should drop unlinked child selection after children change',
      build: () => ParentLearningBloc(repo),
      act: (bloc) async {
        bloc.add(const ParentLearningStarted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.selectedChildId, 'c1');
        bloc.add(const ParentLearningChildrenChanged());
      },
      verify: (bloc) {
        expect(bloc.state.children.map((c) => c.id), ['c2']);
        expect(bloc.state.selectedChildId, 'c2');
        expect(bloc.state.hubData?.childId, 'c2');
      },
    );

    blocTest<ParentLearningBloc, ParentLearningState>(
      'should drop unlinked child selection on pull refresh',
      build: () => ParentLearningBloc(repo),
      act: (bloc) async {
        bloc.add(const ParentLearningStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentLearningRefreshed());
      },
      verify: (bloc) {
        expect(bloc.state.selectedChildId, 'c2');
        expect(bloc.state.hubData?.childId, 'c2');
      },
    );

    blocTest<ParentLearningBloc, ParentLearningState>(
      'should ignore children change before hub started',
      build: () => ParentLearningBloc(repo),
      act: (bloc) => bloc.add(const ParentLearningChildrenChanged()),
      expect: () => <ParentLearningState>[],
      verify: (_) => verifyNever(() => repo.getChildren()),
    );

    test(
      'should keep latest child when earlier hub fetch resolves late',
      () async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
        when(
          () => repo.getAllLearningHubData(),
        ).thenAnswer((_) async => {'c2': _binhHub});
        final bloc = ParentLearningBloc(repo)
          ..add(const ParentLearningStarted());
        await Future<void>.delayed(Duration.zero);

        // Hub An chưa cache → fetch riêng và treo
        final lateHub = Completer<ParentLearningHubData?>();
        when(
          () => repo.getLearningHubData('c1'),
        ).thenAnswer((_) => lateHub.future);
        bloc.add(const ParentLearningChildSelected('c1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ParentLearningChildSelected('c2'));
        await Future<void>.delayed(Duration.zero);
        lateHub.complete(_anHub);
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.selectedChildId, 'c2');
        expect(bloc.state.hubData, _binhHub);
        await bloc.close();
      },
    );
    test('should not restore unlinked child when its hub fetch resolves '
        'after reload', () async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      when(
        () => repo.getAllLearningHubData(),
      ).thenAnswer((_) async => {'c2': _binhHub});
      final bloc = ParentLearningBloc(repo)..add(const ParentLearningStarted());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ParentLearningChildSelected('c2'));
      await Future<void>.delayed(Duration.zero);

      // Reload bắt đầu và treo ở GET children
      final reloadChildren = Completer<List<FamilyScopeChild>>();
      when(() => repo.getChildren()).thenAnswer((_) => reloadChildren.future);
      bloc.add(const ParentLearningChildrenChanged());
      await Future<void>.delayed(Duration.zero);

      // Chọn An (chưa cache) trong lúc reload đang chờ
      final lateHub = Completer<ParentLearningHubData?>();
      when(
        () => repo.getLearningHubData('c1'),
      ).thenAnswer((_) => lateHub.future);
      bloc.add(const ParentLearningChildSelected('c1'));
      await Future<void>.delayed(Duration.zero);

      // Reload xong: An đã bị gỡ → fallback Bình
      reloadChildren.complete([_binh]);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.selectedChildId, 'c2');

      lateHub.complete(_anHub);
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.children.map((c) => c.id), ['c2']);
      expect(bloc.state.selectedChildId, 'c2');
      expect(bloc.state.hubData, _binhHub);
      await bloc.close();
    });
  });
}
