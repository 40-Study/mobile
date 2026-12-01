import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_timetable_entry.dart';

enum ParentTimetableStatus { initial, loading, success, failure }

@immutable
class ParentTimetableState extends Equatable {
  const ParentTimetableState({
    this.status = ParentTimetableStatus.initial,
    this.childIds = const [],
    this.timetables = const [],
    this.failure,
  });

  final ParentTimetableStatus status;
  // Con đang hiển thị (theo FamilyScopeSelector)
  final List<String> childIds;
  final List<ParentChildTimetable> timetables;
  final Failure? failure;

  ParentTimetableState copyWith({
    ParentTimetableStatus? status,
    List<String>? childIds,
    List<ParentChildTimetable>? timetables,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return ParentTimetableState(
      status: status ?? this.status,
      childIds: childIds != null ? List.of(childIds) : this.childIds,
      timetables: timetables != null ? List.of(timetables) : this.timetables,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [status, childIds, timetables, failure];
}
