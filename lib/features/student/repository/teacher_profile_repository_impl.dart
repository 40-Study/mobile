import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/models/public_teacher_profile.dart';
import 'package:study/features/student/data/teacher_profile_api_client.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';

class TeacherProfileRepositoryImpl implements TeacherProfileRepository {
  TeacherProfileRepositoryImpl(this._api);

  final TeacherProfileApiClient _api;

  @override
  Future<ApiResult<PublicTeacherProfile>> getPublicProfile(
    String teacherId,
  ) async {
    final id = teacherId.trim();
    // Khoá thiếu instructor_id: không gọi `/teachers//public-profile`
    if (id.isEmpty) {
      return const Result.failure(ServerFailure(statusCode: 404));
    }
    try {
      final response = await _api.getPublicProfile(id);
      final body = response.data;
      final profile = PublicTeacherProfile.tryParse(
        body is Map ? body['data'] : null,
      );
      if (profile == null) {
        return const Result.failure(UnknownFailure('Invalid teacher profile'));
      }
      return Result.success(profile);
    } on DioException catch (e) {
      // AuthInterceptor có thể đã gắn Failure vào error
      final mapped = e.error;
      return Result.failure(mapped is Failure ? mapped : DioErrorMapper.map(e));
    } catch (e) {
      return Result.failure(UnknownFailure(e.toString()));
    }
  }
}
