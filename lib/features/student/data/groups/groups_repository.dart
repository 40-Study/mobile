import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_api_client.dart';
import 'package:study/features/student/data/messages/message_models.dart'
    show isUuid;

/// Nguồn danh sách "Nhóm của tôi".
enum MyGroupsKind { joined, owned }

/// Nhóm học tập; không cache để quyền/thành viên luôn theo server.
abstract class GroupsRepository {
  Future<ApiResult<GroupPage<StudyGroup>>> listGroups({
    int page = 1,
    String? keyword,
    GroupPrivacy? privacy,
  });

  Future<ApiResult<GroupPage<StudyGroup>>> myGroups(
    MyGroupsKind kind, {
    int page = 1,
  });

  Future<ApiResult<StudyGroup>> getGroup(String slug);

  /// [message] chỉ dùng cho nhóm cần duyệt.
  Future<ApiResult<GroupJoinOutcome>> join(String groupId, {String? message});

  Future<ApiResult<void>> leave(String groupId);

  /// Huỷ yêu cầu xin vào đang chờ (PRIVATE/SECRET).
  Future<ApiResult<void>> cancelJoinRequest(String groupId);

  /// [banned] = danh sách bị cấm (OWNER/ADMIN).
  Future<ApiResult<GroupPage<GroupMember>>> members(
    String groupId, {
    int page = 1,
    bool banned = false,
  });

  Future<ApiResult<StudyGroup>> createGroup(GroupDraft draft);

  /// Không có gì đổi → trả lại [group], không gọi API.
  Future<ApiResult<StudyGroup>> updateGroup(StudyGroup group, GroupDraft draft);

  Future<ApiResult<void>> deleteGroup(String groupId);

  Future<ApiResult<GroupInviteResult>> invite(
    String groupId,
    List<String> userIds,
  );

  Future<ApiResult<void>> updateRole(
    String groupId,
    String userId,
    GroupRole role,
  );

  Future<ApiResult<void>> unbanMember(String groupId, String userId);

  Future<ApiResult<void>> removeMember(String groupId, String userId);

  Future<ApiResult<void>> banMember(String groupId, String userId);

  Future<ApiResult<GroupPage<GroupJoinRequest>>> joinRequests(
    String groupId, {
    int page = 1,
  });

  Future<ApiResult<void>> approveRequest(String groupId, String requestId);

  Future<ApiResult<void>> rejectRequest(
    String groupId,
    String requestId, {
    String? reason,
  });
}

class GroupsRepositoryImpl implements GroupsRepository {
  GroupsRepositoryImpl(this._api);

  final GroupsApiClient _api;

  static const _notFound = ServerFailure(statusCode: 404);

  @override
  Future<ApiResult<GroupPage<StudyGroup>>> listGroups({
    int page = 1,
    String? keyword,
    GroupPrivacy? privacy,
  }) => _guard(() async {
    final kw = keyword?.trim();
    final res = await _api.listGroups(
      keyword: kw == null || kw.isEmpty ? null : kw,
      // SECRET không bao giờ có trong danh sách công khai
      privacy: privacy == GroupPrivacy.secret ? null : privacy?.apiValue,
      page: page,
      limit: groupPageSize,
    );
    return _parse(
      res.data,
      (d) => GroupPage.tryParse(d, 'groups', StudyGroup.tryParse),
    );
  });

  @override
  Future<ApiResult<GroupPage<StudyGroup>>> myGroups(
    MyGroupsKind kind, {
    int page = 1,
  }) => _guard(() async {
    final res = switch (kind) {
      MyGroupsKind.joined => await _api.joinedGroups(
        page: page,
        limit: groupPageSize,
      ),
      MyGroupsKind.owned => await _api.ownedGroups(
        page: page,
        limit: groupPageSize,
      ),
    };
    return _parse(
      res.data,
      (d) => GroupPage.tryParse(d, 'groups', StudyGroup.tryParse),
    );
  });

  @override
  Future<ApiResult<StudyGroup>> getGroup(String slug) =>
      _withId(slug, uuid: false, (s) async {
        final res = await _api.getGroup(Uri.encodeComponent(s));
        return _parse(res.data, StudyGroup.tryParse);
      });

  @override
  Future<ApiResult<GroupJoinOutcome>> join(String groupId, {String? message}) =>
      _withId(groupId, (id) async {
        final msg = message?.trim();
        final res = await _api.join(id, {
          if (msg != null && msg.isNotEmpty) 'message': msg,
        });
        return _parse(res.data, GroupJoinOutcome.tryParse);
      });

  @override
  Future<ApiResult<void>> leave(String groupId) => _withId(groupId, (id) async {
    await _api.leave(id);
    return const Result.success(null);
  });

  @override
  Future<ApiResult<void>> cancelJoinRequest(String groupId) =>
      _withId(groupId, (id) async {
        await _api.cancelJoinRequest(id);
        return const Result.success(null);
      });

  @override
  Future<ApiResult<GroupPage<GroupMember>>> members(
    String groupId, {
    int page = 1,
    bool banned = false,
  }) => _withId(groupId, (id) async {
    final res = await _api.members(
      id,
      page: page,
      limit: groupPageSize,
      status: banned ? 'BANNED' : null,
    );
    return _parse(
      res.data,
      (d) => GroupPage.tryParse(d, 'members', GroupMember.tryParse),
    );
  });

