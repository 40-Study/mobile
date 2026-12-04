import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

class ParentLinkRepositoryImpl implements ParentLinkRepository {
  ParentLinkRepositoryImpl({ParentHomeApiClient? apiClient}) : _api = apiClient;

  final ParentHomeApiClient? _api;

  static const _noClient = UnknownFailure('Chưa kết nối được máy chủ.');

  @override
  Future<ApiResult<ParentLinkRequestModel?>> createRequest({
    required String studentEmail,
    required String relationship,
    required String studentDateOfBirth,
    String? message,
  }) async {
    final api = _api;
    if (api == null) return const Result.failure(_noClient);
    final trimmedMessage = message?.trim();
    try {
      final response = await api.createLinkRequest({
        'student_email': studentEmail.trim(),
        'relationship': relationship,
        'student_date_of_birth': studentDateOfBirth,
        if (trimmedMessage != null && trimmedMessage.isNotEmpty)
          'message': trimmedMessage,
      });
      final data = _data(response.data);
      return Result.success(
        data is Map<String, dynamic>
            ? ParentLinkRequestModel.fromJson(data)
            : null,
      );
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<List<ParentLinkRequestModel>>> getSentRequests() async {
    final api = _api;
    if (api == null) return const Result.failure(_noClient);
    try {
      final response = await api.getSentLinkRequests();
      final data = _data(response.data);
      final list = data is List ? data : const <dynamic>[];
      return Result.success(
        list
            .whereType<Map<String, dynamic>>()
            .map(ParentLinkRequestModel.fromJson)
            .toList(),
      );
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<void>> cancelRequest(String requestId) async {
    final api = _api;
    if (api == null) return const Result.failure(_noClient);
    try {
      await api.cancelLinkRequest(requestId);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  @override
  Future<ApiResult<void>> unlinkChild(String childId) async {
    final api = _api;
    if (api == null) return const Result.failure(_noClient);
    try {
      await api.unlinkChild(childId);
      return const Result.success(null);
    } catch (e) {
      return Result.failure(familyLinkFailureFrom(e));
    }
  }

  // Envelope {"message","data"}
  dynamic _data(dynamic body) => body is Map ? body['data'] : body;
}
