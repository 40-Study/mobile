import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/parent/data/absence/parent_absence_api_client.dart';
import 'package:study/features/parent/data/attendance/parent_attendance_api_client.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository_impl.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository_impl.dart';

/// DI cho điểm danh + xin phép vắng của con (phụ huynh).
@module
abstract class ParentAbsenceModule {
  @lazySingleton
  ParentAttendanceApiClient provideParentAttendanceApiClient(Dio dio) =>
      ParentAttendanceApiClient(dio);

  @lazySingleton
  ChildAttendanceRepository provideChildAttendanceRepository(
    ParentAttendanceApiClient api,
  ) => ChildAttendanceRepositoryImpl(api);

  @lazySingleton
  ParentAbsenceApiClient provideParentAbsenceApiClient(Dio dio) =>
      ParentAbsenceApiClient(dio);

  @lazySingleton
  ChildAbsenceRepository provideChildAbsenceRepository(
    ParentAbsenceApiClient api,
  ) => ChildAbsenceRepositoryImpl(api);
}
