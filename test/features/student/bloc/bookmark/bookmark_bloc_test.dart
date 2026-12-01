import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_event.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_state.dart';
import 'package:study/features/student/data/models/wishlist_item_model.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

class _WishlistRepository extends Mock implements WishlistRepository {}

WishlistItemModel _item(String courseId) => WishlistItemModel(
  id: 'w-$courseId',
  courseId: courseId,
  course: WishlistCourseModel(id: courseId, title: 'Course $courseId'),
);

void main() {
  group('BookmarkBloc', () {
    late _WishlistRepository repo;
    late StreamController<WishlistChange> changes;
    final a = _item('a');
    final b = _item('b');

    setUp(() {
      repo = _WishlistRepository();
      changes = StreamController<WishlistChange>.broadcast();
      when(() => repo.changes).thenAnswer((_) => changes.stream);
    });

    tearDown(() => changes.close());

    test('initial state should be BookmarkInitial', () {
      final bloc = BookmarkBloc(repo);
      addTearDown(bloc.close);
      expect(bloc.state, const BookmarkInitial());
    });

    blocTest<BookmarkBloc, BookmarkState>(
      'should load list from server wishlist',
      build: () {
        when(() => repo.getWishlist()).thenAnswer((_) async => [a, b]);
        return BookmarkBloc(repo);
      },
      act: (bloc) => bloc.add(const BookmarkStarted()),
      expect: () => [
        const BookmarkInProgress(),
        BookmarkSuccess(items: [a, b]),
      ],
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should emit failure with UnauthorizedFailure on 401',
      build: () {
        when(
          () => repo.getWishlist(),
        ).thenThrow(const WishlistException(WishlistErrorType.unauthorized));
        return BookmarkBloc(repo);
      },
      act: (bloc) => bloc.add(const BookmarkStarted()),
      expect: () => [
        const BookmarkInProgress(),
        BookmarkFailure(
          const WishlistException(WishlistErrorType.unauthorized).failure,
        ),
      ],
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should call DELETE and remove item optimistically',
      build: () {
        when(() => repo.remove(any())).thenAnswer((_) async {});
        return BookmarkBloc(repo);
      },
      seed: () => BookmarkSuccess(items: [a, b]),
      act: (bloc) => bloc.add(const BookmarkRemoved('a')),
      expect: () => [
        BookmarkSuccess(items: [b], pendingCourseIds: const {'a'}),
        BookmarkSuccess(items: [b]),
      ],
      verify: (_) => verify(() => repo.remove('a')).called(1),
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should rollback item at same position when DELETE fails',
      build: () {
        when(
          () => repo.remove(any()),
        ).thenThrow(const WishlistException(WishlistErrorType.network));
        return BookmarkBloc(repo);
      },
      seed: () => BookmarkSuccess(items: [a, b]),
      act: (bloc) => bloc.add(const BookmarkRemoved('a')),
      expect: () => [
        BookmarkSuccess(items: [b], pendingCourseIds: const {'a'}),
        BookmarkSuccess(
          items: [a, b],
          failure: const WishlistException(WishlistErrorType.network).failure,
        ),
      ],
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should ignore repeated remove while request is pending',
      build: () {
        final gate = Completer<void>();
        when(() => repo.remove(any())).thenAnswer((_) => gate.future);
        addTearDown(gate.complete);
        return BookmarkBloc(repo);
      },
      seed: () => BookmarkSuccess(items: [a, b]),
      act: (bloc) => bloc
        ..add(const BookmarkRemoved('a'))
        ..add(const BookmarkRemoved('a')),
      expect: () => [
        BookmarkSuccess(items: [b], pendingCourseIds: const {'a'}),
      ],
      verify: (_) => verify(() => repo.remove('a')).called(1),
    );

    for (final invalidation in ['remove', 'sync']) {
      test('should reload refresh invalidated by $invalidation', () async {
        final snapshot = Completer<List<WishlistItemModel>>();
        final refill = Completer<List<WishlistItemModel>>();
        final deleting = Completer<void>();
        var calls = 0;
        when(() => repo.getWishlist()).thenAnswer((_) {
          calls++;
          return calls == 1 ? snapshot.future : refill.future;
        });
        when(() => repo.remove('a')).thenAnswer((_) => deleting.future);
        final bloc = BookmarkBloc(repo);
        addTearDown(bloc.close);
        when(() => repo.getWishlist()).thenAnswer((_) async => [a, b]);
        bloc.add(const BookmarkStarted());
        await bloc.stream.firstWhere((s) => s is BookmarkSuccess);
        when(() => repo.getWishlist()).thenAnswer((_) {
          calls++;
          return calls == 1 ? snapshot.future : refill.future;
        });
        bloc.add(const BookmarkStarted());
        await Future<void>.delayed(Duration.zero);
        if (invalidation == 'remove') {
          bloc.add(const BookmarkRemoved('a'));
          await Future<void>.delayed(Duration.zero);
          deleting.complete();
        } else {
          changes.add(const WishlistChange('a', saved: false));
        }
        await Future<void>.delayed(Duration.zero);
        snapshot.complete([a, b]);
        await Future<void>.delayed(Duration.zero);
        expect(calls, 2);
        refill.complete([b, _item('new')]);
        await bloc.stream.firstWhere(
          (s) => s is BookmarkSuccess && s.items.length == 2,
        );
        expect((bloc.state as BookmarkSuccess).items.map((i) => i.courseId), [
          'b',
          'new',
        ]);
      });
    }

    test(
      'should defer refresh during remove and fetch after it finishes',
      () async {
        final deleting = Completer<void>();
        final loaded = Completer<void>();
        when(() => repo.remove('a')).thenAnswer((_) => deleting.future);
        when(() => repo.getWishlist()).thenAnswer((_) async => [a, b]);
        final bloc = BookmarkBloc(repo);
        addTearDown(bloc.close);
        bloc.add(const BookmarkStarted());
        await bloc.stream.firstWhere((s) => s is BookmarkSuccess);
        when(() => repo.getWishlist()).thenAnswer((_) async {
          loaded.complete();
          return [b, _item('new')];
        });
        bloc.add(const BookmarkRemoved('a'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const BookmarkStarted());
        await Future<void>.delayed(Duration.zero);
        expect(loaded.isCompleted, isFalse);
        deleting.complete();
        await loaded.future;
        await Future<void>.delayed(Duration.zero);
        expect((bloc.state as BookmarkSuccess).items.map((i) => i.courseId), [
          'b',
          'new',
        ]);
      },
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should drop item when another screen unsaves the course',
      build: () => BookmarkBloc(repo),
      seed: () => BookmarkSuccess(items: [a, b]),
      act: (_) => changes.add(const WishlistChange('a', saved: false)),
      expect: () => [
        BookmarkSuccess(items: [b]),
      ],
    );

    blocTest<BookmarkBloc, BookmarkState>(
      'should reload from server when another screen saves a new course',
      build: () {
        when(() => repo.getWishlist()).thenAnswer((_) async => [b, a]);
        return BookmarkBloc(repo);
      },
      seed: () => BookmarkSuccess(items: [a]),
      act: (_) => changes.add(const WishlistChange('b', saved: true)),
      expect: () => [
        BookmarkSuccess(items: [b, a]),
      ],
    );
  });
}
