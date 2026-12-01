import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/friends/friend_relationship_cubit.dart';
import 'package:study/features/student/bloc/friends/friend_summary_cubit.dart';
import 'package:study/features/student/bloc/friends/friends_live_refresh.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

class _Repo extends Mock implements FriendsRepository {}

const _received = FriendChange(FriendChangeKind.requestReceived);

void main() {
  group('FriendsLiveRefresh', () {
    test('should forward realtime changes', () async {
      final source = StreamController<FriendChange>();
      addTearDown(source.close);
      final live = FriendsLiveRefresh(
        realtime: source.stream,
        pollInterval: null,
      );
      addTearDown(live.dispose);
      final got = <FriendChange>[];
      live.changes.listen(got.add);
      source.add(_received);
      await Future<void>.delayed(Duration.zero);
      expect(got, [_received]);
    });

    const resync = FriendChange(FriendChangeKind.resync);

    test('should resync on poll ticks', () async {
      final live = FriendsLiveRefresh(
        pollInterval: const Duration(milliseconds: 20),
        debounce: Duration.zero,
        minGap: Duration.zero,
      );
      final got = <FriendChange>[];
      live.changes.listen(got.add);
      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(got.length, greaterThanOrEqualTo(2));
      expect(got.toSet(), {resync});
      await live.dispose();
      final after = got.length;
      await Future<void>.delayed(const Duration(milliseconds: 50));
      // Dispose dừng poll
      expect(got.length, after);
    });

    test('should coalesce burst of resync requests', () async {
      final source = StreamController<FriendChange>();
      addTearDown(source.close);
      final live = FriendsLiveRefresh(
        realtime: source.stream,
        pollInterval: null,
        debounce: const Duration(milliseconds: 30),
        minGap: Duration.zero,
      );
      addTearDown(live.dispose);
      final got = <FriendChange>[];
      live.changes.listen(got.add);
      // Resume + nối lại WS cùng lúc
      live
        ..resumed()
        ..resumed();
      source.add(resync);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(got, isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(got, [resync]);
    });

    test('should skip resync right after load (min gap)', () async {
      var now = DateTime(2026, 12, 1, 8);
      final live = FriendsLiveRefresh(
        pollInterval: null,
        debounce: Duration.zero,
        minGap: const Duration(seconds: 10),
        now: () => now,
      );
      addTearDown(live.dispose);
      final got = <FriendChange>[];
      live.changes.listen(got.add);
      now = now.add(const Duration(seconds: 3));
      live.resumed();
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(got, isEmpty);
      now = now.add(const Duration(seconds: 8));
      live.resumed();
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(got, [resync]);
    });

    test('should not poll while inactive and resync once on return', () async {
      final live = FriendsLiveRefresh(
        pollInterval: const Duration(milliseconds: 20),
        debounce: Duration.zero,
        minGap: Duration.zero,
      );
      addTearDown(live.dispose);
      final got = <FriendChange>[];
      live.changes.listen(got.add);
      live
        ..setActive(false)
        ..resumed();
      await Future<void>.delayed(const Duration(milliseconds: 70));
      expect(got, isEmpty);
      live.setActive(true);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(got, [resync]);
    });
  });

  group('FriendSummaryCubit', () {
    test('should reload summary on each change', () async {
      final repo = _Repo();
      var count = 0;
      when(repo.summary).thenAnswer(
        (_) async => Result<FriendSummary, Failure>.success(
          FriendSummary(incomingRequests: ++count),
        ),
      );
      final changes = StreamController<FriendChange>();
      addTearDown(changes.close);
      final cubit = FriendSummaryCubit(repo, changes: changes.stream);
      addTearDown(cubit.close);
      await cubit.load();
      changes.add(_received);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.summary!.incomingRequests, 2);
      verify(repo.summary).called(2);
    });
  });

  group('FriendRelationshipCubit', () {
    late _Repo repo;
    late StreamController<FriendChange> changes;

    setUp(() {
      repo = _Repo();
      changes = StreamController<FriendChange>.broadcast();
      addTearDown(changes.close);
      when(() => repo.relationship('u1')).thenAnswer(
        (_) async => const Result.success(
          FriendRelationship(status: FriendRelationStatus.friends),
        ),
      );
    });

    test('should reload profile button on any friend change', () async {
      final cubit = FriendRelationshipCubit(
        repo,
        'u1',
        changes: changes.stream,
      );
      addTearDown(cubit.close);
      changes.add(_received);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.relation, FriendRelationStatus.friends);
      verify(() => repo.relationship('u1')).called(1);
    });

    test('should reload seeded button only for its own user', () async {
      final cubit = FriendRelationshipCubit(
        repo,
        'u1',
        initial: const FriendRelationship(
          status: FriendRelationStatus.pendingOut,
          requestId: 'r1',
        ),
        changes: changes.stream,
      );
      addTearDown(cubit.close);
      changes
        ..add(_received)
        ..add(const FriendChange(FriendChangeKind.resync))
        ..add(
          const FriendChange(FriendChangeKind.requestAccepted, userId: 'x'),
        );
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => repo.relationship(any()));

      changes.add(
        const FriendChange(FriendChangeKind.requestAccepted, userId: 'u1'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.relation, FriendRelationStatus.friends);
    });
  });
}
