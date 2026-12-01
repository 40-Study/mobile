import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_event.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_state.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class ParentLearningBloc
    extends Bloc<ParentLearningEvent, ParentLearningState> {
  ParentLearningBloc(this._learningRepo) : super(const ParentLearningState()) {
    on<ParentLearningStarted>(_onStarted);
    on<ParentLearningChildSelected>(_onChildSelected);
    on<ParentLearningRefreshed>((_, emit) => _reload(emit));
    on<ParentLearningChildrenChanged>((_, emit) async {
      // Chưa Started thì để Started tự load, tránh gọi API thừa
      if (state.status == ParentLearningStatus.initial) return;
      await _reload(emit);
    });
  }

  final ParentLearningRepository _learningRepo;
  // Con được chọn gần nhất, set đồng bộ để reload không ghi đè lựa chọn mới
  String? _selectedChildId;
  // Phiên tải family scope (start/reload) và phiên chọn con
  int _scopeSeq = 0;
  int _selectSeq = 0;

  Future<void> _onStarted(
    ParentLearningStarted event,
    Emitter<ParentLearningState> emit,
  ) async {
    final seq = ++_scopeSeq;
    emit(state.copyWith(status: ParentLearningStatus.loading));

    try {
      final children = await _learningRepo.getChildren();
      if (seq != _scopeSeq) return;
      final allHubData = await _learningRepo.getAllLearningHubData();
      if (seq != _scopeSeq) return;

      // Mặc định chọn con đầu tiên nếu có,
      // hoặc giữ null nếu phụ huynh muốn xem tất cả
      final selectedId = children.isNotEmpty ? children.first.id : null;
      _selectedChildId = selectedId;
      // Scope mới → bỏ các GET chọn con đang chờ
      _selectSeq++;
      final hubData = selectedId != null ? allHubData[selectedId] : null;

      emit(
        state.copyWith(
          status: ParentLearningStatus.success,
          errorMessage: () => null,
          children: children,
          selectedChildId: () => selectedId,
          hubData: () => hubData,
          allHubData: allHubData,
        ),
      );
    } catch (e) {
      if (seq != _scopeSeq) return;
      AppLogger.w('ParentLearningBloc: load hub failed', e);
      emit(
        state.copyWith(
          status: ParentLearningStatus.failure,
          // UI map status failure sang chuỗi l10n, không lộ exception thô
          errorMessage: () => null,
        ),
      );
    }
  }

  Future<void> _onChildSelected(
    ParentLearningChildSelected event,
    Emitter<ParentLearningState> emit,
  ) async {
    final selectedId = event.childId;

    if (selectedId == null) {
      return;
    }

    _selectedChildId = selectedId;
    final selectSeq = ++_selectSeq;
    final scopeSeq = _scopeSeq;

    // Chọn 1 con cụ thể
    var hubData = state.allHubData[selectedId];
    if (hubData == null) {
      try {
        hubData = await _learningRepo.getLearningHubData(selectedId);
      } catch (_) {
        // Giữ nguyên fallback nếu có
      }
      // Đã chọn con khác hoặc scope đã reload → bỏ response cũ
      if (selectSeq != _selectSeq || scopeSeq != _scopeSeq) return;
    }
    // Con không còn trong list hoặc đã bị thay lựa chọn → không emit
    if (_selectedChildId != selectedId ||
        !state.children.any((c) => c.id == selectedId)) {
      return;
    }

    emit(
      state.copyWith(selectedChildId: () => selectedId, hubData: () => hubData),
    );
  }

  Future<void> _reload(Emitter<ParentLearningState> emit) async {
    final seq = ++_scopeSeq;
    // Emit loading để màn lỗi hiện spinner khi bấm "Thử lại"
    emit(state.copyWith(status: ParentLearningStatus.loading));
    try {
      final children = await _learningRepo.getChildren();
      if (seq != _scopeSeq) return;
      final allHubData = await _learningRepo.getAllLearningHubData();
      if (seq != _scopeSeq) return;
      // Con đang chọn đã bị gỡ → fallback con đầu tiên
      final previousId = _selectedChildId ?? state.selectedChildId;
      final currentSelectedId = children.any((c) => c.id == previousId)
          ? previousId
          : children.firstOrNull?.id;
      _selectedChildId = currentSelectedId;
      // Scope mới → bỏ các GET chọn con đang chờ
      _selectSeq++;
      final hubData = currentSelectedId != null
          ? allHubData[currentSelectedId]
          : null;

      emit(
        state.copyWith(
          status: ParentLearningStatus.success,
          errorMessage: () => null,
          children: children,
          selectedChildId: () => currentSelectedId,
          hubData: () => hubData,
          allHubData: allHubData,
        ),
      );
    } catch (e) {
      if (seq != _scopeSeq) return;
      AppLogger.w('ParentLearningBloc: load hub failed', e);
      emit(
        state.copyWith(
          status: ParentLearningStatus.failure,
          // UI map status failure sang chuỗi l10n, không lộ exception thô
          errorMessage: () => null,
        ),
      );
    }
  }
}
