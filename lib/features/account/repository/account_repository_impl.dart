import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/account/data/account_api_client.dart';
import 'package:study/features/account/data/models/privacy_settings.dart';
import 'package:study/features/account/repository/account_repository.dart';

@LazySingleton(as: AccountRepository)
class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(Dio dio) : _api = AccountApiClient(dio);

  // Test inject fake client
  AccountRepositoryImpl.withApi(this._api);

  final AccountApiClient _api;

  @override
  Future<ApiResult<PrivacySettings>> getPrivacySettings() =>
      _guard(() async => _parse((await _api.getPrivacySettings()).data));

  @override
  Future<ApiResult<PrivacySettings>> updatePrivacySettings(
    PrivacyChange change,
  ) => _guard(
    () async =>
        _parse((await _api.updatePrivacySettings(change.toJson())).data),
  );

  // Response {data: {profile_visibility, activity_status, leaderboard_display}}
  PrivacySettings _parse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const FormatException('privacy data missing');
    return PrivacySettings.fromJson(Map<String, dynamic>.from(data));
  }

  Future<ApiResult<T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Result.success(await run());
    } on DioException catch (e) {
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } on FormatException {
      return const Result.failure(UnknownFailure());
    }
  }
}
