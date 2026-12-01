import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/data/models/student_grade.dart';

abstract class StudentRecordsRepository {
  Future<ApiResult<List<StudentGrade>>> getMyGrades({String? classId});
  Future<ApiResult<StudentAttendancePage>> getMyAttendances({int page = 1});
}
