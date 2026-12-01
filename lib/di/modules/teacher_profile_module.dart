import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/features/student/bloc/instructor/instructor_profile_cubit.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/features/student/data/teacher_profile_api_client.dart';
import 'package:study/features/student/repository/teacher_profile_repository.dart';
import 'package:study/features/student/repository/teacher_profile_repository_impl.dart';

/// Trang giảng viên công khai (G2 / B4)
@module
abstract class TeacherProfileModule {
  @factoryMethod
  TeacherProfileApiClient provideTeacherProfileApiClient(Dio dio) =>
      TeacherProfileApiClient(dio);

  @lazySingleton
  TeacherProfileRepository provideTeacherProfileRepository(
    TeacherProfileApiClient api,
  ) => TeacherProfileRepositoryImpl(api);

  @factoryMethod
  InstructorProfileCubit provideInstructorProfileCubit(
    TeacherProfileRepository repo,
  ) => InstructorProfileCubit(repo);

  @factoryMethod
  InstructorReviewsCubit provideInstructorReviewsCubit(
    TeacherProfileRepository repo,
  ) => InstructorReviewsCubit(repo);
}
