import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/search/parent_search_cubit.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/homework_l10n.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/order_detail/parent_order_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở Tìm kiếm phụ huynh, mang theo scope con đang xem.
Future<void> openParentSearch(BuildContext context) =>
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(context, (_) => const ParentSearchScreen()),
    );

/// Tìm lớp, bài tập, khoá gợi ý, đơn học phí của các con đã liên kết.
class ParentSearchScreen extends StatelessWidget {
  const ParentSearchScreen({
    super.key,
    this.learningRepository,
    this.paymentRepository,
    this.historyStorage,
    this.debounce = const Duration(milliseconds: 300),
  });

  final ParentLearningRepository? learningRepository;
  final ParentPaymentRepository? paymentRepository;
  final SearchHistoryStorage? historyStorage;
  final Duration debounce;

  @override
  Widget build(BuildContext context) {
    final payment = paymentRepository ?? diContainer<ParentPaymentRepository>();
    return BlocProvider(
      create: (context) {
        final auth = context.read<AuthBloc?>()?.state;
        return ParentSearchCubit(
          learning:
              learningRepository ?? diContainer<ParentLearningRepository>(),
          payment: payment,
          children:
              context.read<ParentChildScopeCubit?>()?.state.children ??
              const [],
          userId: auth is AuthAuthenticated ? auth.user.id : null,
          history: historyStorage,
          debounce: debounce,
        )..started();
      },
      child: _ParentSearchView(payment: payment),
    );
  }
}

class _ParentSearchView extends StatefulWidget {
  const _ParentSearchView({required this.payment});

  final ParentPaymentRepository payment;

  @override
  State<_ParentSearchView> createState() => _ParentSearchViewState();
}

class _ParentSearchViewState extends State<_ParentSearchView> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ParentSearchCubit>();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          key: const Key('parent_search_field'),
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.parentSearchHint,
            border: InputBorder.none,
          ),
          onChanged: cubit.queryChanged,
          onSubmitted: cubit.submitted,
        ),
        actions: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    key: const Key('parent_search_clear_query'),
                    tooltip: l10n.parentSearchClearQuery,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      cubit.queryChanged('');
                    },
                  ),
          ),
        ],
      ),
      body: BlocBuilder<ParentSearchCubit, ParentSearchState>(
        builder: (context, state) => switch (state.status) {
          ParentSearchStatus.initial => _RecentList(
            recent: state.recent,
            onTap: (q) {
              _setQuery(q);
              cubit.submitted(q);
            },
            onClear: cubit.recentCleared,
          ),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FilterChips(
                selected: state.filter,
                onSelected: cubit.filterChanged,
              ),
              Expanded(
                child: _Results(state: state, payment: widget.payment),
              ),
            ],
          ),
        },
      ),
    );
  }
}

class _RecentList extends StatelessWidget {
  const _RecentList({
    required this.recent,
    required this.onTap,
    required this.onClear,
  });

  final List<String> recent;
  final ValueChanged<String> onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (recent.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return ListView(
      children: [
        Padding(
          padding: AppSpacing.paddingHorizontalLg,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.parentSearchRecent,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              TextButton(
                key: const Key('parent_search_clear_recent'),
                onPressed: onClear,
                child: Text(l10n.parentSearchClearRecent),
              ),
            ],
          ),
        ),
        for (final q in recent)
          AppListRow(
            title: q,
            leading: Icon(Icons.history_rounded, color: cs.onSurfaceVariant),
            showChevron: false,
            onTap: () => onTap(q),
          ),
      ],
    );
  }
}

