import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';

enum CodeContestRoomStatus { loading, success, failure }

@immutable
class CodeContestRoomState extends Equatable {
  const CodeContestRoomState({
    this.status = CodeContestRoomStatus.loading,
    this.session,
    this.failure,
    this.starting = false,
    this.finishing = false,
    this.actionFailure,
    this.clockOffset = Duration.zero,
  });

  final CodeContestRoomStatus status;
  final ContestCodeSession? session;
  final Failure? failure;
  final bool starting;
  final bool finishing;

  /// Lỗi bấm Bắt đầu / Kết thúc (giữ dữ liệu đang hiện).
  final Failure? actionFailure;

  /// `server_time - giờ máy` lúc tải → đồng hồ đếm ngược theo giờ server.
  final Duration clockOffset;

  CodeContestRoomState copyWith({
    CodeContestRoomStatus? status,
    ContestCodeSession? session,
    Failure? Function()? failure,
    bool? starting,
    bool? finishing,
    Failure? Function()? actionFailure,
    Duration? clockOffset,
  }) => CodeContestRoomState(
    status: status ?? this.status,
    session: session ?? this.session,
    failure: failure != null ? failure() : this.failure,
    starting: starting ?? this.starting,
    finishing: finishing ?? this.finishing,
    actionFailure: actionFailure != null ? actionFailure() : this.actionFailure,
    clockOffset: clockOffset ?? this.clockOffset,
  );

  @override
  List<Object?> get props => [
    status,
    session,
    failure,
    starting,
    finishing,
    actionFailure,
    clockOffset,
  ];
}

/// Phòng thi lập trình: `GET /contests/:id/code`, start, finish.
class CodeContestRoomCubit extends Cubit<CodeContestRoomState> {
  CodeContestRoomCubit(this._repo, this.contestId, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const CodeContestRoomState());

  final CodeSubmissionRepository _repo;
  final String contestId;
  final DateTime Function() _clock;
  int _seq = 0;

  Future<void> load() async {
    final seq = ++_seq;
    if (state.session == null) {
      emit(state.copyWith(status: CodeContestRoomStatus.loading));
    }
    final res = await _repo.contestSession(contestId);
    if (isClosed || seq != _seq) return;
    res.when(
      success: _apply,
      failure: (f) => emit(
        state.copyWith(
          status: state.session == null
              ? CodeContestRoomStatus.failure
              : CodeContestRoomStatus.success,
          failure: () => f,
        ),
      ),
    );
  }

  Future<void> start() async {
    if (state.starting || state.finishing) return;
    emit(state.copyWith(starting: true, actionFailure: () => null));
    final res = await _repo.contestStart(contestId);
    if (isClosed) return;
    _afterAction(res);
  }

  Future<void> finish() async {
    if (state.starting || state.finishing) return;
    emit(state.copyWith(finishing: true, actionFailure: () => null));
    final res = await _repo.contestFinish(contestId);
    if (isClosed) return;
    _afterAction(res);
  }

  void _afterAction(ApiResult<ContestCodeSession> res) {
    ++_seq;
    res.when(
      success: (s) {
        emit(state.copyWith(starting: false, finishing: false));
        _apply(s);
      },
      failure: (f) => emit(
        state.copyWith(
          starting: false,
          finishing: false,
          actionFailure: () => f,
        ),
      ),
    );
  }

  void _apply(ContestCodeSession session) => emit(
    state.copyWith(
      status: CodeContestRoomStatus.success,
      session: session,
      failure: () => null,
      clockOffset: session.serverTime.difference(_clock()),
    ),
  );
}
