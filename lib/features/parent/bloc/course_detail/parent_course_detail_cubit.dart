import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/course_detail/parent_course_detail_state.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';

export 'parent_course_detail_state.dart';

/// Tải khoá (`GET /courses/:id`) + tiến độ của con + đơn chờ trả hộ.
class ParentCourseDetailCubit extends Cubit<ParentCourseDetailState> {
  ParentCourseDetailCubit({
    required StudentRepository courseSource,
    required String courseId,
    String? childId,
    String? childName,
    ParentLearningRepository? learningRepository,
    ParentPaymentRepository? paymentRepository,
    DateTime Function() clock = DateTime.now,
  }) : _courses = courseSource,
       _courseId = courseId,
       _childId = childId,
       _childName = childName,
       _learning = learningRepository,
       _payment = paymentRepository,
       _clock = clock,
       super(const ParentCourseDetailState());

  final StudentRepository _courses;
  final String _courseId;
  final String? _childId;
  final String? _childName;
  final ParentLearningRepository? _learning;
  final ParentPaymentRepository? _payment;
  final DateTime Function() _clock;
  int _requestId = 0;

  Future<void> load() async {
    // Prevent duplicate request
    if (state.status == ParentCourseDetailStatus.loading) return;
    final id = ++_requestId;
    emit(
      state.copyWith(
        status: ParentCourseDetailStatus.loading,
        failure: () => null,
      ),
    );
    final result = await _courses.getCourseById(_courseId);
    if (isClosed || id != _requestId) return;
    await result.when(
      success: (course) async {
        final (progress, order) = await (
          _progressOfChild(),
          _pendingOrderFor(course.title),
        ).wait;
        if (isClosed || id != _requestId) return;
        emit(
          state.copyWith(
            status: ParentCourseDetailStatus.success,
            course: () => course,
            childProgress: () => progress,
            pendingOrder: () => order,
          ),
        );
      },
      failure: (f) async => emit(
        state.copyWith(
          status: ParentCourseDetailStatus.failure,
          failure: () => f,
        ),
      ),
    );
  }

  // Lỗi phụ (tiến độ/đơn) không chặn xem khoá → coi như không có
  Future<double?> _progressOfChild() async {
    final childId = _childId;
    final repo = _learning;
    if (childId == null || childId.isEmpty || repo == null) return null;
    try {
      final data = await repo.getProgressOverview(childId);
      for (final c in data?.courses ?? const <ParentCourseProgressItem>[]) {
        if (c.courseId == _courseId) {
          return c.progressPercent.clamp(0, 1).toDouble();
        }
      }
    } catch (_) {}
    return null;
  }

  // Đơn không có course_id → khớp theo tên khoá trong đơn
  Future<ParentChildOrder?> _pendingOrderFor(String title) async {
    final childId = _childId;
    final repo = _payment;
    final name = title.trim().toLowerCase();
    if (childId == null || childId.isEmpty || repo == null || name.isEmpty) {
      return null;
    }
    try {
      final result = await repo.getChildOrders(childId, childName: _childName);
      final now = _clock();
      return await result.when(
        success: (page) async {
          for (final o in page.orders) {
            final match = o.items.any(
              (i) => i.courseName.trim().toLowerCase() == name,
            );
            if (match && o.isPayable(now)) return o;
          }
          return null;
        },
        failure: (_) async => null,
      );
    } catch (_) {
      return null;
    }
  }
}
