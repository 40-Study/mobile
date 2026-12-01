import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/schedule/parent_timetable_state.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';
import 'package:study/features/parent/repository/parent_schedule_timetable_repository.dart';

class ParentTimetableCubit extends Cubit<ParentTimetableState> {
  ParentTimetableCubit(this._repository) : super(const ParentTimetableState());

  final ParentScheduleTimetableRepository _repository;
  int _requestId = 0;

  /// Tải thời khoá biểu cho các con; gọi lại khi đổi con hoặc kéo làm mới.
  Future<void> load(List<String> childIds) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        status: ParentTimetableStatus.loading,
        childIds: childIds,
        clearFailure: true,
      ),
    );
    if (childIds.isEmpty) {
      emit(
        state.copyWith(status: ParentTimetableStatus.success, timetables: []),
      );
      return;
    }

    final results = await Future.wait(childIds.map(_repository.getTimetable));
    // Bỏ response cũ khi đã đổi con / cubit đã đóng
    if (isClosed || requestId != _requestId) return;

    final timetables = <ParentChildTimetable>[];
    Failure? failure;
    for (final r in results) {
      r.when(success: timetables.add, failure: (f) => failure ??= f);
    }
    // 1 con lỗi => báo lỗi cả khối, không hiện TKB thiếu như thể đủ
    emit(
      failure != null
          ? state.copyWith(
              status: ParentTimetableStatus.failure,
              failure: failure,
              timetables: [],
            )
          : state.copyWith(
              status: ParentTimetableStatus.success,
              timetables: timetables,
            ),
    );
  }

  Future<void> retry() => load(state.childIds);
}
