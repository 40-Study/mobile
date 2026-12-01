import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/data/public_profile/public_profile_repository.dart';

@module
abstract class PublicProfileModule {
  @lazySingleton
  PublicProfileRepository providePublicProfileRepository(Dio dio) =>
      DioPublicProfileRepository(dio);

  @factoryMethod
  PublicProfileCubit providePublicProfileCubit(PublicProfileRepository repo) =>
      PublicProfileCubit(repo);

  @factoryMethod
  CertificateVerifyCubit provideCertificateVerifyCubit(
    PublicProfileRepository repo,
  ) => CertificateVerifyCubit(repo);
}
