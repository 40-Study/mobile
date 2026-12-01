import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';

enum ContestDetailStatus { initial, loading, success, failure }

@immutable
class ContestDetailState extends Equatable {
  const ContestDetailState({
    this.status = ContestDetailStatus.initial,
    this.detail,
    this.failure,
    this.joining = false,
    this.joinFailure,
  });

  final ContestDetailStatus status;
  final ContestDetail? detail;
  final Failure? failure;
  final bool joining;
  final Failure? joinFailure;

  ContestDetailState copyWith({
    ContestDetailStatus? status,
    ContestDetail? Function()? detail,
    Failure? Function()? failure,
    bool? joining,
    Failure? Function()? joinFailure,
  }) => ContestDetailState(
    status: status ?? this.status,
    detail: detail != null ? detail() : this.detail,
    failure: failure != null ? failure() : this.failure,
    joining: joining ?? this.joining,
    joinFailure: joinFailure != null ? joinFailure() : this.joinFailure,
  );

  @override
  List<Object?> get props => [status, detail, failure, joining, joinFailure];
}

class ContestDetailCubit extends Cubit<ContestDetailState> {
  ContestDetailCubit(this._repository) : super(const ContestDetailState());

  final ContestRepository _repository;

  String? _slug;
  int _request = 0;

  Future<void> load(String slug) async {
    _slug = slug;
    final request = ++_request;
    // Giữ detail cũ khi refresh cùng slug
    final keep = state.detail?.summary.slug == slug;
    emit(
      ContestDetailState(
        status: ContestDetailStatus.loading,
        detail: keep ? state.detail : null,
      ),
    );
    final result = await _repository.detail(slug);
    if (isClosed || request != _request) return;
    result.when(
      success: (detail) => emit(
        ContestDetailState(status: ContestDetailStatus.success, detail: detail),
      ),
      failure: (failure) => emit(
        state.copyWith(
          status: ContestDetailStatus.failure,
          failure: () => failure,
        ),
      ),
    );
  }

  Future<void> refresh() async {
    final slug = _slug;
    if (slug == null) return;
    await load(slug);
  }

  /// Đăng ký; chặn bấm lặp, thành công thì tải lại để lấy viewer mới.
  Future<void> join() async {
    final detail = state.detail;
    if (detail == null || state.joining || !detail.canJoin) return;
    emit(state.copyWith(joining: true, joinFailure: () => null));
    final result = await _repository.join(detail.summary.id);
    if (isClosed) return;
    final failure = result.errorOrNull;
    // Đã đăng ký từ thiết bị khác → coi như thành công
    if (failure == null || failure.code == 'CONTEST_ALREADY_JOINED') {
      emit(state.copyWith(joining: false));
      await refresh();
      return;
    }
    emit(state.copyWith(joining: false, joinFailure: () => failure));
  }
}
