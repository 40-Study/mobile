import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

class _Repo extends Mock implements ParentTeacherContactsRepository {}

const _r1 = ParentTeacherContactsResult(
  totalCourses: 1,
  contacts: [ParentTeacherContact(id: 't1', name: 'Cô Hà')],
);
const _r2 = ParentTeacherContactsResult(totalCourses: 2);

void main() {
  group('ParentTeacherContactsCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    test('should emit loading then success', () async {
      when(
        () => repo.loadContacts(),
      ).thenAnswer((_) async => const Result.success(_r1));
      final cubit = ParentTeacherContactsCubit(repo);
      final states = <ParentTeacherContactsState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.load();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(states.map((s) => s.status), [
        ParentTeacherContactsStatus.loading,
        ParentTeacherContactsStatus.success,
      ]);
      expect(cubit.state.result, _r1);
    });

    test('should store failure', () async {
      when(
        () => repo.loadContacts(),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      final cubit = ParentTeacherContactsCubit(repo);
      await cubit.load();
      expect(cubit.state.status, ParentTeacherContactsStatus.failure);
      expect(cubit.state.failure, isA<NetworkFailure>());
    });

    test(
      'should refresh without full-screen loading when data exists',
      () async {
        when(
          () => repo.loadContacts(),
        ).thenAnswer((_) async => const Result.success(_r1));
        final cubit = ParentTeacherContactsCubit(repo);
        await cubit.load();
        when(
          () => repo.loadContacts(),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        final states = <ParentTeacherContactsState>[];
        final sub = cubit.stream.listen(states.add);
        await cubit.load();
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();
        expect(
          states.map((s) => s.status),
          isNot(contains(ParentTeacherContactsStatus.loading)),
        );
        expect(cubit.state.status, ParentTeacherContactsStatus.success);
        expect(cubit.state.result, _r1);
        expect(cubit.state.failure, isA<NetworkFailure>());
      },
    );

    test('should drop stale response', () async {
      final slow = Completer<ApiResult<ParentTeacherContactsResult>>();
      when(() => repo.loadContacts()).thenAnswer((_) => slow.future);
      final cubit = ParentTeacherContactsCubit(repo);
      final first = cubit.load();
      when(
        () => repo.loadContacts(),
      ).thenAnswer((_) async => const Result.success(_r2));
      await cubit.load();
      slow.complete(const Result.success(_r1));
      await first;
      expect(cubit.state.result, _r2);
    });
  });
}
