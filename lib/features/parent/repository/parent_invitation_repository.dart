import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/parent/data/parent_invitation_api_client.dart';
import 'package:study/features/student/data/family_link_errors.dart';

/// Lời mời con gửi tới phụ huynh: xem + chấp nhận/từ chối.
abstract class ParentInvitationRepository {
  Future<ApiResult<List<ParentInvitationModel>>> getPending();

  Future<ApiResult<void>> respond(String invitationId, {required bool accept});
}

class ParentInvitationRepositoryImpl implements ParentInvitationRepository {
  ParentInvitationRepositoryImpl(this._api);

  final ParentInvitationApiClient _api;

  @override
  Future<ApiResult<List<ParentInvitationModel>>> getPending() async {
    try {
      final res = await _api.getPending();
      final body = res.data;
      final data = body is Map ? body['data'] : body;
      final list = data is List ? data : const <dynamic>[];
      return Result.success(
        list
            .whereType<Map<String, dynamic>>()
            .map(ParentInvitationModel.fromJson)
            .where((i) => i.id.isNotEmpty)
            .toList(),
      );
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<void>> respond(
    String invitationId, {
    required bool accept,
  }) async {
    try {
      await _api.respond(invitationId, {
        'action': accept ? 'accept' : 'reject',
      });
      return const Result.success(null);
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }
}
