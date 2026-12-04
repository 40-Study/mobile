import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/bloc/absence/student_absence_list_state.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

export 'student_absence_list_state.dart';

/// Đơn xin phép của học viên (gồm đơn phụ huynh gửi): lọc, phân trang, huỷ.
class StudentAbsenceListCubit extends Cubit<StudentAbsenceListState> {
  StudentAbsenceListCubit(this._repository)
    : super(const StudentAbsenceListState());

  final StudentAbsenceRepository _repository;
  int _request = 0;
  int _noticeSeq = 0;

  Future<void> load() => _fetch(refresh: true);

  Future<void> loadMore() => _fetch(refresh: false);

  Future<void> changeFilter(AbsenceRequestStatus? filter) async {
    if (isClosed || filter == state.filter) return;
    emit(state.copyWith(filter: () => filter, items: const [], page: 0));
    await _fetch(refresh: true);
  }

  Future<void> cancel(String requestId) async {
    final target = state.items.where((r) => r.id == requestId).firstOrNull;
    // Đơn phụ huynh gửi: backend 403 → không gọi
    if (isClosed ||
        state.cancellingIds.contains(requestId) ||
        target == null ||
        !target.canStudentCancel) {
      return;
    }
    emit(state.copyWith(cancellingIds: {...state.cancellingIds, requestId}));
    final result = await _repository.cancelRequest(requestId);
    if (isClosed) return;
    final remaining = {...state.cancellingIds}..remove(requestId);
    result.when(
      success: (updated) {
        final filter = state.filter;
        emit(
          state.copyWith(
            items: [
              for (final item in state.items)
                if (item.id != requestId)
                  item
                // Giữ đơn nếu vẫn khớp filter sau khi huỷ
                else if (filter == null || filter == updated.status)
                  updated,
            ],
            cancellingIds: remaining,
            notice: () => StudentAbsenceNotice(
              StudentAbsenceNoticeKind.cancelled,
              ++_noticeSeq,
            ),
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          cancellingIds: remaining,
          notice: () => StudentAbsenceNotice(
            StudentAbsenceNoticeKind.cancelFailed,
            ++_noticeSeq,
            failure: failure,
          ),
        ),
      ),
    );
    // Đơn đã được xử lý / không còn → tải lại để hiện trạng thái thật
    final failure = result.errorOrNull;
    if (failure is ServerFailure &&
        (failure.code == 'ERR_ABSENCE_REQUEST_NOT_PENDING' ||
            failure.statusCode == 404)) {
      await load();
    }
  }

  Future<void> _fetch({required bool refresh}) async {
    if (isClosed) return;
    if (!refresh &&
        (!state.hasMore ||
            state.loadingMore ||
            state.status == StudentAbsenceListStatus.loading)) {
      return;
    }
    final request = ++_request;
    final filter = state.filter;
    final page = refresh ? 1 : state.page + 1;
    emit(
      state.copyWith(
        status: refresh ? StudentAbsenceListStatus.loading : state.status,
        loadingMore: !refresh,
        failure: () => null,
        failedOnLoadMore: false,
      ),
    );
    final result = await _repository.getRequests(page: page, status: filter);
    // Bỏ phản hồi cũ (đổi filter / refresh giữa chừng)
    if (isClosed || request != _request) return;
    result.when(
      success: (data) {
        final merged = refresh ? data.items : [...state.items, ...data.items];
        final unique = {for (final item in merged) item.id: item};
        emit(
          state.copyWith(
            status: StudentAbsenceListStatus.success,
            items: unique.values.toList(),
            page: data.page,
            hasMore: data.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: refresh ? StudentAbsenceListStatus.failure : state.status,
          loadingMore: false,
          failure: () => failure,
          failedOnLoadMore: !refresh,
        ),
      ),
    );
  }
}