String _kindLabel(AppLocalizations l10n, ParentSearchKind? kind) =>
    switch (kind) {
      null => l10n.parentSearchFilterAll,
      ParentSearchKind.classes => l10n.parentSearchFilterClasses,
      ParentSearchKind.homework => l10n.parentSearchFilterHomework,
      ParentSearchKind.courses => l10n.parentSearchFilterCourses,
      ParentSearchKind.orders => l10n.parentSearchFilterOrders,
    };

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected});

  final ParentSearchKind? selected;
  final ValueChanged<ParentSearchKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          for (final kind in <ParentSearchKind?>[
            null,
            ...ParentSearchKind.values,
          ]) ...[
            ChoiceChip(
              key: Key('parent_search_filter_${kind?.name ?? 'all'}'),
              label: Text(_kindLabel(l10n, kind)),
              selected: kind == selected,
              onSelected: (_) => onSelected(kind),
            ),
            AppSpacing.hGap8,
          ],
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.state, required this.payment});

  final ParentSearchState state;
  final ParentPaymentRepository payment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    switch (state.status) {
      case ParentSearchStatus.loading:
        return const Align(
          alignment: Alignment.topCenter,
          child: LinearProgressIndicator(),
        );
      case ParentSearchStatus.failure:
        return AppStateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.parentSearchLoadFailed,
          isError: true,
          actionLabel: l10n.parentSearchRetry,
          onAction: context.read<ParentSearchCubit>().retried,
        );
      case ParentSearchStatus.initial:
      case ParentSearchStatus.success:
        break;
    }
    final groups = state.groups;
    if (groups.isEmpty) {
      return AppStateView(
        icon: Icons.search_off_rounded,
        title: l10n.parentSearchNoResults,
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        if (state.partial)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              l10n.parentSearchPartialFailed,
              style: tt.bodySmall?.copyWith(color: cs.error),
            ),
          ),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                _kindLabel(l10n, entry.key),
                style: tt.labelLarge?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ),
          for (final (i, hit) in entry.value.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: AppSpacing.lg),
            _HitRow(hit: hit, payment: payment),
          ],
        ],
      ],
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow({required this.hit, required this.payment});

  final ParentSearchHit hit;
  final ParentPaymentRepository payment;

  void _open(BuildContext context, WidgetBuilder builder) {
    context.read<ParentSearchCubit>().resultOpened();
    // Kết quả của con khác → đổi con đang xem trước khi mở
    context.read<ParentChildScopeCubit?>()?.childSelected(hit.childId);
    Navigator.of(context).push<void>(parentScopedRoute<void>(context, builder));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    String sub(String? extra) => [
      hit.childName,
      if (extra != null && extra.isNotEmpty) extra,
    ].join(' · ');

    return switch (hit) {
      ParentSearchClassHit(:final item) => AppListRow(
        title: item.name,
        subtitle: sub(item.teacherName),
        onTap: () => _open(
          context,
          (_) => ParentClassDetailScreen(
            classId: item.id,
            childId: hit.childId,
            childName: hit.childName,
          ),
        ),
      ),
      ParentSearchHomeworkHit(:final item) => AppListRow(
        title: l10n.parentHomeworkTitleOf(item.title),
        subtitle: sub(item.subjectName),
        trailing: switch (l10n.parentHomeworkItemStatus(item)) {
          final status? => Text(
            status,
            style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          null => null,
        },
        onTap: () => _open(
          context,
          (_) => ParentHomeworkDetailScreen(
            homeworkId: item.id,
            childId: hit.childId,
            initialItem: item,
          ),
        ),
      ),
      ParentSearchCourseHit(:final item) => AppListRow(
        title: item.title,
        subtitle: sub(item.teacherName),
        trailing: item.tuitionFee > 0
            ? Text(
                formatVnd(item.tuitionFee),
                style: tt.labelLarge?.copyWith(
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                ),
              )
            : null,
        onTap: () => _open(
          context,
          (_) => ParentCourseDetailScreen(
            courseId: item.id,
            childId: hit.childId,
            childName: hit.childName,
          ),
        ),
      ),
      ParentSearchOrderHit(:final order) => _orderRow(context, order),
    };
  }

  Widget _orderRow(BuildContext context, ParentChildOrder order) {
    final l10n = AppLocalizations.of(context)!;
    final status = orderDisplayStatus(
      l10n,
      order,
      DateTime.now(),
      compact: true,
    );
    return AppListRow(
      title: order.orderNumber,
      subtitle: [
        hit.childName,
        if (order.courseTitle case final t? when t.isNotEmpty) t,
      ].join(' · '),
      trailing: OrderStatusText(label: status.label, tone: status.tone),
      onTap: () => _open(
        context,
        (_) => ParentOrderDetailScreen(order: order, repository: payment),
      ),
    );
  }
}
