import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/data/models/parent_open_class.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:uuid/uuid.dart';

/// Backend: tối đa 10 khoá mỗi đơn mua cho con.
const kParentCheckoutMaxCourses = 10;

/// Một khoá trong đơn mua cho con.
@immutable
class ParentCheckoutItem extends Equatable {
  const ParentCheckoutItem({required this.course, this.selectedClass});

  final CourseModel course;
  final ParentOpenClass? selectedClass;

  /// Khoá học theo lớp bắt buộc chọn lớp (ERR_CLASS_REQUIRED).
  bool get needsClass => course.isCohort;

  bool get missingClass => needsClass && selectedClass == null;

  /// Giá đang bán (ưu tiên giá giảm hợp lệ).
  double get price {
    final d = course.discountPrice;
    return d != null && d > 0 && d < course.price ? d : course.price;
  }

  ParentCheckoutItem withClass(ParentOpenClass? c) =>
      ParentCheckoutItem(course: course, selectedClass: c);

  @override
  List<Object?> get props => [course, selectedClass];
}

enum ParentCheckoutSubmitStatus { idle, submitting, success, failure }

@immutable
class ParentChildCheckoutState extends Equatable {
  const ParentChildCheckoutState({
    this.childId,
    this.items = const [],
    this.couponCode = '',
    this.note = '',
    this.addingCourse = false,
    this.addFailure,
    this.submitStatus = ParentCheckoutSubmitStatus.idle,
    this.submitFailure,
    this.createdOrder,
  });

  final String? childId;
  final List<ParentCheckoutItem> items;

  /// Mã đã áp dụng; xét hợp lệ theo con khi tạo đơn.
  final String couponCode;
  final String note;
  final bool addingCourse;
  final Failure? addFailure;
  final ParentCheckoutSubmitStatus submitStatus;
  final Failure? submitFailure;

  /// Đơn vừa tạo (submitStatus = success) để UI chuyển màn QR.
  final ParentChildOrder? createdOrder;

  int get missingClassCount => items.where((i) => i.missingClass).length;

  double get subtotal => items.fold(0, (sum, i) => sum + i.price);

  bool get isFull => items.length >= kParentCheckoutMaxCourses;

  bool get isSubmitting =>
      submitStatus == ParentCheckoutSubmitStatus.submitting;

  bool get canSubmit =>
      childId != null &&
      items.isNotEmpty &&
      missingClassCount == 0 &&
      !isSubmitting &&
      !addingCourse;

  ParentChildCheckoutState copyWith({
    String? Function()? childId,
    List<ParentCheckoutItem>? items,
    String? couponCode,
    String? note,
    bool? addingCourse,
    Failure? Function()? addFailure,
    ParentCheckoutSubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    ParentChildOrder? Function()? createdOrder,
  }) => ParentChildCheckoutState(
    childId: childId != null ? childId() : this.childId,
    items: items != null ? List.of(items) : this.items,
    couponCode: couponCode ?? this.couponCode,
    note: note ?? this.note,
    addingCourse: addingCourse ?? this.addingCourse,
    addFailure: addFailure != null ? addFailure() : this.addFailure,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: submitFailure != null ? submitFailure() : this.submitFailure,
    createdOrder: createdOrder != null ? createdOrder() : this.createdOrder,
  );

  @override
  List<Object?> get props => [
    childId,
    items,
    couponCode,
    note,
    addingCourse,
    addFailure,
    submitStatus,
    submitFailure,
    createdOrder,
  ];
}

/// Mua khoá cho con (màn 23): chọn con, khoá + lớp, voucher, ghi chú → tạo đơn.
class ParentChildCheckoutCubit extends Cubit<ParentChildCheckoutState> {
  ParentChildCheckoutCubit({
    required ParentPaymentRepository payment,
    required StudentRepository courses,
    String? childId,
    List<CourseModel> initialCourses = const [],
    String Function()? idempotencyKeyFactory,
  }) : _payment = payment,
       _courses = courses,
       _newKey = idempotencyKeyFactory ?? (() => const Uuid().v4()),
       super(
         ParentChildCheckoutState(
           childId: childId,
           items: [
             for (final c in initialCourses.take(kParentCheckoutMaxCourses))
               ParentCheckoutItem(course: c),
           ],
         ),
       );

  final ParentPaymentRepository _payment;
  final StudentRepository _courses;
  final String Function() _newKey;

  /// Một key cho một lượt tạo đơn; đổi nội dung / lỗi nghiệp vụ → key mới.
  String? _key;

