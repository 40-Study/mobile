import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';

enum CourseIntakeStatus {
  initial,
  loading,

  /// Khoá đã có lớp còn chỗ / không áp dụng → không hiện nút
  hidden,

  /// open-classes lỗi → chưa biết còn chỗ không, giữ nút ghi danh
  unknown,
  success,
  updating,

  /// Đã biết chưa mở lớp nhưng tải trạng thái đăng ký lỗi
  failure,
}

/// Trạng thái nút "Nhận thông báo khai giảng" của khoá cohort.
class CourseIntakeState extends Equatable {
  const CourseIntakeState({
    this.status = CourseIntakeStatus.initial,
    this.noOpenClass = false,
    this.subscribed = false,
    this.loadFailure,
    this.updateFailure,
    this.updateRevision = 0,
  });

  final CourseIntakeStatus status;

  /// Chỉ true khi đã biết chắc chưa có lớp còn chỗ (open-classes hoặc 409)
  final bool noOpenClass;
  final bool subscribed;

  /// Lỗi tải (status = unknown | failure)
  final Failure? loadFailure;

  /// Lỗi bật/tắt gần nhất; `updateRevision` tăng mỗi lần có kết quả bật/tắt
  final Failure? updateFailure;
  final int updateRevision;

  /// Đang xác định còn lớp hay không → tạm khoá nút ghi danh
  bool get isResolving =>
      status == CourseIntakeStatus.initial ||
      status == CourseIntakeStatus.loading;

  bool get isVisible =>
      noOpenClass &&
      (status == CourseIntakeStatus.success ||
          status == CourseIntakeStatus.updating ||
          status == CourseIntakeStatus.failure);

  CourseIntakeState copyWith({
    CourseIntakeStatus? status,
    bool? noOpenClass,
    bool? subscribed,
    Failure? loadFailure,
    Failure? updateFailure,
    int? updateRevision,
  }) {
    return CourseIntakeState(
      status: status ?? this.status,
      noOpenClass: noOpenClass ?? this.noOpenClass,
      subscribed: subscribed ?? this.subscribed,
      loadFailure: loadFailure,
      updateFailure: updateFailure,
      updateRevision: updateRevision ?? this.updateRevision,
    );
  }

  @override
  List<Object?> get props => [
    status,
    noOpenClass,
    subscribed,
    loadFailure,
    updateFailure,
    updateRevision,
  ];
}
