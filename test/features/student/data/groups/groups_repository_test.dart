import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/groups/group_errors.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_api_client.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

import '../../../../integration/student/support/student_it_harness.dart';

Map<String, Object?> _group(
  String id, {
  Map<String, Object?> extra = const {},
}) => {
  'id': id,
  'name': 'Nhóm $id',
  'slug': 'nhom-$id',
  'privacy': 'PUBLIC',
  'type': 'STUDY_GROUP',
  'member_count': 3,
  'max_members': 50,
  ...extra,
};

const _g1 = '00000000-0000-4000-8000-000000000001';
const _g2 = '00000000-0000-4000-8000-000000000002';
const _u1 = '00000000-0000-4000-8000-000000000011';
const _u2 = '00000000-0000-4000-8000-000000000012';
const _r1 = '00000000-0000-4000-8000-000000000021';
const _r2 = '00000000-0000-4000-8000-000000000022';
const _owner = '00000000-0000-4000-8000-000000000090';
const _notBanned = '00000000-0000-4000-8000-000000000091';

void main() {
  group('GroupsRepositoryImpl', () {
    late FakeBackend backend;
    late GroupsRepositoryImpl repo;

    setUp(() {
      backend = FakeBackend();
      final dio = fakeDio(backend);
      addTearDown(dio.close);
      repo = GroupsRepositoryImpl(GroupsApiClient(dio));
    });

    test('should send keyword/privacy/page and parse groups', () async {
      backend.reply(
        'GET',
        '/api/groups',
        200,
        ok({
          'groups': [
            _group('1'),
            {'id': 'bad'},
          ],
          'total_count': 41,
          'page': 2,
        }),
      );
      final result = await repo.listGroups(
        page: 2,
        keyword: '  toán ',
        privacy: GroupPrivacy.private,
      );
      final q = backend.callsTo('GET', '/api/groups').single.queryParameters;
      expect(q['keyword'], 'toán');
      expect(q['privacy'], 'PRIVATE');
      expect(q['page'], 2);
      expect(q['limit'], groupPageSize);
      final page = result.valueOrNull!;
      expect(page.items.map((g) => g.id), ['1']);
      expect(page.total, 41);
      expect(page.items.single.type, GroupType.study);
    });

    test('should omit empty keyword and never send SECRET filter', () async {
      backend.reply('GET', '/api/groups', 200, ok({'groups': null}));
      final result = await repo.listGroups(
        keyword: '  ',
        privacy: GroupPrivacy.secret,
      );
      final q = backend.callsTo('GET', '/api/groups').single.queryParameters;
      expect(q.containsKey('keyword'), isFalse);
      expect(q.containsKey('privacy'), isFalse);
      expect(result.valueOrNull!.items, isEmpty);
    });

    test('should call joined or owned endpoint by kind', () async {
      backend
        ..reply('GET', '/api/groups/me/joined', 200, ok({'groups': <Object>[]}))
        ..reply('GET', '/api/groups/me/owned', 200, ok({'groups': <Object>[]}));
      await repo.myGroups(MyGroupsKind.joined);
      await repo.myGroups(MyGroupsKind.owned, page: 3);
      expect(backend.callsTo('GET', '/api/groups/me/joined'), hasLength(1));
      final owned = backend.callsTo('GET', '/api/groups/me/owned').single;
      expect(owned.queryParameters['page'], 3);
    });

    test(
      'should parse role, conversation id and pending request of detail',
      () async {
        backend
          ..reply(
            'GET',
            '/api/groups/nhom-1',
            200,
            ok(
              _group(
                '1',
                extra: {
                  'my_role': 'ADMIN',
                  'conversation': {'id': 'conv-1'},
                },
              ),
            ),
          )
          ..reply(
            'GET',
            '/api/groups/nhom-2',
            200,
            ok(
              _group(
                '2',
                extra: {
                  'privacy': 'PRIVATE',
                  'my_join_request': {'id': 'req-9', 'status': 'PENDING'},
                },
              ),
            ),
          );
        final member = (await repo.getGroup('nhom-1')).valueOrNull!;
        expect(member.myRole, GroupRole.admin);
        expect(member.conversationId, 'conv-1');
        expect(member.canOpenChat, isTrue);
        final outsider = (await repo.getGroup('nhom-2')).valueOrNull!;
        expect(outsider.isMember, isFalse);
        expect(outsider.hasPendingRequest, isTrue);
        expect(outsider.canSeeMembers, isFalse);
        expect(outsider.canOpenChat, isFalse);
      },
    );

    test('should send trimmed join message and parse outcome', () async {
      backend.reply(
        'POST',
        '/api/groups/$_g1/join',
        200,
        ok({'status': 'pending', 'request_id': _r1}),
      );
      final result = await repo.join(_g1, message: '  cho em vào ');
      expect(result.valueOrNull, GroupJoinOutcome.pending);
      final body = backend.callsTo('POST', '/api/groups/$_g1/join').single.data;
      expect(body, {'message': 'cho em vào'});
    });

    test('should map join error code to group error kind', () async {
      backend.reply(
        'POST',
        '/api/groups/$_g1/join',
        400,
        err('GROUP_FULL', 'group is full'),
      );
      final failure = (await repo.join(_g1)).errorOrNull!;
      expect(failure.groupError, GroupErrorKind.full);
    });

    test('should map owner leave message without code', () async {
      backend.reply('POST', '/api/groups/$_g1/leave', 400, {
        'message': 'owner cannot leave the group, transfer ownership first',
      });
      final failure = (await repo.leave(_g1)).errorOrNull!;
      expect(failure.groupError, GroupErrorKind.ownerCannotLeave);
      expect(failure.isGroupStale, isFalse);
    });

    test('should map 404 detail and 403 members', () async {
      backend
        ..reply('GET', '/api/groups/x', 404, {'message': 'group not found'})
        ..reply('GET', '/api/groups/$_g1/members', 403, {
          'message': 'insufficient permissions',
          'code': 'ERR_FORBIDDEN',
        });
      expect(
        (await repo.getGroup('x')).errorOrNull!.groupError,
        GroupErrorKind.notFound,
      );
      expect(
        (await repo.members(_g1)).errorOrNull!.groupError,
        GroupErrorKind.forbidden,
      );
    });

    test('should parse members with anonymous hidden profile', () async {
      backend.reply(
        'GET',
        '/api/groups/$_g1/members',
        200,
        ok({
          'members': [
            {
              'user_id': _u1,
              'user_name': 'an',
              'full_name': 'An',
              'role': 'OWNER',
            },
            {'user_id': _u2, 'user_name': '', 'full_name': 'Học viên'},
          ],
          'total_count': 2,
        }),
      );
      final members = (await repo.members(_g1)).valueOrNull!.items;
      expect(members.first.role, GroupRole.owner);
      expect(members.last.isAnonymous, isTrue);
      expect(members.last.role, GroupRole.member);
    });

    test('should hit admin endpoints with reject reason', () async {
      backend
        ..reply('DELETE', '/api/groups/$_g1/members/$_u1', 200, ok(null))
        ..reply('POST', '/api/groups/$_g1/members/$_u2/ban', 200, ok(null))
        ..reply('POST', '/api/groups/$_g1/requests/$_r1/approve', 200, ok(null))
        ..reply('POST', '/api/groups/$_g1/requests/$_r2/reject', 200, ok(null));
      expect((await repo.removeMember(_g1, _u1)).isSuccess, isTrue);
      expect((await repo.banMember(_g1, _u2)).isSuccess, isTrue);
      expect((await repo.approveRequest(_g1, _r1)).isSuccess, isTrue);
      expect(
        (await repo.rejectRequest(_g1, _r2, reason: ' spam ')).isSuccess,
        isTrue,
      );
      final reject = backend
          .callsTo('POST', '/api/groups/$_g1/requests/$_r2/reject')
          .single;
      expect(reject.data, {'reason': 'spam'});
    });

    test(
      'should fail fast on empty or non-uuid id without calling backend',
      () async {
        expect((await repo.leave('  ')).errorOrNull, isA<ServerFailure>());
        expect(
          (await repo.leave('../x')).errorOrNull!.groupError,
          GroupErrorKind.notFound,
        );
        expect((await repo.removeMember(_g1, 'abc')).isFailure, isTrue);
        expect((await repo.approveRequest('g1', _r1)).isFailure, isTrue);
        expect((await repo.deleteGroup('nhom-1')).isFailure, isTrue);
        expect(backend.requests, isEmpty);
      },
    );

    test('should map network error', () async {
      backend.failNetwork('GET', '/api/groups');
      final failure = (await repo.listGroups()).errorOrNull!;
      expect(failure.groupError, GroupErrorKind.network);
    });

    test('should send create payload and parse new group', () async {
      backend.reply(
        'POST',
        '/api/groups',
        201,
        ok(_group('n', extra: {'my_role': 'OWNER'})),
      );
      final result = await repo.createGroup(
        const GroupDraft(
          name: '  Nhóm mới ',
          privacy: GroupPrivacy.secret,
          type: GroupType.course,
          maxMembers: 30,
        ),
      );
      expect(result.valueOrNull!.myRole, GroupRole.owner);
      expect(backend.callsTo('POST', '/api/groups').single.data, {
        'name': 'Nhóm mới',
        'privacy': 'SECRET',
        'type': 'COURSE_GROUP',
        'max_members': 30,
      });
    });

    test('should send only changed fields on update', () async {
      const group = StudyGroup(
        id: _g1,
        name: 'Cũ',
        slug: 's',
        privacy: GroupPrivacy.public,
        description: 'mô tả',
        maxMembers: 50,
      );
      backend.reply('PUT', '/api/groups/$_g1', 200, ok(_group(_g1)));
      final same = await repo.updateGroup(
        group,
        const GroupDraft(name: 'Cũ', description: 'mô tả', maxMembers: 50),
      );
      expect(same.valueOrNull, group);
      expect(backend.requests, isEmpty);
      await repo.updateGroup(
        group,
        const GroupDraft(
          name: 'Mới',
          description: 'mô tả',
          privacy: GroupPrivacy.private,
          maxMembers: 50,
        ),
      );
      expect(backend.callsTo('PUT', '/api/groups/$_g1').single.data, {
        'name': 'Mới',
        'privacy': 'PRIVATE',
      });
    });

    test('should parse invite result and 403 all-rejected body', () async {
      backend.reply(
        'POST',
        '/api/groups/$_g1/members/invite',
        200,
        ok({
          'invited': ['a'],
          'rejected': [
            {'user_id': 'b', 'code': 'GROUP_ALREADY_MEMBER'},
          ],
        }),
      );
      final r = (await repo.invite(_g1, ['a', ' b', 'a'])).valueOrNull!;
      expect(r.invited, ['a']);
      expect(r.rejected, {'b': 'GROUP_ALREADY_MEMBER'});
      expect(
        backend.callsTo('POST', '/api/groups/$_g1/members/invite').single.data,
        {
          'user_ids': ['a', 'b'],
        },
      );

      backend.reply('POST', '/api/groups/$_g2/members/invite', 403, {
        'code': 'GROUP_INVITE_NOT_ALLOWED',
        'message': 'x',
        'data': {
          'invited': <Object>[],
          'rejected': [
            {'user_id': 'c', 'code': 'GROUP_INVITE_NOT_ALLOWED'},
          ],
        },
      });
      final denied = (await repo.invite(_g2, ['c'])).valueOrNull!;
      expect(denied.rejected, {'c': 'GROUP_INVITE_NOT_ALLOWED'});
    });

    test('should reject invite over limit without calling backend', () async {
      final ids = [for (var i = 0; i <= groupInviteMax; i++) 'u$i'];
      final result = await repo.invite(_g1, ids);
      expect(result.errorOrNull!.groupError, GroupErrorKind.validation);
      expect(backend.requests, isEmpty);
    });

    test('should send role, unban, delete and banned status', () async {
      backend
        ..reply('PUT', '/api/groups/$_g1/members/$_u1/role', 200, ok(null))
        ..reply('POST', '/api/groups/$_g1/members/$_u2/unban', 200, ok(null))
        ..reply('DELETE', '/api/groups/$_g1', 200, {'message': 'ok'})
        ..reply(
          'GET',
          '/api/groups/$_g1/members',
          200,
          ok({'members': <Object>[]}),
        );
      expect(
        (await repo.updateRole(_g1, _u1, GroupRole.moderator)).isSuccess,
        isTrue,
      );
      expect(
        backend
            .callsTo('PUT', '/api/groups/$_g1/members/$_u1/role')
            .single
            .data,
        {'role': 'MODERATOR'},
      );
      expect(
        (await repo.updateRole(_g1, _u1, GroupRole.owner)).isFailure,
        isTrue,
      );
      expect(
        backend.callsTo('PUT', '/api/groups/$_g1/members/$_u1/role'),
        hasLength(1),
      );
      expect((await repo.unbanMember(_g1, _u2)).isSuccess, isTrue);
      expect((await repo.deleteGroup(_g1)).isSuccess, isTrue);
      await repo.members(_g1, banned: true);
      expect(
        backend
            .callsTo('GET', '/api/groups/$_g1/members')
            .single
            .queryParameters['status'],
        'BANNED',
      );
    });

    test('should map role/unban message errors', () async {
      backend
        ..reply('PUT', '/api/groups/$_g1/members/$_owner/role', 400, {
          'message': 'cannot change owner role',
        })
        ..reply('POST', '/api/groups/$_g1/members/$_notBanned/unban', 400, {
          'message': 'member is not banned',
        });
      expect(
        (await repo.updateRole(
          _g1,
          _owner,
          GroupRole.member,
        )).errorOrNull!.groupError,
        GroupErrorKind.cannotTargetOwner,
      );
      expect(
        (await repo.unbanMember(_g1, _notBanned)).errorOrNull!.groupError,
        GroupErrorKind.memberNotBanned,
      );
    });

    test('should cancel join request and map not-found code', () async {
      backend.reply('DELETE', '/api/groups/$_g1/join-request', 200, {
        'message': 'Join request cancelled',
      });
      expect((await repo.cancelJoinRequest(_g1)).isSuccess, isTrue);
      expect(
        backend.callsTo('DELETE', '/api/groups/$_g1/join-request'),
        hasLength(1),
      );

      backend.reply(
        'DELETE',
        '/api/groups/$_g2/join-request',
        404,
        err('GROUP_JOIN_REQUEST_NOT_FOUND', 'join request not found'),
      );
      final failure = (await repo.cancelJoinRequest(_g2)).errorOrNull!;
      expect(failure.groupError, GroupErrorKind.requestNotFound);
      expect(failure.isGroupStale, isTrue);
      // id hỏng → không gọi API
      expect((await repo.cancelJoinRequest('bad')).isFailure, isTrue);
      expect(
        backend.callsTo('DELETE', '/api/groups/bad/join-request'),
        isEmpty,
      );
    });
  });

  group('groupErrorOf', () {
    // Message cố ý lệch để chắc chắn map theo `code`, không theo câu
    const cases = <String, GroupErrorKind>{
      'GROUP_NOT_FOUND': GroupErrorKind.notFound,
      'GROUP_NOT_MEMBER': GroupErrorKind.notMember,
      'ERR_FORBIDDEN': GroupErrorKind.forbidden,
      'GROUP_OWNER_CANNOT_LEAVE': GroupErrorKind.ownerCannotLeave,
      'GROUP_MEMBER_NOT_FOUND': GroupErrorKind.memberGone,
      'GROUP_OWNER_ROLE_LOCKED': GroupErrorKind.cannotTargetOwner,
      'GROUP_CANNOT_REMOVE_OWNER': GroupErrorKind.cannotTargetOwner,
      'GROUP_CANNOT_BAN_OWNER': GroupErrorKind.cannotTargetOwner,
      'GROUP_MEMBER_NOT_BANNED': GroupErrorKind.memberNotBanned,
      'GROUP_JOIN_REQUEST_NOT_FOUND': GroupErrorKind.requestNotFound,
      'GROUP_JOIN_REQUEST_NOT_PENDING': GroupErrorKind.requestGone,
      'ERR_VALIDATION': GroupErrorKind.validation,
      'GROUP_ALREADY_MEMBER': GroupErrorKind.alreadyMember,
      'GROUP_BANNED': GroupErrorKind.banned,
      'GROUP_FULL': GroupErrorKind.full,
      'GROUP_JOIN_REQUEST_EXISTS': GroupErrorKind.requestExists,
      'GROUP_INVITE_NOT_ALLOWED': GroupErrorKind.inviteNotAllowed,
      'ERR_INTERNAL': GroupErrorKind.unknown,
    };
    for (final entry in cases.entries) {
      test('should map ${entry.key} by code', () {
        final failure = ServerFailure(
          statusCode: 400,
          code: entry.key,
          message: 'group is full',
        );
        expect(groupErrorOf(failure), entry.value);
      });
    }
  });
}