  void _inputChanged() => _key = null;

  void childSelected(String childId) {
    if (state.isSubmitting || childId == state.childId) return;
    _inputChanged();
    emit(state.copyWith(childId: () => childId, submitFailure: () => null));
  }

  /// Thêm khoá từ tìm kiếm: tải chi tiết để có giá + hình thức học.
  Future<void> courseAdded(String courseId) async {
    if (state.isFull ||
        state.addingCourse ||
        state.isSubmitting ||
        state.items.any((i) => i.course.id == courseId)) {
      return;
    }
    emit(state.copyWith(addingCourse: true, addFailure: () => null));
    final result = await _courses.getCourseById(courseId);
    if (isClosed) return;
    result.when(
      success: (course) {
        // Re-check sau await: có thể đã đủ 10 hoặc trùng
        if (state.isFull || state.items.any((i) => i.course.id == course.id)) {
          emit(state.copyWith(addingCourse: false));
          return;
        }
        _inputChanged();
        emit(
          state.copyWith(
            addingCourse: false,
            items: [
              ...state.items,
              ParentCheckoutItem(course: course),
            ],
            submitFailure: () => null,
          ),
        );
      },
      failure: (f) =>
          emit(state.copyWith(addingCourse: false, addFailure: () => f)),
    );
  }

  void courseRemoved(String courseId) {
    if (state.isSubmitting) return;
    _inputChanged();
    emit(
      state.copyWith(
        items: state.items.where((i) => i.course.id != courseId).toList(),
        submitFailure: () => null,
      ),
    );
  }

  void classSelected(String courseId, ParentOpenClass openClass) {
    if (state.isSubmitting) return;
    _inputChanged();
    emit(
      state.copyWith(
        items: [
          for (final i in state.items)
            i.course.id == courseId ? i.withClass(openClass) : i,
        ],
        submitFailure: () => null,
      ),
    );
  }

  void couponApplied(String code) {
    if (state.isSubmitting) return;
    _inputChanged();
    emit(state.copyWith(couponCode: code.trim(), submitFailure: () => null));
  }

  // Backend không hash note vào Idempotency-Key (createOrderRequestHash)
  // → giữ key để gửi lại sau lỗi tạm không tạo đơn trùng
  void noteChanged(String note) {
    if (note == state.note) return;
    emit(state.copyWith(note: note));
  }

  Future<void> submit() async {
    // Prevent duplicate request
    if (!state.canSubmit) return;
    final childId = state.childId!;
    final key = _key ??= _newKey();
    emit(
      state.copyWith(
        submitStatus: ParentCheckoutSubmitStatus.submitting,
        submitFailure: () => null,
      ),
    );
    final result = await _payment.createChildOrder(
      childId,
      courseIds: [for (final i in state.items) i.course.id],
      classSelections: {
        for (final i in state.items)
          if (i.selectedClass != null) i.course.id: i.selectedClass!.id,
      },
      couponCode: state.couponCode,
      note: state.note,
      idempotencyKey: key,
    );
    if (isClosed) return;
    result.when(
      success: (order) {
        _key = null;
        emit(
          state.copyWith(
            submitStatus: ParentCheckoutSubmitStatus.success,
            createdOrder: () => order,
          ),
        );
      },
      failure: (f) {
        // Lỗi tạm (mạng/5xx/đang xử lý) giữ key để gửi lại trả đúng đơn cũ
        if (!_isTransient(f)) _key = null;
        emit(
          state.copyWith(
            submitStatus: ParentCheckoutSubmitStatus.failure,
            submitFailure: () => f,
            // Lớp hết chỗ/không mở/trùng lịch → bỏ lớp đã chọn để chọn lại
            items: kParentCheckoutClassResetCodes.contains(f.code)
                ? [for (final i in state.items) i.withClass(null)]
                : null,
          ),
        );
      },
    );
  }

  static bool _isTransient(Failure f) => switch (f) {
    NetworkFailure() => true,
    ServerFailure(:final statusCode, :final code) =>
      (statusCode ?? 0) >= 500 ||
          code == 'ERR_ORDER_IN_PROGRESS' ||
          code == 'IDEMPOTENCY_IN_PROGRESS',
    _ => false,
  };
}

/// Mã lỗi làm lựa chọn lớp không còn dùng được (giống web).
const kParentCheckoutClassResetCodes = {
  'CLASS_FULL',
  'CLASS_NOT_OPEN',
  'ERR_SCHEDULE_CONFLICT',
};
