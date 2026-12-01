import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/groups/group_detail_cubit.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

class _Repo extends Mock implements GroupsRepository {}

StudyGroup _group({
  GroupPrivacy privacy = GroupPrivacy.public,
  GroupRole? role,
  String? conversationId,
  String? pending,
  int count = 2,
}) => StudyGroup(
  id: 'g1',
  name: 'Nhóm Toán',
  slug: 'nhom-toan',
  privacy: privacy,
  memberCount: count,
  maxMembers: 10,
  myRole: role,
  conversationId: conversationId,
  pendingRequestId: pending,
);

GroupMember _member(String id, {GroupRole role = GroupRole.member}) =>
    GroupMember(userId: id, userName: 'u_$id', role: role);

ApiResult<GroupPage<T>> _page<T>(List<T> items, {int? total}) =>
    Result.success(GroupPage<T>(items: items, total: total ?? items.length));

const _ok = Result<void, Failure>.success(null);
const _exists = ServerFailure(
  statusCode: 400,
  code: 'GROUP_JOIN_REQUEST_EXISTS',
);
const _ownerLeave = ServerFailure(
  statusCode: 400,
  message: 'owner cannot leave the group, transfer ownership first',
);

void main() {
  late _Repo repo;

  setUpAll(() => registerFallbackValue(MyGroupsKind.joined));
  setUp(() => repo = _Repo());

  group('GroupDetailCubit', () {
    test('should load group and drop stale response', () async {
      final first = Completer<ApiResult<StudyGroup>>();
      var calls = 0;
      when(() => repo.getGroup('nhom-toan')).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.future
            : Future.value(Result.success(_group(count: 5)));
      });
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      final a = cubit.load();
      await cubit.load();
      first.complete(Result.success(_group(count: 1)));
      await a;
      expect(cubit.state.group!.memberCount, 5);
      expect(cubit.state.status, GroupDetailStatus.success);
    });

    test('should drop old group on 404 reload', () async {
      var calls = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) async => calls++ == 0
            ? Result.success(_group())
            : const Result.failure(ServerFailure(statusCode: 404)),
      );
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.load();
      expect(cubit.state.group, isNull);
      expect(cubit.state.status, GroupDetailStatus.failure);
    });

    test('should join public group once and reload membership', () async {
      final gate = Completer<ApiResult<GroupJoinOutcome>>();
      var loads = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) async => Result.success(
          loads++ == 0
              ? _group()
              : _group(role: GroupRole.member, conversationId: 'c1', count: 3),
        ),
      );
      when(
        () => repo.join('g1', message: any(named: 'message')),
      ).thenAnswer((_) => gate.future);
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      final join = cubit.join();
      // Bấm lặp khi đang chạy → bỏ qua
      await cubit.join();
      expect(cubit.state.running, GroupMembershipAction.join);
      gate.complete(const Result.success(GroupJoinOutcome.joined));
      await join;
      verify(() => repo.join('g1', message: null)).called(1);
      expect(cubit.state.outcome, GroupMembershipOutcome.joined);
      expect(cubit.state.group!.canOpenChat, isTrue);
      expect(cubit.state.running, isNull);
    });

    test('should stay busy until reload finishes after join', () async {
      final reload = Completer<ApiResult<StudyGroup>>();
      var loads = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) => loads++ == 0
            ? Future.value(Result.success(_group()))
            : reload.future,
      );
      when(
        () => repo.join('g1', message: any(named: 'message')),
      ).thenAnswer((_) async => const Result.success(GroupJoinOutcome.joined));
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      final join = cubit.join();
      await pumpEventQueue();
      // Đang reload, group vẫn chưa là member → bấm lại phải bị chặn
      expect(cubit.state.running, GroupMembershipAction.join);
      await cubit.join();
      reload.complete(Result.success(_group(role: GroupRole.member)));
      await join;
      verify(() => repo.join('g1', message: null)).called(1);
      expect(cubit.state.running, isNull);
    });

    test('should close quietly after leaving a secret group', () async {
      var loads = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) async => loads++ == 0
            ? Result.success(
                _group(privacy: GroupPrivacy.secret, role: GroupRole.member),
              )
            : const Result.failure(
                ServerFailure(statusCode: 404, message: 'group not found'),
              ),
      );
      when(() => repo.leave('g1')).thenAnswer((_) async => _ok);
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.leave();
      expect(cubit.state.closed, isTrue);
      expect(cubit.state.failure, isNull);
      expect(cubit.state.outcome, GroupMembershipOutcome.left);
    });

    test('should mark pending right after private join request', () async {
      final reload = Completer<ApiResult<StudyGroup>>();
      var loads = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) => loads++ == 0
            ? Future.value(
                Result.success(_group(privacy: GroupPrivacy.private)),
              )
            : reload.future,
      );
      when(
        () => repo.join('g1', message: 'xin vào'),
      ).thenAnswer((_) async => const Result.success(GroupJoinOutcome.pending));
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      final join = cubit.join(message: 'xin vào');
      await pumpEventQueue();
      expect(cubit.state.group!.hasPendingRequest, isTrue);
      expect(cubit.state.outcome, GroupMembershipOutcome.requested);
      reload.complete(
        Result.success(_group(privacy: GroupPrivacy.private, pending: 'r1')),
      );
      await join;
      expect(cubit.state.group!.pendingRequestId, 'r1');
    });

    blocTest<GroupDetailCubit, GroupDetailState>(
      'should report stale join failure and reload',
      setUp: () {
        when(() => repo.getGroup(any())).thenAnswer(
          (_) async => Result.success(_group(privacy: GroupPrivacy.private)),
        );
        when(
          () => repo.join(any(), message: any(named: 'message')),
        ).thenAnswer((_) async => const Result.failure(_exists));
      },
      build: () => GroupDetailCubit(repo, 'nhom-toan'),
      act: (c) async {
        await c.load();
        await c.join();
      },
      verify: (c) {
        expect(c.state.actionFailure, _exists);
        expect(c.state.actionSeq, 1);
        expect(c.state.running, isNull);
        verify(() => repo.getGroup(any())).called(2);
      },
    );

    blocTest<GroupDetailCubit, GroupDetailState>(
      'should surface owner cannot leave without reloading',
      setUp: () {
        when(() => repo.getGroup(any())).thenAnswer(
          (_) async => Result.success(_group(role: GroupRole.owner)),
        );
        when(
          () => repo.leave('g1'),
        ).thenAnswer((_) async => const Result.failure(_ownerLeave));
      },
      build: () => GroupDetailCubit(repo, 'nhom-toan'),
      act: (c) async {
        await c.load();
        await c.leave();
      },
      verify: (c) {
        expect(c.state.actionFailure, _ownerLeave);
        expect(c.state.group!.myRole, GroupRole.owner);
        verify(() => repo.getGroup(any())).called(1);
      },
    );

    test('should not call leave when viewer is not a member', () async {
      when(
        () => repo.getGroup(any()),
      ).thenAnswer((_) async => Result.success(_group()));
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.leave();
      verifyNever(() => repo.leave(any()));
    });

    test('should leave member group and reload', () async {
      var loads = 0;
      when(() => repo.getGroup(any())).thenAnswer(
        (_) async => Result.success(
          loads++ == 0 ? _group(role: GroupRole.member) : _group(),
        ),
      );
      when(() => repo.leave('g1')).thenAnswer((_) async => _ok);
      final cubit = GroupDetailCubit(repo, 'nhom-toan');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.leave();
      expect(cubit.state.outcome, GroupMembershipOutcome.left);
      expect(cubit.state.group!.isMember, isFalse);
    });
  });

  group('GroupDiscoverCubit', () {
    test('should debounce keyword and keep privacy filter', () async {
      when(
        () => repo.listGroups(
          page: any(named: 'page'),
          keyword: any(named: 'keyword'),
          privacy: any(named: 'privacy'),
        ),
      ).thenAnswer((_) async => _page([_group()]));
      final cubit = GroupDiscoverCubit(
        repo,
        debounce: const Duration(milliseconds: 20),
      );
      addTearDown(cubit.close);
      await cubit.privacyChanged(GroupPrivacy.private);
      cubit
        ..keywordChanged('t')
        ..keywordChanged('toán ');
      await Future<void>.delayed(const Duration(milliseconds: 60));
      verify(
        () => repo.listGroups(
          page: 1,
          keyword: '',
          privacy: GroupPrivacy.private,
        ),
      ).called(1);
      verify(
        () => repo.listGroups(
          page: 1,
          keyword: 'toán',
          privacy: GroupPrivacy.private,
        ),
      ).called(1);
      verifyNever(
        () => repo.listGroups(
          page: any(named: 'page'),
          keyword: 't',
          privacy: any(named: 'privacy'),
        ),
      );
      expect(cubit.state.isFiltered, isTrue);
    });

    test('should load next page and dedupe ids', () async {
      when(
        () => repo.listGroups(
          page: 1,
          keyword: any(named: 'keyword'),
          privacy: any(named: 'privacy'),
        ),
      ).thenAnswer((_) async => _page([_group()], total: 2));
      when(
        () => repo.listGroups(
          page: 2,
          keyword: any(named: 'keyword'),
          privacy: any(named: 'privacy'),
        ),
      ).thenAnswer((_) async => _page([_group()], total: 2));
      final cubit = GroupDiscoverCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.hasMore, isTrue);
      await cubit.loadMore();
      expect(cubit.state.items, hasLength(1));
      expect(cubit.state.page, 2);
    });
  });

  group('GroupMembersCubit', () {
    blocTest<GroupMembersCubit, GroupPagedState<GroupMember>>(
      'should remove member once and record action',
      setUp: () {
        when(
          () => repo.members('g1', page: any(named: 'page')),
        ).thenAnswer((_) async => _page([_member('a'), _member('b')]));
        when(() => repo.removeMember('g1', 'a')).thenAnswer((_) async => _ok);
      },
      build: () => GroupMembersCubit(repo, 'g1'),
      act: (c) async {
        await c.load();
        await Future.wait([c.remove('a'), c.remove('a')]);
      },
      verify: (c) {
        verify(() => repo.removeMember('g1', 'a')).called(1);
        expect(c.state.items.map((m) => m.userId), ['b']);
        expect(c.state.total, 1);
        expect(c.state.lastAction, GroupItemAction.remove);
      },
    );

    blocTest<GroupMembersCubit, GroupPagedState<GroupMember>>(
      'should keep member on permission failure',
      setUp: () {
        when(
          () => repo.members('g1', page: any(named: 'page')),
        ).thenAnswer((_) async => _page([_member('a')]));
        when(() => repo.banMember('g1', 'a')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(statusCode: 400, message: 'insufficient permissions'),
          ),
        );
      },
      build: () => GroupMembersCubit(repo, 'g1'),
      act: (c) async {
        await c.load();
        await c.ban('a');
      },
      verify: (c) {
        expect(c.state.items, hasLength(1));
        expect(c.state.actionSeq, 1);
        expect(c.state.busyIds, isEmpty);
      },
    );
  });

  group('GroupMembersCubit errors', () {
    test(
      'should keep member and refresh when viewer is no longer member',
      () async {
        when(
          () => repo.members('g1', page: any(named: 'page')),
        ).thenAnswer((_) async => _page([_member('a')]));
        when(() => repo.removeMember('g1', 'a')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(
              statusCode: 400,
              message: 'not a member of this group',
            ),
          ),
        );
        final cubit = GroupMembersCubit(repo, 'g1');
        addTearDown(cubit.close);
        await cubit.load();
        await cubit.remove('a');
        expect(cubit.state.items, hasLength(1));
        expect(cubit.state.actionSeq, 1);
        verify(() => repo.members('g1', page: 1)).called(2);
      },
    );

    test('should drop member when backend says member not found', () async {
      when(
        () => repo.members('g1', page: any(named: 'page')),
      ).thenAnswer((_) async => _page([_member('a')]));
      when(() => repo.banMember('g1', 'a')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 400, message: 'member not found'),
        ),
      );
      final cubit = GroupMembersCubit(repo, 'g1');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.ban('a');
      expect(cubit.state.items, isEmpty);
    });
  });

  group('GroupRequestsCubit', () {
    blocTest<GroupRequestsCubit, GroupPagedState<GroupJoinRequest>>(
      'should drop handled request when backend says not pending',
      setUp: () {
        when(
          () => repo.joinRequests('g1', page: any(named: 'page')),
        ).thenAnswer(
          (_) async => _page([const GroupJoinRequest(id: 'r1', userId: 'u1')]),
        );
        when(() => repo.approveRequest('g1', 'r1')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(statusCode: 400, message: 'request is not pending'),
          ),
        );
      },
      build: () => GroupRequestsCubit(repo, 'g1'),
      act: (c) async {
        await c.load();
        await c.approve('r1');
      },
      verify: (c) {
        expect(c.state.items, isEmpty);
        expect(c.state.actionFailure, isNotNull);
      },
    );
  });

  group('MyGroupsCubit', () {
    test('should fetch by kind', () async {
      when(
        () => repo.myGroups(MyGroupsKind.owned, page: 1),
      ).thenAnswer((_) async => _page([_group(role: GroupRole.owner)]));
      final cubit = MyGroupsCubit(repo, MyGroupsKind.owned);
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.items.single.myRole, GroupRole.owner);
      verifyNever(
        () => repo.myGroups(MyGroupsKind.joined, page: any(named: 'page')),
      );
    });
  });
}
