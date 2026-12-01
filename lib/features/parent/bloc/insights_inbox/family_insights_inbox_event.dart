import 'package:equatable/equatable.dart';

sealed class FamilyInsightsInboxEvent extends Equatable {
  const FamilyInsightsInboxEvent();

  @override
  List<Object?> get props => [];
}

class FamilyInsightsInboxStarted extends FamilyInsightsInboxEvent {
  const FamilyInsightsInboxStarted({this.initialChildId});

  final String? initialChildId;

  @override
  List<Object?> get props => [initialChildId];
}

class FamilyInsightsInboxChildFilterChanged extends FamilyInsightsInboxEvent {
  const FamilyInsightsInboxChildFilterChanged(this.childId);

  final String? childId;

  @override
  List<Object?> get props => [childId];
}

class FamilyInsightsInboxRefreshed extends FamilyInsightsInboxEvent {
  const FamilyInsightsInboxRefreshed();
}
