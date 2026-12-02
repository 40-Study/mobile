import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';

final _minh = FamilyScopeChild.sample(id: 'c1', name: 'Minh', className: '9A');
final _lan = FamilyScopeChild.sample(id: 'c2', name: 'Lan', className: '6B');

void main() {
  group('ParentChildScopeCubit', () {
    test('initial state should have no children and all-children scope', () {
      final state = ParentChildScopeCubit().state;
      expect(state.children, isEmpty);
      expect(state.selectedChildId, isNull);
      expect(state.singleChildId, isNull);
    });

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'childrenLoaded should keep all-children scope and default single child '
      'to the first child',
      build: ParentChildScopeCubit.new,
      act: (c) => c.childrenLoaded([_minh, _lan]),
      verify: (c) {
        expect(c.state.selectedChildId, isNull);
        expect(c.state.isAllChildren, isTrue);
        expect(c.state.singleChildId, 'c1');
      },
    );

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'childSelected should select a child and remember it as last child',
      build: ParentChildScopeCubit.new,
      seed: () => ParentChildScopeState(children: [_minh, _lan]),
      act: (c) => c.childSelected('c2'),
      verify: (c) {
        expect(c.state.selectedChildId, 'c2');
        expect(c.state.lastChildId, 'c2');
        expect(c.state.singleChild?.name, 'Lan');
      },
    );

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'switching back to all children should keep last child for '
      'single-child screens',
      build: ParentChildScopeCubit.new,
      seed: () => ParentChildScopeState(children: [_minh, _lan]),
      act: (c) => c
        ..childSelected('c2')
        ..childSelected(null),
      verify: (c) {
        expect(c.state.selectedChildId, isNull);
        expect(c.state.isAllChildren, isTrue);
        expect(c.state.singleChildId, 'c2');
      },
    );

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'childSelected should ignore an id that is not linked',
      build: ParentChildScopeCubit.new,
      seed: () => ParentChildScopeState(children: [_minh]),
      act: (c) => c.childSelected('ghost'),
      expect: () => <ParentChildScopeState>[],
    );

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'childrenLoaded should fall back to the first child when the selected '
      'child was unlinked',
      build: ParentChildScopeCubit.new,
      seed: () => ParentChildScopeState(
        children: [_minh, _lan],
        selectedChildId: 'c2',
        lastChildId: 'c2',
      ),
      act: (c) => c.childrenLoaded([_minh]),
      verify: (c) {
        expect(c.state.selectedChildId, 'c1');
        expect(c.state.lastChildId, isNull);
        expect(c.state.singleChildId, 'c1');
      },
    );

    blocTest<ParentChildScopeCubit, ParentChildScopeState>(
      'isAllChildren should be false with a single linked child',
      build: ParentChildScopeCubit.new,
      act: (c) => c.childrenLoaded([_minh]),
      verify: (c) {
        expect(c.state.isAllChildren, isFalse);
        expect(c.state.singleChildId, 'c1');
      },
    );
  });
}
