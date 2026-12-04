import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/streak/streak_cubit.dart';
import 'package:study/features/student/data/streak/streak_repository.dart';
import 'package:study/features/student/data/wallet/wallet_repository.dart';
import 'package:study/features/student/presentation/evaluations/widgets/session_evaluation_body.dart';
import 'package:study/features/student/presentation/streak/learning_streak_section.dart';
import 'package:study/features/student/presentation/wallet/coins/open_coins.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Mở sheet chuỗi ngày học từ Trang chủ. [onStudyNow] chạy sau khi đóng sheet
/// (mở bài đang học dở hoặc tab Học tập); null thì ẩn nút "Học ngay".
Future<void> openStreakSheet(
  BuildContext context, {
  VoidCallback? onStudyNow,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => BlocProvider(
    create: (_) => StreakCubit(
      StreakRepository(diContainer<Dio>()),
      diContainer<WalletRepository>(),
    )..load(),
    child: StreakSheet(onStudyNow: onStudyNow),
  ),
);

String streakFailureText(AppLocalizations l10n, Failure failure) {
  if (failure is NetworkFailure) return networkFailureText(l10n, failure);
  if (failure is UnauthorizedFailure) return l10n.studentSessionExpired;
  return switch (failure.code) {
    'INSUFFICIENT_COINS' => l10n.studentCoinsInsufficient,
    'IDEMPOTENCY_IN_PROGRESS' => l10n.studentStreakPurchasePending,
    _ => l10n.errorUnknown,
  };
}

class StreakSheet extends StatelessWidget {
  const StreakSheet({super.key, this.onStudyNow});

  final VoidCallback? onStudyNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<StreakCubit, StreakState>(
      builder: (context, state) {
        final cubit = context.read<StreakCubit>();
        final info = state.info;
        final Widget body;
        if (info != null) {
          body = _Content(state: state, info: info, onStudyNow: onStudyNow);
        } else if (state.failure case final failure?) {
          body = AppStateView(
            icon: Icons.cloud_off_rounded,
            isError: true,
            title: streakFailureText(l10n, failure),
            actionLabel: l10n.tryAgainButton,
            onAction: cubit.load,
          );
        } else {
          body = const Padding(
            padding: AppSpacing.paddingXxl,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: body,
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state, required this.info, this.onStudyNow});

  final StreakState state;
  final StreakInfo info;
  final VoidCallback? onStudyNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final cubit = context.read<StreakCubit>();
    final number = NumberFormat.decimalPattern(l10n.localeName);
    final price = l10n.studentCoinsCost(number.format(info.freezePrice));
    final balance = state.balance;
    final learning = state.learning;
    final studyNow = onStudyNow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.studentStreakTitle,
            textAlign: TextAlign.center,
            style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        AppSpacing.vGap12,
        // Có chuỗi học tập (học viên đang hoạt động) thì thay số chuỗi cũ
        if (learning != null)
          LearningStreakSection(
            streak: learning,
            onStudyNow: studyNow == null
                ? null
                : () {
                    Navigator.of(context).pop();
                    studyNow();
                  },
          )
        else ...[
          Icon(
            Icons.local_fire_department_rounded,
            size: AppSpacing.xxxl + AppSpacing.xs,
            color: tokens.streak,
          ),
          Semantics(
            label: l10n.studentAchievementStreakTitle(info.current),
            excludeSemantics: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${info.current}',
                    style: tt.displaySmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  TextSpan(
                    text: ' ${l10n.studentStreakDaysUnit}',
                    style: tt.titleMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Text(
            l10n.studentStreakLongest(info.longest),
            textAlign: TextAlign.center,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap16,
        ],
        AppRowGroup(
          surface: false,
          indent: 0,
          children: [
            SessionEvaluationKeyValue(
              label: l10n.studentStreakFreezes,
              value: '${info.freezeCount}',
            ),
            SessionEvaluationKeyValue(
              label: l10n.studentStreakPrice,
              value: price,
            ),
            SessionEvaluationKeyValue(
              label: l10n.studentStreakBalance,
              value: balance == null
                  ? '—'
                  : l10n.studentCoinsCost(number.format(balance)),
              valueColor: state.notEnoughCoins ? cs.error : null,
            ),
          ],
        ),
        AppSpacing.vGap8,
        Text(
          l10n.studentStreakFreezeHint,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
        // Đóng băng chỉ giữ chuỗi gamification (user_streaks);
        // chuỗi học tập không có đóng băng
        if (learning != null) ...[
          AppSpacing.vGap4,
          Text(
            l10n.studentLearningStreakFreezeScope(info.current),
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
        AppSpacing.vGap16,
        if (state.purchaseFailure case final failure?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                streakFailureText(l10n, failure),
                textAlign: TextAlign.center,
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          )
        else if (state.receipt > 0)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.studentStreakBought,
                textAlign: TextAlign.center,
                style: tt.bodySmall?.copyWith(
                  color: tokens.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        if (state.notEnoughCoins) ...[
          AppButton(
            label: l10n.studentCoinsInsufficient,
            variant: AppButtonVariant.secondary,
            onPressed: null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            key: const Key('streak_buy_coins'),
            label: l10n.studentCoinBuyTitle,
            icon: Icons.add_rounded,
            onPressed: () {
              final navigator = Navigator.of(context)..pop();
              openCoinPurchase(navigator.context);
            },
          ),
        ] else
          AppButton(
            label: l10n.studentStreakBuy(price),
            icon: Icons.ac_unit_rounded,
            loading: state.purchasing,
            onPressed: state.canPurchase ? cubit.purchaseFreeze : null,
          ),
      ],
    );
  }
}
