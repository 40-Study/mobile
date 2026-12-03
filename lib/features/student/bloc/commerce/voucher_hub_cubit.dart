import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

enum VoucherHubStatus { loading, success, failure }

enum VoucherHubNotice { saved, unsaved }

/// Tab của kho voucher, dùng cho tải thêm
enum VoucherHubTab { public, saved }

@immutable
class VoucherHubState extends Equatable {
  VoucherHubState({
    this.status = VoucherHubStatus.loading,
    List<Voucher> publicVouchers = const [],
    List<SavedVoucher> saved = const [],
    this.publicTotal = 0,
    this.savedTotal = 0,
    Set<VoucherHubTab> loadingMore = const {},
    this.failure,
    Set<String> busy = const {},
    this.notice,
    this.actionFailure,
    this.revision = 0,
  }) : publicVouchers = List.unmodifiable(publicVouchers),
       saved = List.unmodifiable(saved),
       loadingMore = Set.unmodifiable(loadingMore),
       busy = Set.unmodifiable(busy);

  final VoucherHubStatus status;
  final List<Voucher> publicVouchers;
  final List<SavedVoucher> saved;

  /// `total_count` server trả, quyết định còn trang sau không
  final int publicTotal;
  final int savedTotal;
  final Set<VoucherHubTab> loadingMore;
  final Failure? failure;

  /// voucherId đang lưu / bỏ lưu
  final Set<String> busy;
  final VoucherHubNotice? notice;

  /// One-shot theo [revision] (lưu / bỏ lưu / tải thêm lỗi)
  final Failure? actionFailure;
  final int revision;

  Set<String> get savedIds => {for (final s in saved) s.voucherId};

  bool hasMore(VoucherHubTab tab) => tab == VoucherHubTab.public
      ? publicVouchers.length < publicTotal
      : saved.length < savedTotal;

  VoucherHubState copyWith({
    VoucherHubStatus? status,
    List<Voucher>? publicVouchers,
    List<SavedVoucher>? saved,
    int? publicTotal,
    int? savedTotal,
    Set<VoucherHubTab>? loadingMore,
    Failure? failure,
    Set<String>? busy,
    VoucherHubNotice? notice,
    Failure? actionFailure,
    int? revision,
  }) => VoucherHubState(
    status: status ?? this.status,
    publicVouchers: publicVouchers ?? this.publicVouchers,
    saved: saved ?? this.saved,
    publicTotal: publicTotal ?? this.publicTotal,
    savedTotal: savedTotal ?? this.savedTotal,
    loadingMore: loadingMore ?? this.loadingMore,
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
    publicTotal,
    savedTotal,
    loadingMore,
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
    emit(state.copyWith(status: VoucherHubStatus.loading, loadingMore: {}));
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
    final pub = results.$1.valueOrNull!;
    final mine = results.$2.valueOrNull!;
    emit(
      state.copyWith(
        status: VoucherHubStatus.success,
        publicVouchers: pub.items,
        publicTotal: pub.total,
        saved: mine.items,
        savedTotal: mine.total,
      ),
    );
  }

  /// Tải trang kế theo offset = số dòng đã có
  Future<void> loadMore(VoucherHubTab tab) async {
    if (state.status != VoucherHubStatus.success ||
        state.loadingMore.contains(tab) ||
        !state.hasMore(tab)) {
      return;
    }
    final request = _request;
    emit(state.copyWith(loadingMore: {...state.loadingMore, tab}));
    final done = {...state.loadingMore}..remove(tab);
    if (tab == VoucherHubTab.public) {
      final result = await _repository.publicVouchers(
        offset: state.publicVouchers.length,
      );
      if (isClosed || request != _request) return;
      _appendOrFail(result, done, (page) {
        final seen = {for (final v in state.publicVouchers) v.id};
        return state.copyWith(
          loadingMore: done,
          publicVouchers: [
            ...state.publicVouchers,
            ...page.items.where((v) => seen.add(v.id)),
          ],
          // Trang rỗng → chốt total để không tải lặp
          publicTotal: page.items.isEmpty
              ? state.publicVouchers.length
              : page.total,
        );
      });
    } else {
      final result = await _repository.myVouchers(offset: state.saved.length);
      if (isClosed || request != _request) return;
      _appendOrFail(result, done, (page) {
        final seen = {for (final v in state.saved) v.id};
        return state.copyWith(
          loadingMore: done,
          saved: [...state.saved, ...page.items.where((v) => seen.add(v.id))],
          savedTotal: page.items.isEmpty ? state.saved.length : page.total,
        );
      });
    }
  }

  void _appendOrFail<T>(
    ApiResult<VoucherPage<T>> result,
    Set<VoucherHubTab> done,
    VoucherHubState Function(VoucherPage<T> page) next,
  ) {
    result.when(
      success: (page) => emit(next(page)),
      failure: (f) => emit(
        state.copyWith(
          loadingMore: done,
          actionFailure: f,
          revision: state.revision + 1,
        ),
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
    // Đọc lại trang đầu ví để có eligible/ineligible_reason đúng từ server
    final mine = (await _repository.myVouchers()).valueOrNull;
    if (isClosed) return;
    final fallback = saving
        ? state.saved
        : state.saved.where((s) => s.voucherId != voucherId).toList();
    emit(
      state.copyWith(
        busy: busy,
        saved: mine?.items ?? fallback,
        savedTotal: mine?.total ?? fallback.length,
        loadingMore: {...state.loadingMore}..remove(VoucherHubTab.saved),
        notice: saving ? VoucherHubNotice.saved : VoucherHubNotice.unsaved,
        revision: state.revision + 1,
      ),
    );
  }
}
