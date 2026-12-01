import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/analytics/child_focus_state.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/analytics/child_focus_repository.dart';

class ChildFocusCubit extends Cubit<ChildFocusState> {
  ChildFocusCubit(this._repository, this._childId)
    : super(const ChildFocusState());

  final ChildFocusRepository _repository;
  final String _childId;

  // Token request mới nhất để bỏ response cũ
  int _requestId = 0;

  Future<void> load() async {
    // Prevent duplicate request
    if (state.status == ChildFocusStatus.loading) return;
    await _fetch();
  }

  Future<void> periodChanged(ChildReportPeriod period) async {
    if (period == state.period) return;
    // Đổi kỳ: data kỳ cũ không còn đúng → xoá
    emit(state.copyWith(period: period, data: () => null));
    await _fetch();
  }

  Future<void> _fetch() async {
    final id = ++_requestId;
    final period = state.period;
    emit(state.copyWith(status: ChildFocusStatus.loading, failure: () => null));
    final result = await _repository.fetchFocus(_childId, period);
    if (isClosed || id != _requestId) return;
    result.when(
      success: (series) => emit(
        state.copyWith(
          status: ChildFocusStatus.success,
          data: () => series,
          failure: () => null,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(status: ChildFocusStatus.failure, failure: () => f),
      ),
    );
  }
}
