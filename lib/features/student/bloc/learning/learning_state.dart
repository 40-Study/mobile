import 'package:equatable/equatable.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/course/data/models/enrollment_model.dart';

enum EnrollmentFilter { all, inProgress, completed, upcoming }

sealed class LearningState extends Equatable {
  const LearningState();

  @override
  List<Object?> get props => [];
}

final class LearningInitial extends LearningState {
  const LearningInitial();
}

final class LearningInProgress extends LearningState {
  const LearningInProgress();
}

final class LearningSuccess extends LearningState {
  const LearningSuccess({
    this.enrollments = const [],
    this.recommendedCourses = const [],
    this.filter = EnrollmentFilter.all,
    this.searchQuery = '',
    this.refreshFailed = false,
  });

  final List<EnrollmentModel> enrollments;
  final List<CourseModel> recommendedCourses;
  final EnrollmentFilter filter;
  final String searchQuery;

  /// `true` khi lần làm mới gần nhất lỗi; dữ liệu đang hiển thị là dữ liệu cũ.
  final bool refreshFailed;

  List<EnrollmentModel> get filteredEnrollments {
    var result = enrollments.where((e) {
      return switch (filter) {
        EnrollmentFilter.all => true,
        EnrollmentFilter.inProgress =>
          e.progressPercentage > 0 && e.progressPercentage < 100,
        EnrollmentFilter.completed => e.progressPercentage >= 100,
        EnrollmentFilter.upcoming => e.progressPercentage == 0,
      };
    }).toList();

    if (searchQuery.isNotEmpty) {
      result = result.where((e) {
        final title = e.course?.title.toLowerCase() ?? '';
        return title.contains(searchQuery.toLowerCase());
      }).toList();
    }

    return result;
  }

  @override
  List<Object?> get props => [
    enrollments,
    recommendedCourses,
    filter,
    searchQuery,
    refreshFailed,
  ];

  LearningSuccess copyWith({
    List<EnrollmentModel>? enrollments,
    List<CourseModel>? recommendedCourses,
    EnrollmentFilter? filter,
    String? searchQuery,
    bool? refreshFailed,
  }) {
    return LearningSuccess(
      enrollments: enrollments ?? this.enrollments,
      recommendedCourses: recommendedCourses ?? this.recommendedCourses,
      filter: filter ?? this.filter,
      searchQuery: searchQuery ?? this.searchQuery,
      refreshFailed: refreshFailed ?? this.refreshFailed,
    );
  }
}

final class LearningFailure extends LearningState {
  const LearningFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
