import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

enum VoucherHubStatus { loading, success, failure }

enum VoucherHubNotice { saved, unsaved }

@immutable
class VoucherHubState extends Equatable {
  VoucherHubState({
    this.status = VoucherHubStatus.loading,
    List<Voucher> publicVouchers = const [],
    List<SavedVoucher> saved = const [],
    this.failure,
    Set<String> busy = const {},
    this.notice,
    this.actionFailure,
    this.revision = 0,
  }) : publicVouchers = List.unmodifiable(publicVouchers),
       saved = List.unmodifiable(saved),
       busy = Set.unmodifiable(busy);

  final VoucherHubStatus status;
  final List<Voucher> publicVouchers;
  final List<SavedVoucher> saved;
  final Failure? failure;

  /// voucherId đang lưu / bỏ lưu
  final Set<String> busy;
  final VoucherHubNotice? notice;
  final Failure? actionFailure;
  final int revision;

  Set<String> get savedIds => {for (final s in saved) s.voucherId};

  VoucherHubState copyWith({
    VoucherHubStatus? status,
    List<Voucher>? publicVouchers,
    List<SavedVoucher>? saved,
    Failure? failure,
    Set<String>? busy,
    VoucherHubNotice? notice,
    Failure? actionFailure,
    int? revision,
  }) => VoucherHubState(
    status: status ?? this.status,
    publicVouchers: publicVouchers ?? this.publicVouchers,
    saved: saved ?? this.saved,
    failure: failure,
    busy: busy ?? this.busy,
    notice: notice,
    actionFailure: actionFailure,
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [
    status,
    publicVouchers,
    saved,
    failure,
    busy,
    notice,
    actionFailure,
    revision,
  ];
}

/// Kho voucher: tab Công khai (`/vouchers/public`) + Đã lưu (`/vouchers/me`).
class VoucherHubCubit extends Cubit<VoucherHubState> {
  VoucherHubCubit(this._repository) : super(VoucherHubState());

  final CommerceRepository _repository;
  int _request = 0;

  Future<void> load() async {
    final request = ++_request;
    emit(state.copyWith(status: VoucherHubStatus.loading));
    final results = await (
      _repository.publicVouchers(),
      _repository.myVouchers(),
    ).wait;
    if (isClosed || request != _request) return;
    final failure = results.$1.errorOrNull ?? results.$2.errorOrNull;
    if (failure != null) {
      emit(state.copyWith(status: VoucherHubStatus.failure, failure: failure));
      return;
    }
    emit(
      state.copyWith(
        status: VoucherHubStatus.success,
        publicVouchers: results.$1.valueOrNull!.items,
        saved: results.$2.valueOrNull!.items,
      ),
    );
  }

  Future<void> save(String voucherId) async {
    if (state.busy.contains(voucherId) || state.savedIds.contains(voucherId)) {
      return;
    }
    await _mutate(voucherId, () => _repository.saveVoucher(voucherId), true);
  }

  Future<void> unsave(String voucherId) async {
    if (state.busy.contains(voucherId)) return;
    await _mutate(voucherId, () => _repository.unsaveVoucher(voucherId), false);
  }

  Future<void> _mutate(
    String voucherId,
    Future<ApiResult<void>> Function() call,
    bool saving,
  ) async {
    emit(state.copyWith(busy: {...state.busy, voucherId}));
    final result = await call();
    if (isClosed) return;
    final busy = {...state.busy}..remove(voucherId);
    final failure = result.errorOrNull;
    if (failure != null) {
      emit(
        state.copyWith(
          busy: busy,
          actionFailure: failure,
          revision: state.revision + 1,
        ),
      );
      return;
    }
    // Đọc lại ví để có eligible/ineligible_reason đúng từ server
    final mine = await _repository.myVouchers();
    if (isClosed) return;
    emit(
      state.copyWith(
        busy: busy,
        saved:
            mine.valueOrNull?.items ??
            (saving
                ? state.saved
                : state.saved.where((s) => s.voucherId != voucherId).toList()),
        notice: saving ? VoucherHubNotice.saved : VoucherHubNotice.unsaved,
        revision: state.revision + 1,
      ),
    );
  }
}
