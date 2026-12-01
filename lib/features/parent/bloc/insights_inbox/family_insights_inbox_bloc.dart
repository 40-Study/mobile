import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_event.dart';
import 'package:study/features/parent/bloc/insights_inbox/family_insights_inbox_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';

class FamilyInsightsInboxBloc
    extends Bloc<FamilyInsightsInboxEvent, FamilyInsightsInboxState> {
  FamilyInsightsInboxBloc({
    required FamilyInsightsRepository insightsRepository,
    required ParentHomeRepository homeRepository,
  }) : _insightsRepo = insightsRepository,
       _homeRepo = homeRepository,
       super(const FamilyInsightsInboxInitial()) {
    on<FamilyInsightsInboxStarted>(_onStarted);
    on<FamilyInsightsInboxChildFilterChanged>(_onFilterChanged);
    on<FamilyInsightsInboxRefreshed>(_onRefreshed);
  }

  final FamilyInsightsRepository _insightsRepo;
  final ParentHomeRepository _homeRepo;
  String? _currentChildId;

  Future<void> _onStarted(
    FamilyInsightsInboxStarted event,
    Emitter<FamilyInsightsInboxState> emit,
  ) async {
    _currentChildId = event.initialChildId;
    await _loadData(emit);
  }

  Future<void> _onRefreshed(
    FamilyInsightsInboxRefreshed event,
    Emitter<FamilyInsightsInboxState> emit,
  ) async {
    await _loadData(emit);
  }

  Future<void> _onFilterChanged(
    FamilyInsightsInboxChildFilterChanged event,
    Emitter<FamilyInsightsInboxState> emit,
  ) async {
    _currentChildId = event.childId;
    final currentState = state;
    if (currentState is FamilyInsightsInboxSuccess) {
      final filtered = _filterInsights(
        currentState.allInsights,
        _currentChildId,
      );
      emit(
        currentState.copyWith(
          selectedChildId: _currentChildId,
          clearSelectedChild: _currentChildId == null,
          insights: filtered,
        ),
      );
    }
  }

  Future<void> _loadData(Emitter<FamilyInsightsInboxState> emit) async {
    final current = state;
    if (current is FamilyInsightsInboxLoading) return;
    if (current is FamilyInsightsInboxSuccess) {
      if (current.isRefreshing) return;
      emit(current.copyWith(isRefreshing: true, clearRefreshFailure: true));
    } else {
      emit(const FamilyInsightsInboxLoading());
    }
    try {
      final (childrenList, insightsResult) = await (
        _homeRepo.getChildren(),
        _insightsRepo.getInsights(),
      ).wait;
      if (isClosed) return;
      insightsResult.when(
        success: (insightsList) {
          final latest = state;
          final previous = latest is FamilyInsightsInboxSuccess ? latest : null;
          final filtered = _filterInsights(insightsList, _currentChildId);
          emit(
            previous?.copyWith(
                  allInsights: insightsList,
                  insights: filtered,
                  children: childrenList,
                  isRefreshing: false,
                ) ??
                FamilyInsightsInboxSuccess(
                  allInsights: insightsList,
                  insights: filtered,
                  children: childrenList,
                  selectedChildId: _currentChildId,
                ),
          );
        },
        failure: (f) => _emitFailure(emit, f),
      );
    } on ParallelWaitError<
      (List<FamilyScopeChild>?, ApiResult<List<FamilyInsightItem>>?),
      (AsyncError?, AsyncError?)
    > catch (e) {
      if (isClosed) return;
      final error = e.errors.$1?.error ?? e.errors.$2?.error;
      _emitFailure(emit, _toFailure(error ?? e));
    } catch (e) {
      if (isClosed) return;
      _emitFailure(emit, _toFailure(e));
    }
  }

  // Giữ card cũ khi refresh lỗi; lần đầu lỗi => màn lỗi
  void _emitFailure(Emitter<FamilyInsightsInboxState> emit, Failure failure) {
    final latest = state;
    emit(
      latest is FamilyInsightsInboxSuccess
          ? latest.copyWith(isRefreshing: false, refreshFailure: failure)
          : FamilyInsightsInboxFailure(failure),
    );
  }

  List<FamilyInsightItem> _filterInsights(
    List<FamilyInsightItem> all,
    String? childId,
  ) {
    if (childId == null) return all;
    return all.where((item) => item.childId == childId).toList();
  }

  Failure _toFailure(Object error) => switch (error) {
    Failure failure => failure,
    DioException(:final error?) when error is Failure => error,
    DioException e => DioErrorMapper.map(e),
    TimeoutException() => const NetworkFailure(),
    _ => const UnknownFailure(),
  };
}
