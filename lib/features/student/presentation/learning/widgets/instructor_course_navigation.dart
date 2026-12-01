import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_bloc.dart';
import 'package:study/features/student/bloc/course_detail/course_detail_event.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';

/// Mở chi tiết khoá bằng course id thật (không phải enrollment id).
void openInstructorCourse(BuildContext context, String courseId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            diContainer<CourseDetailBloc>()
              ..add(CourseDetailStarted(courseId, isEnrollment: false)),
        child: const CourseDetailScreen(),
      ),
    ),
  );
}
