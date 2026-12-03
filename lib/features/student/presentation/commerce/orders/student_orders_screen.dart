import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/data/payments/student_payment_models.dart';
import 'package:study/features/student/data/payments/student_payment_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import '../payment/payment_failure_text.dart';
import '../payment/widgets/payment_widgets.dart';
import 'cubit/student_orders_cubit.dart';
import 'order_status_label.dart';
import 'student_order_detail_screen.dart';

/// Đơn hàng của tôi: chip lọc + dòng phẳng, đơn chờ thanh toán ghim đầu.
class StudentOrdersScreen extends StatefulWidget {
  const StudentOrdersScreen({super.key, this.repository});

  final StudentPaymentRepository? repository;

  @override
  State<StudentOrdersScreen> createState() => _StudentOrdersScreenState();
}

class _StudentOrdersScreenState extends State<StudentOrdersScreen> {
  late final StudentPaymentRepository _repository;
  late final StudentOrdersCubit _cubit;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? StudentPaymentRepository.fromDi();
    _cubit = StudentOrdersCubit(_repository)..load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _open(StudentOrder order) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StudentOrderDetailScreen(
          orderId: order.id,
          repository: _repository,
        ),
      ),
    );
    // Quay về thì tải lại: có thể vừa huỷ / thanh toán
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentOrdersTitle)),
        body: BlocBuilder<StudentOrdersCubit, StudentOrdersState>(
          builder: (context, state) => Column(
            children: [
              _FilterChips(
                selected: state.filter,
                onSelected: _cubit.filterChanged,
              ),
              Expanded(child: _body(context, state)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StudentOrdersState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.status) {
      case StudentOrdersStatus.loading:
        return const _OrdersSkeleton();
      case StudentOrdersStatus.failure:
        return SingleChildScrollView(
          child: AppStateView(
            icon: Icons.cloud_off_rounded,
            isError: true,
            title: l10n.studentOrdersLoadFailed,
            message: state.failure == null
                ? null
                : studentPaymentFailureText(l10n, state.failure!),
            actionLabel: l10n.tryAgainButton,
            onAction: _cubit.load,
          ),
        );
      case StudentOrdersStatus.success:
        break;
    }
    if (state.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cubit.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppStateView(
              icon: Icons.receipt_long_outlined,
              title: l10n.studentOrdersEmptyTitle,
              message: l10n.studentOrdersEmptyText,
            ),
          ],
        ),
      );
    }
    final rows = [...state.pinned, ...state.orders];
    return RefreshIndicator(
      onRefresh: _cubit.load,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          // Fetch trang kế khi gần cuối list
          if (n.metrics.extentAfter < 400) _cubit.loadMore();
          return false;
        },
        child: ListView.separated(
          key: const Key('student_orders_list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          itemCount: rows.length + (state.loadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1, thickness: 0.5),
          itemBuilder: (context, i) {
            if (i >= rows.length) {
              return const Padding(
                padding: AppSpacing.paddingMd,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final order = rows[i];
            return _OrderRow(order: order, onTap: () => _open(order));
          },
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final StudentOrdersFilter selected;
  final ValueChanged<StudentOrdersFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String label(StudentOrdersFilter f) => switch (f) {
      StudentOrdersFilter.all => l10n.studentOrdersAll,
      StudentOrdersFilter.awaiting => l10n.studentOrdersAwaiting,
      StudentOrdersFilter.completed => l10n.studentOrdersCompleted,
      StudentOrdersFilter.cancelled => l10n.studentOrdersCancelled,
      StudentOrdersFilter.refunded => l10n.studentOrdersRefunded,
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final f in StudentOrdersFilter.values) ...[
            ChoiceChip(
              key: Key('student_orders_filter_${f.name}'),
              label: Text(label(f)),
              selected: f == selected,
              onSelected: (_) => onSelected(f),
            ),
            AppSpacing.hGap8,
          ],
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.onTap});

  final StudentOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final (status, tone) = studentOrderStatusLabel(l10n, order.status);
    final first = order.items.isEmpty ? '' : order.items.first.courseName;
    final more = order.items.length - 1;
    final courses = more > 0
        ? l10n.studentOrdersItemsMore(first, more.toString())
        : first;
    final date = DateFormat('dd/MM', l10n.localeName).format(order.createdAt);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderNumber,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    AppSpacing.vGap4,
                    Text(
                      [date, if (courses.isNotEmpty) courses].join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppSpacing.hGap12,
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      studentVnd(order.totalAmount),
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    AppSpacing.vGap4,
                    StatusDot(label: status, tone: tone),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrdersSkeleton extends StatelessWidget {
  const _OrdersSkeleton();

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: AppSpacing.paddingLg,
    itemCount: 5,
    separatorBuilder: (_, _) => AppSpacing.vGap16,
    itemBuilder: (_, _) => const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSkeleton(width: 120),
              AppSpacing.vGap8,
              AppSkeleton(width: 200, height: 12),
            ],
          ),
        ),
        AppSkeleton(width: 72),
      ],
    ),
  );
}
