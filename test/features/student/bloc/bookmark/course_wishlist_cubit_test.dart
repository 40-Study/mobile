import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_state.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _WishlistRepository extends Mock implements WishlistRepository {}

void main() {
  group('CourseWishlistCubit', () {
    late _WishlistRepository repo;
    late StreamController<WishlistChange> changes;
    const loaded = CourseWishlistState(
      status: CourseWishlistStatus.success,
      savedIds: {'a'},
    );

    setUp(() {
      repo = _WishlistRepository();
      changes = StreamController<WishlistChange>.broadcast();
      when(() => repo.changes).thenAnswer((_) => changes.stream);
    });

    tearDown(() => changes.close());

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should load saved ids from server',
      build: () {
        when(() => repo.getWishlistIds()).thenAnswer((_) async => {'a'});
        return CourseWishlistCubit(repo);
      },
      act: (c) => c.load(),
      expect: () => [
        const CourseWishlistState(status: CourseWishlistStatus.loading),
        loaded,
      ],
    );

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should prevent toggling when the wishlist IDs are unknown',
      build: () {
        when(() => repo.getWishlistIds())
            .thenThrow(const WishlistException(WishlistErrorType.network));
        return CourseWishlistCubit(repo);
      },
      act: (cubit) async {
        await cubit.load();
        await cubit.toggle('a');
      },
      expect: () => [
        const CourseWishlistState(status: CourseWishlistStatus.loading),
        CourseWishlistState(
          status: CourseWishlistStatus.failure,
          failure: const WishlistException(WishlistErrorType.network).failure,
        ),
      ],
      verify: (_) {
        verifyNever(() => repo.add(any()));
        verifyNever(() => repo.remove(any()));
      },
    );

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should POST and keep heart filled on success',
      build: () {
        when(() => repo.add(any())).thenAnswer((_) async {});
        return CourseWishlistCubit(repo);
      },
      seed: () => loaded,
      act: (c) => c.toggle('b'),
      expect: () => [
        loaded.copyWith(savedIds: {'a', 'b'}, pendingIds: {'b'}),
        loaded.copyWith(savedIds: {'a', 'b'}),
      ],
      verify: (_) => verify(() => repo.add('b')).called(1),
    );

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should rollback and expose error when DELETE fails with 401',
      build: () {
        when(() => repo.remove(any()))
            .thenThrow(const WishlistException(WishlistErrorType.unauthorized));
        return CourseWishlistCubit(repo);
      },
      seed: () => loaded,
      act: (c) => c.toggle('a'),
      expect: () => [
        loaded.copyWith(savedIds: {}, pendingIds: {'a'}),
        loaded.copyWith(
          failure: const WishlistException(WishlistErrorType.unauthorized)
              .failure,
        ),
      ],
    );

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should ignore repeated taps while pending',
      build: () {
        final gate = Completer<void>();
        when(() => repo.add(any())).thenAnswer((_) => gate.future);
        addTearDown(gate.complete);
        return CourseWishlistCubit(repo);
      },
      seed: () => loaded,
      act: (c) => c
        ..toggle('b')
        ..toggle('b'),
      expect: () => [
        loaded.copyWith(savedIds: {'a', 'b'}, pendingIds: {'b'}),
      ],
      verify: (_) => verify(() => repo.add('b')).called(1),
    );

    blocTest<CourseWishlistCubit, CourseWishlistState>(
      'should sync heart when course detail changes wishlist',
      build: () => CourseWishlistCubit(repo),
      seed: () => loaded,
      act: (_) => changes.add(const WishlistChange('a', saved: false)),
      expect: () => [loaded.copyWith(savedIds: {})],
    );
  });
}
