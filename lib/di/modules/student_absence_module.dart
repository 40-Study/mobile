import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/absence/student_absence_api_client.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';
import 'package:study/features/student/repository/absence/student_absence_repository_impl.dart';

/// DI cho đơn xin phép vắng của học viên.
@module
abstract class StudentAbsenceModule {
  @lazySingleton
  StudentAbsenceApiClient provideStudentAbsenceApiClient(Dio dio) =>
      StudentAbsenceApiClient(dio);

  @lazySingleton
  StudentAbsenceRepository provideStudentAbsenceRepository(
    StudentAbsenceApiClient api,
  ) => StudentAbsenceRepositoryImpl(api);
}
