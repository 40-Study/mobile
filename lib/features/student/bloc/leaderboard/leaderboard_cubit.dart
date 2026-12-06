import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// Meta theo convention Bloc hiện có, không thêm dependency.
// ignore: depend_on_referenced_packages
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_models.dart';
import 'package:study/features/student/data/leaderboard/leaderboard_repository.dart';

enum LeaderboardStatus { initial, loading, success, failure }

@immutable
class LeaderboardState extends Equatable {
  const LeaderboardState({
    this.status = LeaderboardStatus.initial,
    this.period = LeaderboardPeriod.weekly,
    this.classId = '',
    this.classes = const [],
    this.entries = const [],
    this.myEntry,
    this.failure,
    this.classesFailure,
    this.myRankFailure,
  });

  final LeaderboardStatus status;
  final LeaderboardPeriod period;
  final String classId;
  final List<LeaderboardClass> classes;
  final List<LeaderboardEntry> entries;
  final LeaderboardEntry? myEntry;
  final Failure? failure;
  final Failure? classesFailure;
  final Failure? myRankFailure;

  LeaderboardState copyWith({
    LeaderboardStatus? status,
    LeaderboardPeriod? period,
    String? classId,
  }) => LeaderboardState(
    status: status ?? this.status,
    period: period ?? this.period,
    classId: classId ?? this.classId,
    classes: classes,
    entries: entries,
    myEntry: myEntry,
    failure: failure,
    classesFailure: classesFailure,
    myRankFailure: myRankFailure,
  );

  @override
  List<Object?> get props => [
    status,
    period,
    classId,
    List.of(classes),
    List.of(entries),
    myEntry,
    failure,
    classesFailure,
    myRankFailure,
  ];

  @override
  String toString() => 'LeaderboardState($status, $period)';
}

class LeaderboardCubit extends Cubit<LeaderboardState> {
  LeaderboardCubit(this._repository) : super(const LeaderboardState());

  final LeaderboardRepository _repository;
  int _request = 0;

  Future<void> selectPeriod(LeaderboardPeriod period) async {
    if (isClosed || state.period == period) return;
    emit(state.copyWith(period: period));
    await load();
  }

  Future<void> selectClass(String id) async {
    if (isClosed || state.classId == id) return;
    if (id.isNotEmpty && !state.classes.any((item) => item.id == id)) return;
    emit(state.copyWith(classId: id));
    await load();
  }

  Future<void> load() async {
    if (isClosed) return;
    final request = ++_request;
    final period = state.period;
    var classId = state.classId;
    emit(
      LeaderboardState(
        status: LeaderboardStatus.loading,
        period: period,
        classId: classId,
        classes: state.classes,
      ),
    );
    final classesResult = await _repository.getClasses();
    if (isClosed || request != _request) return;
    final classes = classesResult.valueOrNull ?? state.classes;
    if (classesResult.isSuccess && !classes.any((item) => item.id == classId)) {
      classId = '';
    }
    final boardFuture = _repository.getBoard(period: period, classId: classId);
    // My-rank API chỉ có phạm vi toàn hệ thống.
    final rankFuture = classId.isEmpty ? _repository.getMyRank(period) : null;
    final boardResult = await boardFuture;
    final rankResult = await rankFuture;
    if (isClosed || request != _request) return;
    final entries =
        boardResult.valueOrNull?.entries ?? const <LeaderboardEntry>[];
    var myEntry = rankResult?.valueOrNull;
    if (classId.isNotEmpty) {
      for (final entry in entries) {
        if (entry.isMe) {
          myEntry = entry;
          break;
        }
      }
    }
    emit(
      LeaderboardState(
        status: boardResult.isSuccess
            ? LeaderboardStatus.success
            : LeaderboardStatus.failure,
        period: period,
        classId: classId,
        classes: List.unmodifiable(classes),
        entries: entries,
        myEntry: myEntry,
        failure: boardResult.errorOrNull,
        classesFailure: classesResult.errorOrNull,
        myRankFailure: rankResult?.errorOrNull,
      ),
    );
  }
}
