import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

enum ParentCourseDetailStatus { initial, loading, success, failure }

/// Chi tiết khoá cho phụ huynh: khoá + quan hệ của con với khoá.
@immutable
class ParentCourseDetailState extends Equatable {
  const ParentCourseDetailState({
    this.status = ParentCourseDetailStatus.initial,
    this.course,
    this.failure,
    this.childProgress,
    this.pendingOrder,
  });

  final ParentCourseDetailStatus status;
  final CourseModel? course;
  final Failure? failure;

  /// 0..1 khi con đã sở hữu khoá; null = chưa sở hữu/không rõ.
  final double? childProgress;

  /// Đơn con tạo cho khoá này, còn trả được.
  final ParentChildOrder? pendingOrder;

  bool get isOwned => childProgress != null;

  ParentCourseDetailState copyWith({
    ParentCourseDetailStatus? status,
    CourseModel? Function()? course,
    Failure? Function()? failure,
    double? Function()? childProgress,
    ParentChildOrder? Function()? pendingOrder,
  }) => ParentCourseDetailState(
    status: status ?? this.status,
    course: course != null ? course() : this.course,
    failure: failure != null ? failure() : this.failure,
    childProgress: childProgress != null ? childProgress() : this.childProgress,
    pendingOrder: pendingOrder != null ? pendingOrder() : this.pendingOrder,
  );

  @override
  List<Object?> get props => [
    status,
    course,
    failure,
    childProgress,
    pendingOrder,
  ];
}