  @override
  Future<ApiResult<StudyGroup>> createGroup(GroupDraft draft) =>
      _guard(() async {
        final res = await _api.createGroup(draft.toCreateJson());
        return _parse(res.data, StudyGroup.tryParse);
      });

  @override
  Future<ApiResult<StudyGroup>> updateGroup(
    StudyGroup group,
    GroupDraft draft,
  ) {
    final patch = draft.toUpdateJson(group);
    if (patch.isEmpty) return Future.value(Result.success(group));
    return _withId(group.id, (id) async {
      final res = await _api.updateGroup(id, patch);
      return _parse(res.data, StudyGroup.tryParse);
    });
  }

  @override
  Future<ApiResult<void>> deleteGroup(String groupId) =>
      _withId(groupId, (id) async {
        await _api.deleteGroup(id);
        return const Result.success(null);
      });

  @override
  Future<ApiResult<GroupInviteResult>> invite(
    String groupId,
    List<String> userIds,
  ) {
    final ids = {
      for (final u in userIds)
        if (u.trim().isNotEmpty) u.trim(),
    }.toList();
    if (ids.isEmpty || ids.length > groupInviteMax) {
      return Future.value(
        const Result.failure(
          ServerFailure(statusCode: 400, code: 'ERR_VALIDATION'),
        ),
      );
    }
    return _withId(groupId, (id) async {
      try {
        final res = await _api.invite(id, {'user_ids': ids});
        return _parse(res.data, GroupInviteResult.tryParse);
      } on DioException catch (e) {
        // 403 vẫn kèm `data` (mọi người bị từ chối) → hiện từng lý do
        final body = e.response?.data;
        if (e.response?.statusCode == 403 &&
            body is Map &&
            body['code'] == 'GROUP_INVITE_NOT_ALLOWED') {
          final parsed = GroupInviteResult.tryParse(body['data']);
          if (parsed != null) return Result.success(parsed);
        }
        rethrow;
      }
    });
  }

  @override
  Future<ApiResult<void>> updateRole(
    String groupId,
    String userId,
    GroupRole role,
  ) {
    // OWNER không gán được qua API này
    if (role == GroupRole.owner) {
      return Future.value(
        const Result.failure(
          ServerFailure(statusCode: 400, code: 'ERR_VALIDATION'),
        ),
      );
    }
    return _withIds(
      groupId,
      userId,
      (g, u) => _api.updateRole(g, u, {'role': role.apiValue}),
    );
  }

  @override
  Future<ApiResult<void>> unbanMember(String groupId, String userId) =>
      _withIds(groupId, userId, _api.unbanMember);

  @override
  Future<ApiResult<void>> removeMember(String groupId, String userId) =>
      _withIds(groupId, userId, _api.removeMember);

  @override
  Future<ApiResult<void>> banMember(String groupId, String userId) =>
      _withIds(groupId, userId, _api.banMember);

  @override
  Future<ApiResult<GroupPage<GroupJoinRequest>>> joinRequests(
    String groupId, {
    int page = 1,
  }) => _withId(groupId, (id) async {
    final res = await _api.joinRequests(id, page: page, limit: groupPageSize);
    return _parse(
      res.data,
      (d) => GroupPage.tryParse(d, 'requests', GroupJoinRequest.tryParse),
    );
  });

  @override
  Future<ApiResult<void>> approveRequest(String groupId, String requestId) =>
      _withIds(groupId, requestId, _api.approveRequest);

  @override
  Future<ApiResult<void>> rejectRequest(
    String groupId,
    String requestId, {
    String? reason,
  }) {
    final r = reason?.trim();
    return _withIds(
      groupId,
      requestId,
      (g, q) => _api.rejectRequest(g, q, {
        if (r != null && r.isNotEmpty) 'reason': r,
      }),
    );
  }

  // Body chuẩn `{data: ...}`; sai format → UnknownFailure
  ApiResult<T> _parse<T>(Object? body, T? Function(Object?) parse) {
    final value = parse(body is Map ? body['data'] : null);
    if (value == null) {
      return const Result.failure(UnknownFailure('Invalid group data'));
    }
    return Result.success(value);
  }

  // id sai định dạng → 404 sớm, không ghép chuỗi lạ vào path
  Future<ApiResult<T>> _withId<T>(
    String id,
    Future<ApiResult<T>> Function(String id) run, {
    bool uuid = true,
  }) async {
    final trimmed = id.trim();
    if (trimmed.isEmpty || (uuid && !isUuid(trimmed))) {
      return const Result.failure(_notFound);
    }
    return _guard(() => run(trimmed));
  }

  Future<ApiResult<void>> _withIds(
    String a,
    String b,
    Future<Object?> Function(String a, String b) call,
  ) async {
    final x = a.trim();
    final y = b.trim();
    if (!isUuid(x) || !isUuid(y)) return const Result.failure(_notFound);
    return _guard(() async {
      await call(x, y);
      return const Result.success(null);
    });
  }

  Future<ApiResult<T>> _guard<T>(Future<ApiResult<T>> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } catch (_) {
      return const Result.failure(UnknownFailure());
    }
  }
}
