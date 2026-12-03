import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';

@module
abstract class ReportsModule {
  @lazySingleton
  ReportsRepository provideReportsRepository(Dio dio) =>
      DioReportsRepository(dio);
}
