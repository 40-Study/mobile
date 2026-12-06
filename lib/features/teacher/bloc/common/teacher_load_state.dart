import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';

enum TeacherLoadStatus { initial, loading, success, failure }

/// State tải một khối dữ liệu; [data] được giữ khi refresh/refresh lỗi.
@immutable
class TeacherLoadState<T> extends Equatable {
  const TeacherLoadState({
    this.status = TeacherLoadStatus.initial,
    this.data,
    this.hasData = false,
    this.failure,
  });

  final TeacherLoadStatus status;
  final T? data;

  /// true khi đã có ít nhất một lần tải thành công (T có thể nullable).
  final bool hasData;
  final Failure? failure;

  bool get isLoading =>
      status == TeacherLoadStatus.initial ||
      status == TeacherLoadStatus.loading;

  /// Đang tải lại khi vẫn còn dữ liệu cũ để hiển thị.
  bool get isRefreshing => status == TeacherLoadStatus.loading && hasData;

  TeacherLoadState<T> copyWith({
    TeacherLoadStatus? status,
    T? Function()? data,
    bool? hasData,
    Failure? Function()? failure,
  }) => TeacherLoadState<T>(
    status: status ?? this.status,
    data: data == null ? this.data : data(),
    hasData: hasData ?? this.hasData,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [status, data, hasData, failure];
}

/// Chuyển trạng thái tải dùng chung cho các cubit giáo viên.
extension TeacherLoadTransitions<T> on TeacherLoadState<T> {
  /// Bắt đầu tải: [keepData] giữ dữ liệu đang hiện (refresh).
  TeacherLoadState<T> loading({required bool keepData}) {
    final keep = keepData && hasData;

    return TeacherLoadState<T>(
      status: TeacherLoadStatus.loading,
      data: keep ? data : null,
      hasData: keep,
    );
  }

  /// Tải xong: lỗi thì giữ dữ liệu cũ (nếu có).
  TeacherLoadState<T> loaded(ApiResult<T> result) => result.when(
    success: (value) => TeacherLoadState<T>(
      status: TeacherLoadStatus.success,
      data: value,
      hasData: true,
    ),
    failure: (failure) =>
        copyWith(status: TeacherLoadStatus.failure, failure: () => failure),
  );
}
