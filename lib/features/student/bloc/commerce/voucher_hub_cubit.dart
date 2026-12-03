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
    Set<String> allSavedIds = const {},
    Set<VoucherHubTab> loadingMore = const {},
    this.failure,
    Set<String> busy = const {},
    this.notice,
    this.actionFailure,
    this.revision = 0,
  }) : publicVouchers = List.unmodifiable(publicVouchers),
       saved = List.unmodifiable(saved),
       allSavedIds = Set.unmodifiable(allSavedIds),
       loadingMore = Set.unmodifiable(loadingMore),
       busy = Set.unmodifiable(busy);

  final VoucherHubStatus status;
  final List<Voucher> publicVouchers;
  final List<SavedVoucher> saved;

  /// `total_count` server trả, quyết định còn trang sau không
  final int publicTotal;
  final int savedTotal;

  /// voucher_id đã lưu gom đủ mọi trang (nguồn cho nút Lưu ở tab Công khai)
  final Set<String> allSavedIds;
  final Set<VoucherHubTab> loadingMore;
  final Failure? failure;

  /// voucherId đang lưu / bỏ lưu
  final Set<String> busy;
  final VoucherHubNotice? notice;

  /// One-shot theo [revision] (lưu / bỏ lưu / tải thêm lỗi)
  final Failure? actionFailure;
  final int revision;

  Set<String> get savedIds => {
    ...allSavedIds,
    for (final s in saved) s.voucherId,
  };

  bool hasMore(VoucherHubTab tab) => tab == VoucherHubTab.public
      ? publicVouchers.length < publicTotal
      : saved.length < savedTotal;

  VoucherHubState copyWith({
    VoucherHubStatus? status,
    List<Voucher>? publicVouchers,
    List<SavedVoucher>? saved,
    int? publicTotal,
    int? savedTotal,
    Set<String>? allSavedIds,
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
    allSavedIds: allSavedIds ?? this.allSavedIds,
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
    allSavedIds,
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
      _repository.savedVoucherIds(),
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
        // Lỗi gom id thì vẫn dùng trang đã tải, không chặn màn
        allSavedIds: results.$3.valueOrNull ?? const {},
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
    var failure = result.errorOrNull;
    // Lưu trùng (backend 500/409): xem ví, đã có id thì coi như lưu xong
    if (failure != null && saving && _maybeDuplicate(failure)) {
      final ids = (await _repository.savedVoucherIds()).valueOrNull;
      if (isClosed) return;
      if (ids != null && ids.contains(voucherId)) failure = null;
    }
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
    final (mineResult, idsResult) = await (
      _repository.myVouchers(),
      _repository.savedVoucherIds(),
    ).wait;
    if (isClosed) return;
    final mine = mineResult.valueOrNull;
    final ids =
        idsResult.valueOrNull ??
        (saving
            ? {...state.allSavedIds, voucherId}
            : ({...state.allSavedIds}..remove(voucherId)));
    final fallback = saving
        ? state.saved
        : state.saved.where((s) => s.voucherId != voucherId).toList();
    emit(
      state.copyWith(
        busy: busy,
        saved: mine?.items ?? fallback,
        savedTotal: mine?.total ?? fallback.length,
        allSavedIds: ids,
        loadingMore: {...state.loadingMore}..remove(VoucherHubTab.saved),
        notice: saving ? VoucherHubNotice.saved : VoucherHubNotice.unsaved,
        revision: state.revision + 1,
      ),
    );
  }

  bool _maybeDuplicate(Failure f) =>
      f is ServerFailure && (f.statusCode == 409 || (f.statusCode ?? 0) >= 500);
}
