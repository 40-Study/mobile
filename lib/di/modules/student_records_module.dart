import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/student_records_api_client.dart';
import 'package:study/features/student/repository/student_records_repository.dart';
import 'package:study/features/student/repository/student_records_repository_impl.dart';

@module
abstract class StudentRecordsModule {
  @factoryMethod
  StudentRecordsApiClient provideStudentRecordsApiClient(Dio dio) =>
      StudentRecordsApiClient(dio);

  @lazySingleton
  StudentRecordsRepository provideStudentRecordsRepository(
    StudentRecordsApiClient api,
  ) => StudentRecordsRepositoryImpl(api);
}
