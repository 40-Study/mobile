import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/ai_report/child_ai_report_state.dart';
import 'package:study/features/parent/data/analytics/child_report_period.dart';
import 'package:study/features/parent/repository/ai_report/child_ai_report_repository.dart';

class ChildAiReportCubit extends Cubit<ChildAiReportState> {
  ChildAiReportCubit(this._repository, this._childId)
    : super(const ChildAiReportState());

  final ChildAiReportRepository _repository;
  final String _childId;

  int _requestId = 0;

  /// Load lần đầu và nút "Làm mới" (backend tính lại mỗi lần GET).
  Future<void> load() async {
    // Prevent duplicate request
    if (state.status == ChildAiReportStatus.loading) return;
    await _fetch();
  }

  Future<void> periodChanged(ChildReportPeriod period) async {
    if (period == state.period) return;
    emit(state.copyWith(period: period, report: () => null));
    await _fetch();
  }

  Future<void> _fetch() async {
    final id = ++_requestId;
    final period = state.period;
    emit(
      state.copyWith(status: ChildAiReportStatus.loading, failure: () => null),
    );
    final result = await _repository.fetchReport(_childId, period);
    // Bỏ response cũ khi đã đổi kỳ/close
    if (isClosed || id != _requestId) return;
    result.when(
      success: (report) => emit(
        state.copyWith(
          status: ChildAiReportStatus.success,
          report: () => report,
          failure: () => null,
        ),
      ),
      failure: (f) => emit(
        state.copyWith(status: ChildAiReportStatus.failure, failure: () => f),
      ),
    );
  }
}
