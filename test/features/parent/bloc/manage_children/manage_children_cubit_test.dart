import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_state.dart';

class _Auth extends Mock implements AuthRepository {}

const _an = UserModel(id: 'c1', email: 'an@example.com');
const _binh = UserModel(id: 'c2', email: 'binh@example.com');

bool? _changedOf(ManageChildrenState s) =>
    s is ManageChildrenSuccess ? s.childrenChanged : null;

void main() {
  group('ManageChildrenCubit', () {
    late _Auth auth;

    setUp(() => auth = _Auth());

    blocTest<ManageChildrenCubit, ManageChildrenState>(
      'should not flag change when refresh returns same children',
      setUp: () =>
          when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]),
      build: () => ManageChildrenCubit(auth),
      act: (cubit) async {
        await cubit.loadChildren();
        await cubit.refresh();
      },
      verify: (cubit) => expect(_changedOf(cubit.state), isFalse),
    );

    blocTest<ManageChildrenCubit, ManageChildrenState>(
      'should flag change when a child is removed',
      setUp: () {
        var calls = 0;
        when(
          () => auth.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an, _binh] : [_binh]);
      },
      build: () => ManageChildrenCubit(auth),
      act: (cubit) async {
        await cubit.loadChildren();
        await cubit.refresh();
      },
      verify: (cubit) => expect(_changedOf(cubit.state), isTrue),
    );

    blocTest<ManageChildrenCubit, ManageChildrenState>(
      'should flag change when a new child accepted the link',
      setUp: () {
        var calls = 0;
        when(
          () => auth.getChildren(),
        ).thenAnswer((_) async => calls++ == 0 ? [_an] : [_an, _binh]);
      },
      build: () => ManageChildrenCubit(auth),
      act: (cubit) async {
        await cubit.loadChildren();
        await cubit.refresh();
      },
      verify: (cubit) => expect(_changedOf(cubit.state), isTrue),
    );

    test('should drop stale load response when refresh overlaps', () async {
      final first = Completer<List<UserModel>>();
      final second = Completer<List<UserModel>>();
      final calls = [first, second];
      when(
        () => auth.getChildren(),
      ).thenAnswer((_) => calls.removeAt(0).future);
      final cubit = ManageChildrenCubit(auth);

      final a = cubit.loadChildren();
      final b = cubit.refresh();
      second.complete([_binh]);
      await b;
      first.complete([_an, _binh]);
      await a;

      final state = cubit.state as ManageChildrenSuccess;
      expect(state.children, [_binh]);
      await cubit.close();
    });

    test('should not emit after close when load resolves late', () async {
      final pending = Completer<List<UserModel>>();
      when(() => auth.getChildren()).thenAnswer((_) => pending.future);
      final cubit = ManageChildrenCubit(auth);

      final load = cubit.loadChildren();
      await cubit.close();
      pending.complete([_an]);

      await expectLater(load, completes);
    });
  });
}
