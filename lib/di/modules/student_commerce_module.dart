import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/data/commerce/commerce_api_client.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

/// Giỏ hàng, voucher, tạo đơn của học viên
@module
abstract class StudentCommerceModule {
  @lazySingleton
  CommerceApiClient commerceApiClient(Dio dio) => CommerceApiClient(dio);

  // Singleton để badge giỏ hàng các màn dùng chung một luồng đếm
  @lazySingleton
  CommerceRepository commerceRepository(CommerceApiClient api) =>
      CommerceRepository(api);
}
