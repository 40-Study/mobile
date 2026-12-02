import 'package:bloc/bloc.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_state.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';

export 'child_attendance_state.dart';

class ChildAttendanceCubit extends Cubit<ChildAttendanceState> {
  ChildAttendanceCubit(
    this._repository, {
    required this.childId,
    ChildAbsenceRepository? absenceRepository,
  }) : _absence = absenceRepository,
       super(const ChildAttendanceState());

  final ChildAttendanceRepository _repository;
  final ChildAbsenceRepository? _absence;
  final String childId;
  int _request = 0;

  Future<void> load() async {
    await Future.wait([_fetch(refresh: true), _loadRequestCount()]);
  }

  // Số đơn đã gửi cho link "Đơn đã gửi (n)"; lỗi → giữ null, không chặn màn
  Future<void> _loadRequestCount() async {
    final repo = _absence;
    if (repo == null) return;
    final result = await repo.getRequests(childId, pageSize: 1);
    if (isClosed) return;
    final total = result.valueOrNull?.total;
    if (total != null) emit(state.copyWith(requestCount: () => total));
  }

  Future<void> loadMore() => _fetch(refresh: false);

  Future<void> _fetch({required bool refresh}) async {
    if (isClosed) return;
    // Prevent duplicate loadMore
    if (!refresh &&
        (!state.hasMore ||
            state.loadingMore ||
            state.status == ChildAttendanceLoadStatus.loading)) {
      return;
    }
    final request = ++_request;
    final page = refresh ? 1 : state.page + 1;
    emit(
      state.copyWith(
        status: refresh ? ChildAttendanceLoadStatus.loading : state.status,
        loadingMore: !refresh,
        failure: () => null,
        failedOnLoadMore: false,
      ),
    );
    final result = await _repository.getAttendance(childId, page: page);
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || request != _request) return;
    result.when(
      success: (data) {
        final merged = refresh
            ? data.records
            : [...state.records, ...data.records];
        final unique = {for (final r in merged) r.id: r};
        emit(
          state.copyWith(
            status: ChildAttendanceLoadStatus.success,
            records: unique.values.toList(),
            stats: () => data.stats,
            page: data.page,
            total: data.total,
            hasMore: data.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: refresh ? ChildAttendanceLoadStatus.failure : state.status,
          loadingMore: false,
          failure: () => failure,
          failedOnLoadMore: !refresh,
        ),
      ),
    );
  }
}
