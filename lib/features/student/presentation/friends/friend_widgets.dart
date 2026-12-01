import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/bloc/friends/friend_paged_cubit.dart';
import 'package:study/features/student/data/friends/friend_errors.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/utils/network_failure_text.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Map Failure → câu l10n theo mã lỗi bạn bè.
String friendFailureText(AppLocalizations l10n, Failure failure) =>
    switch (failure.friendError) {
      FriendErrorKind.network => networkFailureText(
        l10n,
        failure as NetworkFailure,
      ),
      FriendErrorKind.session => l10n.studentSessionExpired,
      FriendErrorKind.selfRequest => l10n.studentFriendErrorSelf,
      FriendErrorKind.roleNotAllowed => l10n.studentFriendErrorRole,
      FriendErrorKind.requestNotAllowed => l10n.studentFriendErrorNotAllowed,
      FriendErrorKind.userNotFound => l10n.studentFriendErrorUserNotFound,
      FriendErrorKind.requestNotFound ||
      FriendErrorKind.requestNotPending => l10n.studentFriendErrorRequestGone,
      FriendErrorKind.notFriends => l10n.studentFriendErrorNotFriends,
      FriendErrorKind.alreadyFriends => l10n.studentFriendErrorAlreadyFriends,
      FriendErrorKind.requestExists => l10n.studentFriendErrorRequestExists,
      FriendErrorKind.cooldown => switch (failure.friendRetryAfter) {
        final int seconds => l10n.studentFriendErrorCooldownAfter(
          friendWaitText(l10n, seconds),
        ),
        null => l10n.studentFriendErrorCooldown,
      },
      FriendErrorKind.friendLimit => l10n.studentFriendErrorLimit,
      FriendErrorKind.dailyLimit => l10n.studentFriendErrorDailyLimit,
      FriendErrorKind.pendingLimit => l10n.studentFriendErrorPendingLimit,
      FriendErrorKind.rateLimited => l10n.studentFriendErrorRateLimited,
      FriendErrorKind.queryTooShort => l10n.studentFriendSearchMinChars(
        friendSearchMinChars,
      ),
      FriendErrorKind.unknown => l10n.errorUnknown,
    };

/// Thời gian chờ làm tròn lên theo đơn vị lớn nhất (giây → ngày).
String friendWaitText(AppLocalizations l10n, int seconds) {
  int up(int unit) => (seconds + unit - 1) ~/ unit;
  if (seconds < 60) return l10n.studentFriendDurationSeconds(seconds);
  if (seconds < 3600) return l10n.studentFriendDurationMinutes(up(60));
  if (seconds < 86400) return l10n.studentFriendDurationHours(up(3600));
  return l10n.studentFriendDurationDays(up(86400));
}

void showFriendFailure(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context)!;
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(friendFailureText(l10n, failure))));
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
            foregroundColor: Theme.of(ctx).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

Future<bool> confirmUnfriend(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context)!;
  return _confirm(
    context,
    title: l10n.studentFriendUnfriendTitle,
    message: l10n.studentFriendUnfriendMessage(name),
    confirmLabel: l10n.studentFriendUnfriend,
  );
}

Future<bool> confirmBlock(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context)!;
  return _confirm(
    context,
    title: l10n.studentFriendBlockTitle,
    message: l10n.studentFriendBlockMessage(name),
    confirmLabel: l10n.studentFriendBlock,
  );
}

/// Một dòng người dùng; [actions] nằm dưới tên để không tràn ở màn hẹp/chữ to.
class FriendUserTile extends StatelessWidget {
  const FriendUserTile({
    super.key,
    required this.user,
    this.onTap,
    this.trailing,
    this.actions = const [],
  });

  final FriendUser user;
  final VoidCallback? onTap;
  final Widget? trailing;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CachedAvatar(
                  url: user.avatarUrl,
                  name: user.displayName,
                  radius: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName,
                        style: tt.titleSmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (user.userName.isNotEmpty && user.fullName != null)
                        Text(
                          '@${user.userName}',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 56),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: actions,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lỗi toàn khối + nút thử lại, cuộn được để kéo làm mới.
class FriendFailureView extends StatelessWidget {
  const FriendFailureView({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final Failure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.error_outline_rounded, size: 40, color: cs.error),
        const SizedBox(height: 12),
        Text(friendFailureText(l10n, failure), textAlign: TextAlign.center),
        const SizedBox(height: 12),
        Center(
          child: OutlinedButton(
            onPressed: onRetry,
            child: Text(l10n.tryAgainButton),
          ),
        ),
      ],
    );
  }
}

/// Thông điệp trống/gợi ý, cuộn được để kéo làm mới.
class FriendMessageView extends StatelessWidget {
  const FriendMessageView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Icon(icon, size: 40, color: cs.outline),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 12),
          Center(
            child: FilledButton.tonal(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ),
        ],
      ],
    );
  }
}

/// List phân trang dùng chung: loading / lỗi / trống / data + xem thêm.
class FriendPagedList<T> extends StatelessWidget {
  const FriendPagedList({
    super.key,
    required this.cubit,
    required this.itemBuilder,
    required this.empty,
    this.onRefresh,
  });

  final FriendPagedCubit<T> cubit;

  /// Gọi thêm khi kéo làm mới (vd tải lại tóm tắt).
  final VoidCallback? onRefresh;
  final Widget Function(BuildContext context, T item, bool busy) itemBuilder;
  final Widget empty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FriendPagedCubit<T>, FriendPagedState<T>>(
      bloc: cubit,
      builder: (context, state) {
        final failure = state.failure;
        final Widget body;
        if (state.items.isEmpty &&
            (state.status == FriendPagedStatus.loading ||
                state.status == FriendPagedStatus.initial)) {
          body = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            ],
          );
        } else if (state.items.isEmpty && failure != null) {
          body = FriendFailureView(failure: failure, onRetry: cubit.load);
        } else if (state.items.isEmpty) {
          body = empty;
        } else {
          final loadMoreFailure = state.loadMoreFailure;
          body = ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              // Làm mới lỗi nhưng còn data cũ
              if (failure != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    '${l10n.studentFriendRefreshFailed} '
                    '${friendFailureText(l10n, failure)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              for (final item in state.items)
                itemBuilder(context, item, state.isBusy(cubit.idOf(item))),
              if (state.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (loadMoreFailure != null) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '${l10n.studentFriendLoadMoreFailed} '
                    '${friendFailureText(l10n, loadMoreFailure)}',
                    textAlign: TextAlign.center,
                  ),
                ),
                TextButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.tryAgainButton),
                ),
              ] else if (state.hasMore)
                TextButton(
                  onPressed: cubit.loadMore,
                  child: Text(l10n.studentFriendLoadMore),
                ),
            ],
          );
        }
        return RefreshIndicator(
          onRefresh: () {
            onRefresh?.call();
            return cubit.refresh();
          },
          child: body,
        );
      },
    );
  }
}
