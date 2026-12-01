import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/data/onboarding_storage.dart';
import 'package:study/data/theme_storage.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';
import 'package:study/features/parent/repository/family_insights_repository_impl.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository_impl.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/data/wishlist_api_client.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';
import 'package:study/features/student/repository/wishlist_repository_impl.dart';
import 'package:study/repository/onboarding_repository.dart';
import 'package:study/repository/theme_repository.dart';

@module
abstract class RepositoryModule {
  @factoryMethod
  ThemeRepository provideThemeRepository(ThemeStorage themeStorage) =>
      ThemeRepositoryImpl(themeStorage);

  @factoryMethod
  OnboardingRepository provideOnboardingRepository(
    OnboardingStorage onboardingStorage,
  ) => OnboardingRepositoryImpl(onboardingStorage);

  @factoryMethod
  AuthRepository provideAuthRepository(
    AuthApiClient apiClient,
    AuthStorage authStorage,
    Dio dio,
    BookmarkStorage bookmarkStorage,
    LastAccessedCourseStorage lastAccessedStorage,
    QuizResultStorage quizResultStorage,
  ) =>
      AuthRepositoryImpl(
        apiClient: apiClient,
        authStorage: authStorage,
        dio: dio,
        bookmarkStorage: bookmarkStorage,
        lastAccessedStorage: lastAccessedStorage,
        dailyGoalsStorage: DailyGoalsStorage.instance,
        quizResultStorage: quizResultStorage,
      );

  @factoryMethod
  StudentApiClient provideStudentApiClient(Dio dio) => StudentApiClient(dio);

  @lazySingleton
  StudentRepository provideStudentRepository(
    StudentApiClient studentApi,
    CourseApiClient courseApi,
    AuthRepository authRepository,
    LastAccessedCourseStorage lastAccessedStorage,
    QuizResultStorage quizResultStorage,
  ) => StudentRepositoryImpl(
    studentApi: studentApi,
    courseApi: courseApi,
    authRepository: authRepository,
    lastAccessedStorage: lastAccessedStorage,
    quizResultStorage: quizResultStorage,
    quizAuthStorage: diContainer<AuthStorage>(),
  );

  @lazySingleton
  BookmarkStorage provideBookmarkStorage() =>
      SharedPreferencesBookmarkStorage(diContainer<SharedPreferences>());

  @factoryMethod
  WishlistApiClient provideWishlistApiClient(Dio dio) => WishlistApiClient(dio);

  // Singleton để mọi màn share chung stream `changes`
  @lazySingleton
  WishlistRepository provideWishlistRepository(
    WishlistApiClient apiClient,
    BookmarkStorage legacyStorage,
  ) => WishlistRepositoryImpl(
        apiClient: apiClient,
        legacyStorage: legacyStorage,
      );

  @factoryMethod
  ParentHomeApiClient provideParentHomeApiClient(Dio dio) =>
      ParentHomeApiClient(dio);

  @lazySingleton
  ParentHomeRepository provideParentHomeRepository(
    ParentHomeApiClient apiClient,
  ) =>
      ParentHomeRepositoryImpl(
        apiClient: apiClient,
      );

  @lazySingleton
  ParentScheduleRepository provideParentScheduleRepository(
    ParentHomeApiClient apiClient,
  ) =>
      ParentScheduleRepositoryImpl(
        apiClient: apiClient,
      );

  @lazySingleton
  FamilyInsightsRepository provideFamilyInsightsRepository() =>
      FamilyInsightsRepositoryImpl(
      );

  @lazySingleton
  ParentLearningRepository provideParentLearningRepository(
    ParentHomeApiClient apiClient,
  ) =>
      ParentLearningRepositoryImpl(
        apiClient: apiClient,
      );

  @lazySingleton
  ParentPaymentRepository provideParentPaymentRepository(
    ParentHomeApiClient apiClient,
  ) =>
      ParentPaymentRepositoryImpl(
        apiClient: apiClient,
      );
}
