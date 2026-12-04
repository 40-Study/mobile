import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/features/student/presentation/commerce/payment/payment_failure_text.dart';
import 'package:study/features/student/presentation/commerce/payment/widgets/payment_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

import 'cubit/coin_gift_cubit.dart';

export 'cubit/coin_gift_cubit.dart' show CoinGiftReceiver;

/// Tặng xu cho bạn bè: chọn người, nhập số xu, xác nhận, màn xong.
class CoinGiftScreen extends StatefulWidget {
  const CoinGiftScreen({
    super.key,
    this.receiver,
    this.repository,
    this.friendsRepository,
  });

  /// Điền sẵn khi mở từ hồ sơ bạn bè
  final CoinGiftReceiver? receiver;
  final StudentPaymentRepository? repository;
  final FriendsRepository? friendsRepository;

  @override
  State<CoinGiftScreen> createState() => _CoinGiftScreenState();
}

class _CoinGiftScreenState extends State<CoinGiftScreen> {
  static const _quick = [50, 100, 200, 500];

  late final CoinGiftCubit _cubit;
  late final TextEditingController _amount;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _cubit = CoinGiftCubit(
      widget.repository ?? StudentPaymentRepository.fromDi(),
      receiver: widget.receiver,
    )..started();
    _amount = TextEditingController(text: _cubit.state.amount?.toString());
  }

  @override
  void dispose() {
    _amount.dispose();
    _cubit.close();
    super.dispose();
  }

  void _setAmount(int value) {
    _amount.text = value.toString();
    _cubit.amountChanged(value);
  }

  Future<void> _pickReceiver() async {
    final picked = await showModalBottomSheet<CoinGiftReceiver>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _FriendPicker(
        repository:
            widget.friendsRepository ?? diContainer<FriendsRepository>(),
      ),
    );
    if (picked != null && mounted) _cubit.receiverChanged(picked);
  }

  Future<void> _submit(CoinGiftState state) async {
    if (_confirming || !state.canSubmit) return;
    _confirming = true;
    final l10n = AppLocalizations.of(context)!;
    try {
      final ok = await showPaymentConfirmSheet(
        context,
        title: l10n.studentCoinGiftConfirmTitle(
          studentCoins(context, state.amount!),
          state.receiver!.name,
        ),
        message: l10n.studentCoinGiftConfirmText,
        cancelLabel: l10n.studentCoinsCancel,
        confirmLabel: l10n.studentCoinGiftConfirm,
      );
      if (ok && mounted) await _cubit.submitted();
    } finally {
      _confirming = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<CoinGiftCubit, CoinGiftState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
        listener: (context, state) =>
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(switch (state.failure!) {
                  final NetworkFailure f => studentPaymentFailureText(l10n, f),
                  final UnauthorizedFailure f => studentPaymentFailureText(
                    l10n,
                    f,
                  ),
                  final f => coinGiftFailureText(l10n, f),
                }),
              ),
            ),
        builder: (context, state) {
          if (state.status == CoinGiftStatus.done) {
            return _DoneView(state: state);
          }
          return Scaffold(
            appBar: AppBar(title: Text(l10n.studentCoinGiftTitle)),
            body: _form(context, state),
            bottomNavigationBar: SafeArea(
              minimum: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: AppButton(
                key: const Key('coin_gift_submit'),
                label: l10n.studentCoinGiftSubmit(
                  studentCoins(context, state.amount ?? 0),
                ),
                loading:
                    state.status == CoinGiftStatus.sending ||
                    state.status == CoinGiftStatus.verifying,
                onPressed: state.canSubmit ? () => _submit(state) : null,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _form(BuildContext context, CoinGiftState state) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final balance = state.balance;
    final amount = state.amount ?? 0;
    final String? hint;
    final String? error;
    if (balance == null) {
      hint = null;
      error = state.balanceFailure == null
          ? null
          : studentPaymentFailureText(l10n, state.balanceFailure!);
    } else if (state.insufficient) {
      hint = null;
      error = l10n.studentCoinGiftInsufficient(studentCoins(context, balance));
    } else {
      hint = l10n.studentCoinGiftRemaining(
        studentCoins(context, balance),
        studentCoins(context, balance - amount),
      );
      error = null;
    }
    final editable = state.status == CoinGiftStatus.editing;
    final receiver = state.receiver;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        if (state.uncertain)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                l10n.studentCoinGiftUncertain,
                key: const Key('coin_gift_uncertain'),
                style: tt.bodyMedium?.copyWith(
                  color: cs.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        if (state.status == CoinGiftStatus.verifyFailed)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('coin_gift_verify_retry'),
              onPressed: _cubit.verifyRetried,
              child: Text(l10n.tryAgainButton),
            ),
          ),
        PaymentSectionTitle(l10n.studentCoinGiftReceiver),
        if (receiver == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('coin_gift_pick'),
              onPressed: editable ? _pickReceiver : null,
              icon: const Icon(Icons.person_search_rounded),
              label: Text(l10n.studentCoinGiftPick),
            ),
          )
        else
          AppListRow(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            leading: CachedAvatar(url: null, radius: 20, name: receiver.name),
            title: receiver.name,
            subtitle: [
              if (receiver.userName?.isNotEmpty ?? false)
                '@${receiver.userName}',
              l10n.studentCoinGiftFriend,
            ].join(' · '),
            trailing: TextButton(
              key: const Key('coin_gift_change'),
              onPressed: editable ? _pickReceiver : null,
              child: Text(l10n.studentCoinGiftChange),
            ),
          ),
        AppSpacing.vGap16,
        TextField(
          key: const Key('coin_gift_amount'),
          controller: _amount,
          enabled: editable,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          decoration: InputDecoration(
            labelText: l10n.studentCoinGiftAmount,
            helperText: hint,
            helperMaxLines: 2,
            errorText: error,
            errorMaxLines: 2,
          ),
          onChanged: (v) => _cubit.amountChanged(int.tryParse(v)),
        ),
        AppSpacing.vGap8,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final v in _quick)
              ChoiceChip(
                label: Text(studentCoins(context, v)),
                selected: amount == v,
                onSelected: editable ? (_) => _setAmount(v) : null,
              ),
          ],
        ),
        AppSpacing.vGap16,
        TextField(
          key: const Key('coin_gift_message'),
          enabled: editable,
          minLines: 2,
          maxLines: 4,
          maxLength: 200,
          decoration: InputDecoration(labelText: l10n.studentCoinGiftMessage),
          onChanged: _cubit.messageChanged,
        ),
        if (balance == null && state.balanceFailure != null)
          TextButton(
            onPressed: _cubit.started,
            child: Text(l10n.tryAgainButton),
          ),
        if (balance == null && state.balanceFailure == null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: LinearProgressIndicator(color: cs.primary),
          ),
      ],
    );
  }
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.state});

  final CoinGiftState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppSpacing.vGap24,
          Icon(Icons.check_rounded, size: 56, color: context.tokens.success),
          AppSpacing.vGap16,
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.studentCoinGiftDoneTitle(
                studentCoins(context, state.amount ?? 0),
              ),
              key: const Key('coin_gift_done_title'),
              textAlign: TextAlign.center,
              style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          AppSpacing.vGap8,
          Text(
            l10n.studentCoinGiftDoneText(state.receiver?.name ?? ''),
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap24,
          Text(
            l10n.studentCoinsCost(studentCoins(context, state.newBalance ?? 0)),
            textAlign: TextAlign.center,
            style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          Text(
            l10n.studentCoinGiftNewBalance,
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: AppButton(
          key: const Key('coin_gift_done'),
          label: l10n.done,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
    );
  }
}

/// Sheet chọn bạn bè (trang đầu, có tìm theo tên)
class _FriendPicker extends StatefulWidget {
  const _FriendPicker({required this.repository});

  final FriendsRepository repository;

  @override
  State<_FriendPicker> createState() => _FriendPickerState();
}

class _FriendPickerState extends State<_FriendPicker> {
  late Future<ApiResult<FriendPage<FriendItem>>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.listFriends();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = MediaQuery.sizeOf(context).height * 0.7;
    return SafeArea(
      child: SizedBox(
        height: height,
        child: FutureBuilder<ApiResult<FriendPage<FriendItem>>>(
          future: _future,
          builder: (context, snap) {
            final result = snap.data;
            if (result == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return result.when(
              failure: (_) => AppStateView(
                icon: Icons.cloud_off_rounded,
                isError: true,
                title: l10n.studentCoinGiftFriendsFailed,
                actionLabel: l10n.tryAgainButton,
                onAction: () =>
                    setState(() => _future = widget.repository.listFriends()),
              ),
              success: (page) => page.items.isEmpty
                  ? AppStateView(
                      icon: Icons.people_outline,
                      title: l10n.studentCoinGiftFriendsEmpty,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      itemCount: page.items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 1, thickness: 0.5),
                      itemBuilder: (context, i) {
                        final u = page.items[i].user;
                        return AppListRow(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.sm,
                          ),
                          leading: CachedAvatar(
                            url: u.avatarUrl,
                            radius: 20,
                            name: u.displayName,
                          ),
                          title: u.displayName,
                          subtitle: u.userName.isEmpty
                              ? null
                              : '@${u.userName}',
                          onTap: () => Navigator.pop(
                            context,
                            CoinGiftReceiver(
                              id: u.id,
                              name: u.displayName,
                              userName: u.userName,
                            ),
                          ),
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}

/// Lỗi POST /coins/gift → câu l10n (coin_service.go SendGift)
String coinGiftFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      ServerFailure(code: 'ERR_GIFT_SELF') => l10n.studentCoinGiftSelf,
      ServerFailure(code: 'ERR_GIFT_INVALID_AMOUNT') =>
        l10n.studentCoinGiftInvalidAmount,
      ServerFailure(code: 'ERR_INSUFFICIENT_BALANCE') =>
        l10n.studentCoinGiftNotEnough,
      // 404 ERR_NOT_FOUND: người nhận không tồn tại hoặc bị khoá
      ServerFailure(code: 'ERR_NOT_FOUND') =>
        l10n.studentCoinGiftReceiverNotFound,
      _ => l10n.studentCoinGiftFailed,
    };
