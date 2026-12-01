import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';

@module
abstract class ParentPaymentModule {
  @lazySingleton
  ParentPaymentRepository parentPaymentRepository(
    ParentHomeApiClient apiClient,
    Dio dio,
  ) => ParentPaymentRepositoryImpl(apiClient: apiClient, dio: dio);
}
