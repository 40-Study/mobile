import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/parent/data/parent_timetable_api_client.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository_impl.dart';

/// Thời khoá biểu lặp tuần của con (B5)
@module
abstract class ParentTimetableModule {
  @factoryMethod
  ParentTimetableApiClient provideParentTimetableApiClient(Dio dio) =>
      ParentTimetableApiClient(dio);

  @lazySingleton
  ParentScheduleTimetableRepository provideParentScheduleTimetableRepository(
    ParentTimetableApiClient api,
  ) => ParentScheduleTimetableRepositoryImpl(api);
}
