import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/public_profile/public_profile_models.dart';

abstract interface class PublicProfileRepository {
  Future<ApiResult<StudentPublicProfile>> getProfile(String userId);
  Future<ApiResult<CertificateVerification>> verifyCertificate(String number);
}

class DioPublicProfileRepository implements PublicProfileRepository {
  DioPublicProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<ApiResult<StudentPublicProfile>> getProfile(String userId) => _get(
    '/api/users/${Uri.encodeComponent(userId)}/public-profile',
    StudentPublicProfile.tryParse,
  );

  @override
  Future<ApiResult<CertificateVerification>> verifyCertificate(String number) =>
      _get(
        '/api/certificates/verify/${Uri.encodeComponent(number)}',
        CertificateVerification.tryParse,
      );

  Future<ApiResult<T>> _get<T>(String path, T? Function(Object?) parse) async {
    try {
      final response = await _dio.get<Object?>(path);
      final body = response.data;
      final value = parse(body is Map<String, dynamic> ? body['data'] : null);
      return value == null
          ? const Result.failure(UnknownFailure())
          : Result.success(value);
    } on DioException catch (error) {
      final failure = error.error;
      return Result.failure(
        failure is Failure ? failure : DioErrorMapper.map(error),
      );
    } on FormatException {
      return const Result.failure(UnknownFailure());
    }
  }
}
