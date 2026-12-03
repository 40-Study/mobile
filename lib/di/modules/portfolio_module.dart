import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

@module
abstract class PortfolioModule {
  @lazySingleton
  PortfolioRepository providePortfolioRepository(Dio dio) =>
      DioPortfolioRepository(dio);
}
