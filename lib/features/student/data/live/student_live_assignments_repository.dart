import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/models/student_assignment.dart';

class StudentLiveAssignmentPage {
  const StudentLiveAssignmentPage(this.items, {required this.hasMore});
  final List<StudentAssignment> items;
  final bool hasMore;
}

abstract interface class StudentLiveAssignmentsRepository {
  Future<ApiResult<StudentLiveAssignmentPage>> list(String sessionId, int page);
}

class StudentLiveAssignmentsRepositoryImpl
    implements StudentLiveAssignmentsRepository {
  StudentLiveAssignmentsRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<ApiResult<StudentLiveAssignmentPage>> list(
    String sessionId,
    int page,
  ) async {
    try {
      const size = 20;
      final response = await _dio.get<dynamic>(
        '/api/assignments',
        queryParameters: {
          'session_id': sessionId,
          'page': page,
          'page_size': size,
        },
      );
      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        return const Result.failure(ServerFailure());
      }
      final raw = body['data'] as List;
      final total = body['total'];
      return Result.success(
        StudentLiveAssignmentPage(
          List.unmodifiable([
            for (final item in raw)
              // REST kiểm quyền và publication; packet chỉ kích hoạt tải lại.
              if (item is Map && item['is_published'] == true)
                ?StudentAssignment.tryParse(item),
          ]),
          hasMore: total is num ? page * size < total : raw.length == size,
        ),
      );
    } catch (error) {
      return Result.failure(
        error is DioException
            ? DioErrorMapper.map(error)
            : const UnknownFailure(),
      );
    }
  }
}
