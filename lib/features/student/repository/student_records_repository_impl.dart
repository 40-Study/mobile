import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/data/models/student_grade.dart';
import 'package:study/features/student/data/student_records_api_client.dart';
import 'student_records_repository.dart';

class StudentRecordsRepositoryImpl implements StudentRecordsRepository {
  StudentRecordsRepositoryImpl(this._api);
  final StudentRecordsApiClient _api;

  @override
  Future<ApiResult<List<StudentGrade>>> getMyGrades({String? classId}) async {
    try {
      final response = classId == null
          ? await _api.getMyGrades()
          : await _api.getMyGradesByClass(classId);
      final body = response.data;
      if (body is! Map || body['data'] is! List) {
        return const Result.failure(UnknownFailure());
      }
      final items = <StudentGrade>[];
      for (final raw in body['data'] as List) {
        final item = StudentGrade.tryParse(raw);
        // Bỏ dòng lỗi format / lệch lớp thay vì làm hỏng cả danh sách
        if (item == null || (classId != null && item.classId != classId)) {
          continue;
        }
        items.add(item);
      }
      return Result.success(List.unmodifiable(items));
    } catch (error) {
      return Result.failure(_failure(error));
    }
  }

  @override
  Future<ApiResult<StudentAttendancePage>> getMyAttendances({
    int page = 1,
  }) async {
    try {
      final response = await _api.getMyAttendances(page: page, pageSize: 20);
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map ||
          data['attendances'] is! List ||
          data['total'] is! int ||
          data['page'] != page ||
          data['page_size'] != 20 ||
          (data['total'] as int) < 0) {
        return const Result.failure(UnknownFailure());
      }
      final items = <StudentAttendance>[];
      for (final raw in data['attendances'] as List) {
        final item = StudentAttendance.tryParse(raw);
        if (item == null) continue;
        items.add(item);
      }
      return Result.success(
        StudentAttendancePage(
          items: items,
          page: page,
          pageSize: 20,
          total: data['total'] as int,
        ),
      );
    } catch (error) {
      return Result.failure(_failure(error));
    }
  }

  Failure _failure(Object error) {
    if (error is DioException) {
      final mapped = error.error;
      return mapped is Failure ? mapped : DioErrorMapper.map(error);
    }
    return const UnknownFailure();
  }
}
