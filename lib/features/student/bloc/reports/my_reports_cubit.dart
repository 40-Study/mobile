import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';

enum MyReportsStatus { initial, loading, success, failure }

@immutable
class MyReportsState extends Equatable {
  const MyReportsState({
    this.status = MyReportsStatus.initial,
    this.items = const [],
    this.page = 0,
    this.total = 0,
    this.loadingMore = false,
    this.moreFailed = false,
    this.failure,
  });

  final MyReportsStatus status;
  final List<StudentReport> items;
  final int page;
  final int total;
  final bool loadingMore;

  /// Tải trang sau lỗi → dừng tự tải, chờ user bấm thử lại.
  final bool moreFailed;
  final Failure? failure;

  bool get hasMore => items.length < total;

  MyReportsState copyWith({
    MyReportsStatus? status,
    List<StudentReport>? items,
    int? page,
    int? total,
    bool? loadingMore,
    bool? moreFailed,
    Failure? failure,
  }) => MyReportsState(
    status: status ?? this.status,
    items: items != null ? List.of(items) : this.items,
    page: page ?? this.page,
    total: total ?? this.total,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailed: moreFailed ?? this.moreFailed,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    items,
    page,
    total,
    loadingMore,
    moreFailed,
    failure,
  ];
}

/// Danh sách báo cáo của tôi (GET /reports/my), tải thêm theo trang.
class MyReportsCubit extends Cubit<MyReportsState> {
  MyReportsCubit(this._repository) : super(const MyReportsState());

  final ReportsRepository _repository;
  int _request = 0;

  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    emit(MyReportsState(status: MyReportsStatus.loading, items: state.items));
    final result = await _repository.myReports();
    if (isClosed || request != _request) return;
    result.when(
      success: (page) => emit(
        MyReportsState(
          status: MyReportsStatus.success,
          items: page.items,
          page: 1,
          total: page.total,
        ),
      ),
      failure: (failure) => emit(
        MyReportsState(status: MyReportsStatus.failure, failure: failure),
      ),
    );
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status != MyReportsStatus.success ||
        state.loadingMore ||
        !state.hasMore) {
      return;
    }
    final request = _request;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    final result = await _repository.myReports(page: state.page + 1);
    // Drop response cũ nếu đã reload
    if (isClosed || request != _request) return;
    result.when(
      success: (page) {
        final known = {for (final r in state.items) r.id};
        emit(
          state.copyWith(
            items: [
              ...state.items,
              ...page.items.where((r) => !known.contains(r.id)),
            ],
            page: state.page + 1,
            total: page.items.isEmpty ? state.items.length : page.total,
            loadingMore: false,
          ),
        );
      },
      failure: (_) =>
          emit(state.copyWith(loadingMore: false, moreFailed: true)),
    );
  }
}

enum ReportDetailStatus { loading, success, failure }

@immutable
class ReportDetailState extends Equatable {
  const ReportDetailState({
    this.status = ReportDetailStatus.loading,
    this.report,
    this.failure,
  });

  final ReportDetailStatus status;
  final StudentReport? report;
  final Failure? failure;

  @override
  List<Object?> get props => [status, report, failure];
}

/// Chi tiết báo cáo (GET /reports/:id); hiện bản từ danh sách trong lúc tải.
class ReportDetailCubit extends Cubit<ReportDetailState> {
  ReportDetailCubit(this._repository, {StudentReport? initial})
    : super(ReportDetailState(report: initial));

  final ReportsRepository _repository;
  int _request = 0;

  Future<void> load(String id) async {
    if (isClosed) return;
    final request = ++_request;
    emit(ReportDetailState(report: state.report));
    final result = await _repository.getReport(id);
    if (isClosed || request != _request) return;
    result.when(
      success: (report) => emit(
        ReportDetailState(status: ReportDetailStatus.success, report: report),
      ),
      failure: (failure) => emit(
        ReportDetailState(
          status: ReportDetailStatus.failure,
          report: state.report,
          failure: failure,
        ),
      ),
    );
  }
}
