import 'package:bloc/bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/absence/child_absence_list_state.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';

export 'child_absence_list_state.dart';

class ChildAbsenceListCubit extends Cubit<ChildAbsenceListState> {
  ChildAbsenceListCubit(this._repository, {required this.childId})
    : super(const ChildAbsenceListState());

  final ChildAbsenceRepository _repository;
  final String childId;
  int _request = 0;
  int _noticeSeq = 0;

  Future<void> load() => _fetch(refresh: true);

  Future<void> loadMore() => _fetch(refresh: false);

  Future<void> changeFilter(AbsenceRequestStatus? filter) async {
    if (isClosed || filter == state.filter) return;
    emit(state.copyWith(filter: () => filter, items: const [], page: 0));
    await _fetch(refresh: true);
  }

  /// Thêm đơn vừa tạo lên đầu list nếu khớp filter, không cần gọi lại API.
  void requestCreated(AbsenceRequest request) {
    if (isClosed) return;
    final filter = state.filter;
    if (filter != null && filter != request.status) return;
    emit(
      state.copyWith(
        items: [request, ...state.items.where((item) => item.id != request.id)],
      ),
    );
  }

  Future<void> cancel(String requestId) async {
    if (isClosed || state.cancellingIds.contains(requestId)) return;
    emit(state.copyWith(cancellingIds: {...state.cancellingIds, requestId}));
    final result = await _repository.cancelRequest(childId, requestId);
    if (isClosed) return;
    final remaining = {...state.cancellingIds}..remove(requestId);
    result.when(
      success: (updated) {
        final filter = state.filter;
        final items = <AbsenceRequest>[
          for (final item in state.items)
            if (item.id != requestId)
              item
            // Giữ đơn nếu vẫn khớp filter sau khi huỷ
            else if (filter == null || filter == updated.status)
              updated,
        ];
        emit(
          state.copyWith(
            items: items,
            cancellingIds: remaining,
            notice: () => ChildAbsenceNotice(
              ChildAbsenceNoticeKind.cancelled,
              ++_noticeSeq,
            ),
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          cancellingIds: remaining,
          notice: () => ChildAbsenceNotice(
            ChildAbsenceNoticeKind.cancelFailed,
            ++_noticeSeq,
            failure: failure,
          ),
        ),
      ),
    );
    // Đơn đã được xử lý / không còn → reload để hiện trạng thái thật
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
            state.status == ChildAbsenceListStatus.loading)) {
      return;
    }
    final request = ++_request;
    final filter = state.filter;
    final page = refresh ? 1 : state.page + 1;
    emit(
      state.copyWith(
        status: refresh ? ChildAbsenceListStatus.loading : state.status,
        loadingMore: !refresh,
        failure: () => null,
        failedOnLoadMore: false,
      ),
    );
    final result = await _repository.getRequests(
      childId,
      page: page,
      status: filter,
    );
    // Drop response cũ (đổi filter / refresh giữa chừng)
    if (isClosed || request != _request) return;
    result.when(
      success: (data) {
        final merged = refresh ? data.items : [...state.items, ...data.items];
        final unique = {for (final item in merged) item.id: item};
        emit(
          state.copyWith(
            status: ChildAbsenceListStatus.success,
            items: unique.values.toList(),
            page: data.page,
            hasMore: data.hasMore,
            loadingMore: false,
          ),
        );
      },
      failure: (failure) => emit(
        state.copyWith(
          status: refresh ? ChildAbsenceListStatus.failure : state.status,
          loadingMore: false,
          failure: () => failure,
          failedOnLoadMore: !refresh,
        ),
      ),
    );
  }
}
