import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/bloc/schedule/parent_schedule_bloc.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/bookmark/bookmark_bloc.dart';
import 'package:study/features/student/bloc/bookmark/course_wishlist_cubit.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/home/home_bloc.dart';
import 'package:study/features/student/bloc/learning/learning_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/quiz/quiz_bloc.dart';
import 'package:study/features/student/bloc/schedule/schedule_bloc.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/wishlist_repository.dart';

/// Bloc factory module - widget dùng factory thay vì lookup DI trực tiếp
@module
abstract class BlocModule {
  @factoryMethod
  ParentHomeBloc parentHomeBloc(
    ParentHomeRepository repo,
    ChildAttendanceRepository attendance,
    ChildAbsenceRepository absence,
    ParentPaymentRepository payment,
    ParentLearningRepository learning,
  ) => ParentHomeBloc(
    repo,
    attendanceRepository: attendance,
    absenceRepository: absence,
    paymentRepository: payment,
    learningRepository: learning,
  );

  @factoryMethod
  ParentScheduleBloc parentScheduleBloc(ParentScheduleRepository repo) =>
      ParentScheduleBloc(repo);

  @factoryMethod
  ParentLearningBloc parentLearningBloc(ParentLearningRepository repo) =>
      ParentLearningBloc(repo);

  @factoryMethod
  HomeBloc homeBloc(StudentRepository repo) => HomeBloc(repo);

  @factoryMethod
  LearningBloc learningBloc(StudentRepository repo) => LearningBloc(repo);

  @factoryMethod
  // Lịch riêng dùng Dio chung; giữ chữ ký để không phải sinh lại DI
  ScheduleBloc scheduleBloc(StudentRepository repo) => ScheduleBloc(
    repo,
    personalEvents: PersonalEventRepository(diContainer<Dio>()),
  );

  @factoryMethod
  AchievementBloc achievementBloc(
    StudentRepository studentRepo,
    AuthRepository authRepo,
  ) => AchievementBloc(studentRepo, authRepo);

  @factoryMethod
  LessonBloc lessonBloc(StudentRepository repo) => LessonBloc(repo);

  @factoryMethod
  CourseDetailBloc courseDetailBloc(
    StudentRepository repo,
    CourseRepository courseRepo,
    WishlistRepository wishlistRepo,
  ) {
    return CourseDetailBloc(
      repo,
      courseRepo,
      wishlistRepo,
      authRepository: diContainer<AuthRepository>(),
    );
  }

  @factoryMethod
  BookmarkBloc bookmarkBloc(WishlistRepository repo) => BookmarkBloc(repo);

  @factoryMethod
  CourseWishlistCubit courseWishlistCubit(WishlistRepository repo) =>
      CourseWishlistCubit(repo);

  @factoryMethod
  SearchBloc searchBloc(StudentRepository repo) => SearchBloc(repo);

  @factoryMethod
  QuizBloc quizBloc(StudentRepository repo) => QuizBloc(repo);

  @factoryMethod
  NotificationBloc notificationBloc(StudentRepository repo) =>
      NotificationBloc(repo);
}
