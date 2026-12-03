import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_event.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';

/// Mở màn trong app cho thẻ `open_course` / `open_lesson` (không mở href web).
/// Trả [Failure] khi không mở được (không có quyền, không tồn tại, mạng).
abstract interface class AiActionNavigator {
  Future<Failure?> openCourse(BuildContext context, String courseId);

  Future<Failure?> openLesson(BuildContext context, String lessonId);
}

/// Mặc định: kiểm quyền bằng API chi tiết trước, được thì push màn như
/// thông báo/lịch đang làm; lỗi trả về để màn AI báo snackbar.
class AppAiActionNavigator implements AiActionNavigator {
  const AppAiActionNavigator();

  StudentRepository get _repository => diContainer<StudentRepository>();

  @override
  Future<Failure?> openCourse(BuildContext context, String courseId) async {
    final result = await _repository.getCourseById(courseId);
    if (result.errorOrNull case final failure?) return failure;
    if (!context.mounted) return null;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<CourseDetailBloc>()
                  ..add(CourseDetailStarted(courseId, isEnrollment: false)),
            child: const CourseDetailScreen(),
          ),
        ),
      ),
    );
    return null;
  }

  @override
  Future<Failure?> openLesson(BuildContext context, String lessonId) async {
    final result = await _repository.getLessonDetail(lessonId);
    if (result.errorOrNull case final failure?) return failure;
    if (!context.mounted) return null;
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BlocProvider(
            create: (_) =>
                diContainer<LessonBloc>()..add(LessonStarted(lessonId)),
            child: const LessonDetailScreen(),
          ),
        ),
      ),
    );
    return null;
  }
}
