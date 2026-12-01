import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_cubit.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_cubit.dart';
import 'package:study/features/parent/data/ai_report/child_ai_report_api.dart';
import 'package:study/features/parent/data/analytics/child_focus_api.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';

/// DI cho phân tích tập trung + báo cáo nhận xét của con (gói P3).
@module
abstract class ParentAnalyticsModule {
  @lazySingleton
  ChildFocusApi childFocusApi(Dio dio) => ChildFocusApi(dio);

  @lazySingleton
  ChildFocusRepository childFocusRepository(ChildFocusApi api) =>
      ChildFocusRepository(api);

  @factoryMethod
  ChildFocusCubit childFocusCubit(
    ChildFocusRepository repository,
    @factoryParam String childId,
  ) => ChildFocusCubit(repository, childId);

  @lazySingleton
  ChildAiReportApi childAiReportApi(Dio dio) => ChildAiReportApi(dio);

  @lazySingleton
  ChildAiReportRepository childAiReportRepository(ChildAiReportApi api) =>
      ChildAiReportRepository(api);

  @factoryMethod
  ChildAiReportCubit childAiReportCubit(
    ChildAiReportRepository repository,
    @factoryParam String childId,
  ) => ChildAiReportCubit(repository, childId);
}
