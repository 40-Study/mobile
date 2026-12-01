import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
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
    on<FamilyInsightsInboxMarkAllAsRead>(_onMarkAllAsRead);
    on<FamilyInsightsInboxSendEncouraged>(_onSendEncouraged);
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

  Future<void> _onMarkAllAsRead(
    FamilyInsightsInboxMarkAllAsRead event,
    Emitter<FamilyInsightsInboxState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FamilyInsightsInboxSuccess) return;

    try {
      await _insightsRepo.markAllAsRead();
      final latest = state;
      if (latest is! FamilyInsightsInboxSuccess) return;
      final updatedAll = latest.allInsights
          .map((i) => i.copyWith(isRead: true))
          .toList();
      final updatedFiltered = latest.insights
          .map((i) => i.copyWith(isRead: true))
          .toList();

      emit(latest.copyWith(allInsights: updatedAll, insights: updatedFiltered));
    } catch (_) {}
  }

  Future<void> _onSendEncouraged(
    FamilyInsightsInboxSendEncouraged event,
    Emitter<FamilyInsightsInboxState> emit,
  ) async {
    final currentState = state;
    if (currentState is! FamilyInsightsInboxSuccess) return;
    // Prevent duplicate simulation cho cùng insight.
    if (currentState.encouragingIds.contains(event.insightId) ||
        currentState.encouragedIds.contains(event.insightId) ||
        !currentState.allInsights.any(
          (item) =>
              item.id == event.insightId &&
              item.isPreview &&
              !item.hasEncouraged,
        )) {
      return;
    }

    emit(
      currentState.copyWith(
        encouragingIds: {...currentState.encouragingIds, event.insightId},
        clearEncourageError: true,
      ),
    );

    try {
      await _insightsRepo.sendEncouragement(event.insightId);
    } catch (e) {
      final latest = state;
      if (latest is! FamilyInsightsInboxSuccess) return;
      emit(
        latest.copyWith(
          encouragingIds: Set<String>.of(latest.encouragingIds)
            ..remove(event.insightId),
          encourageFailure: _toFailure(e),
        ),
      );
      return;
    }

    // Chỉ đánh dấu simulation sau khi repository hoàn tất
    final latest = state;
    if (latest is! FamilyInsightsInboxSuccess) return;
    FamilyInsightItem markSent(FamilyInsightItem item) =>
        item.id == event.insightId ? item.copyWith(hasEncouraged: true) : item;

    emit(
      latest.copyWith(
        encouragedIds: {...latest.encouragedIds, event.insightId},
        clearEncourageError: true,
        encouragingIds: Set<String>.of(latest.encouragingIds)
          ..remove(event.insightId),
        allInsights: latest.allInsights.map(markSent).toList(),
        insights: latest.insights.map(markSent).toList(),
      ),
    );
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
      final results = await Future.wait([
        _homeRepo.getChildren(),
        _insightsRepo.getInsights(),
      ]);

      final childrenList = results[0] as List<FamilyScopeChild>;
      final insightsList = results[1] as List<FamilyInsightItem>;

      final latest = state;
      final previous = latest is FamilyInsightsInboxSuccess ? latest : null;
      final simulatedIds = previous?.encouragedIds ?? const <String>{};
      final merged = insightsList
          .map(
            (item) => simulatedIds.contains(item.id) && item.isPreview
                ? item.copyWith(hasEncouraged: true)
                : item,
          )
          .toList();
      final filtered = _filterInsights(merged, _currentChildId);

      emit(
        previous?.copyWith(
              allInsights: merged,
              insights: filtered,
              children: childrenList,
              isRefreshing: false,
            ) ??
            FamilyInsightsInboxSuccess(
              allInsights: merged,
              insights: filtered,
              children: childrenList,
              selectedChildId: _currentChildId,
            ),
      );
    } catch (e) {
      final latest = state;
      final failure = _toFailure(e);
      emit(
        latest is FamilyInsightsInboxSuccess
            ? latest.copyWith(isRefreshing: false, refreshFailure: failure)
            : FamilyInsightsInboxFailure(failure),
      );
    }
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
    TimeoutException() => const NetworkFailure(),
    UnsupportedError() => const ServerFailure(
      code: familyInsightsUnavailableCode,
    ),
    _ => const UnknownFailure(),
  };
}
