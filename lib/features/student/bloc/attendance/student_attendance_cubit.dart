import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/models/student_attendance.dart';
import 'package:study/features/student/repository/student_records_repository.dart';

enum StudentAttendanceLoadStatus { initial, loading, success, failure }

@immutable
class StudentAttendanceState extends Equatable {
  const StudentAttendanceState({
    this.status = StudentAttendanceLoadStatus.initial,
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.failedOnLoadMore = false,
  });
  final StudentAttendanceLoadStatus status;
  final List<StudentAttendance> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;

  /// `true` khi [failure] đến từ loadMore; `false` khi từ tải lại trang 1.
  final bool failedOnLoadMore;

  StudentAttendanceState copyWith({
    StudentAttendanceLoadStatus? status,
    List<StudentAttendance>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? Function()? failure,
    bool? failedOnLoadMore,
  }) => StudentAttendanceState(
    status: status ?? this.status,
    items: items == null ? this.items : List.unmodifiable(items),
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    failure: failure == null ? this.failure : failure(),
    failedOnLoadMore: failedOnLoadMore ?? this.failedOnLoadMore,
  );

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    hasMore,
    loadingMore,
    failure,
    failedOnLoadMore,
  ];
}

class StudentAttendanceCubit extends Cubit<StudentAttendanceState> {
  StudentAttendanceCubit(this._repository)
    : super(const StudentAttendanceState());
  final StudentRecordsRepository _repository;
  int _request = 0;

  Future<void> load() => _fetch(refresh: true);
  Future<void> loadMore() => _fetch(refresh: false);

  Future<void> _fetch({required bool refresh}) async {
    if (isClosed) return;
    if (!refresh &&
        (!state.hasMore ||
            state.loadingMore ||
            state.status == StudentAttendanceLoadStatus.loading)) {
      return;
    }
    final request = ++_request;
    final page = refresh ? 1 : state.page + 1;
    emit(
      state.copyWith(
        status: refresh ? StudentAttendanceLoadStatus.loading : state.status,
        loadingMore: !refresh,
        failure: () => null,
        failedOnLoadMore: false,
      ),
    );
    final result = await _repository.getMyAttendances(page: page);
    if (isClosed || request != _request) return;
    result.when(
      success: (data) {
        final items = refresh ? data.items : [...state.items, ...data.items];
        final unique = {for (final item in items) item.id: item};
        emit(
          state.copyWith(
            status: StudentAttendanceLoadStatus.success,
            items: unique.values.toList(),
            page: data.page,
            hasMore: data.hasMore,
            loadingMore: false,
            failure: () => null,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: StudentAttendanceLoadStatus.failure,
          loadingMore: false,
          failure: () => failure,
          failedOnLoadMore: !refresh,
        ),
      ),
    );
  }
}
