import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_bloc.dart';
import 'package:study/features/student/bloc/notification/notification_event.dart';
import 'package:study/features/student/bloc/notification/notification_state.dart';
import 'package:study/features/student/presentation/notification/notification_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';

import 'empty_view.dart';
import 'error_view.dart';
import 'notification_tile.dart';
import 'section_header.dart';

class NotificationView extends StatelessWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.notifications),
        centerTitle: false,
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is NotificationSuccess && state.unreadCount > 0) {
                final disabled = state.isMarkAllPending;
                return TextButton.icon(
                  onPressed: disabled
                      ? null
                      : () => context.read<NotificationBloc>().add(
                          const NotificationMarkedAllRead(),
                        ),
                  icon: disabled
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.primary,
                          ),
                        )
                      : Icon(Icons.done_all, size: 18, color: cs.primary),
                  label: Text(
                    AppLocalizations.of(context)!.studentNotifMarkAllRead,
                    style: tt.labelMedium?.copyWith(
                      color: disabled
                          ? cs.onSurface.withValues(alpha: 0.38)
                          : cs.primary,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: BlocConsumer<NotificationBloc, NotificationState>(
        // Show lỗi read/delete, list giữ nguyên
        listenWhen: (prev, curr) =>
            curr is NotificationSuccess &&
            curr.actionError != null &&
            (prev is! NotificationSuccess ||
                prev.actionError != curr.actionError),
        listener: (context, state) {
          final message = notificationActionErrorMessage(
            context,
            (state as NotificationSuccess).actionError!,
          );
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        },
        builder: (context, state) {
          if (state is NotificationInProgress) {
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            );
          }

          if (state is NotificationFailure) {
            return ErrorView(
              message: notificationFailureMessage(context, state.failure),
              onRetry: () => context.read<NotificationBloc>().add(
                const NotificationStarted(),
              ),
            );
          }

          if (state is NotificationSuccess) {
            if (state.notifications.isEmpty) {
              return const EmptyView();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<NotificationBloc>().add(
                  const NotificationStarted(),
                );
                await Future<void>.delayed(const Duration(milliseconds: 500));
              },
              // Fetch next page khi scroll gần cuối list
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (state.hasMore &&
                      !state.isLoadingMore &&
                      n.metrics.extentAfter < 200) {
                    context.read<NotificationBloc>().add(
                      const NotificationLoadMore(),
                    );
                  }
                  return false;
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 32),
                  children: [
                    if (state.todayList.isNotEmpty) ...[
                      SectionHeader(
                        title: AppLocalizations.of(context)!.studentMsgToday,
                        count: state.todayList.where((n) => !n.isRead).length,
                      ),
                      ...state.todayList.map(
                        (n) => NotificationTile(
                          notification: n,
                          isPending: state.pendingIds.contains(n.id),
                        ),
                      ),
                    ],
                    if (state.yesterdayList.isNotEmpty) ...[
                      SectionHeader(
                        title: AppLocalizations.of(
                          context,
                        )!.studentMsgYesterday,
                        count: state.yesterdayList
                            .where((n) => !n.isRead)
                            .length,
                      ),
                      ...state.yesterdayList.map(
                        (n) => NotificationTile(
                          notification: n,
                          isPending: state.pendingIds.contains(n.id),
                        ),
                      ),
                    ],
                    if (state.olderList.isNotEmpty) ...[
                      SectionHeader(
                        title: AppLocalizations.of(
                          context,
                        )!.studentNotifEarlier,
                        count: state.olderList.where((n) => !n.isRead).length,
                      ),
                      ...state.olderList.map(
                        (n) => NotificationTile(
                          notification: n,
                          isPending: state.pendingIds.contains(n.id),
                        ),
                      ),
                    ],
                    if (state.isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
