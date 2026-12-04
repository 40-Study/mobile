import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/absence/child_absence_list_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/schedule/widgets/parent_weekday_names.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở danh sách đơn xin phép của [childId] (đổi thanh chọn con sang con này).
Future<void> openChildAbsence(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  parentScopedRoute<void>(context, (_) => ChildAbsenceScreen(childId: childId)),
);

/// Danh sách đơn xin phép: dòng phẳng, nút tạo đơn cố định ở đáy.
class ChildAbsenceScreen extends StatelessWidget {
  const ChildAbsenceScreen({
    super.key,
    this.childId,
    this.childName,
    this.repository,
    this.clock,
    this.showCreatedNotice = false,
  });

  /// null = con đang chọn ở [ParentChildBar].
  final String? childId;

  /// Giữ cho chỗ gọi cũ; tên con hiện ở thanh chọn con.
  final String? childName;

  /// Inject cho test; mặc định lấy từ DI.
  final ChildAbsenceRepository? repository;
  final DateTime Function()? clock;

  /// Vừa gửi đơn từ form → hiện dòng báo xanh đầu danh sách.
  final bool showCreatedNotice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final repo = repository ?? diContainer<ChildAbsenceRepository>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentAbsenceListTitle),
        bottom: const ParentChildBar(),
      ),
      body: ParentSingleChildBuilder(
        childId: childId,
        builder: (context, id) => BlocProvider(
          key: ValueKey(id),
          create: (_) => ChildAbsenceListCubit(repo, childId: id)..load(),
          child: _ChildAbsenceView(
            childId: id,
            repository: repo,
            clock: clock,
            showCreatedNotice: showCreatedNotice,
          ),
        ),
      ),
    );
  }
}

class _ChildAbsenceView extends StatefulWidget {
  const _ChildAbsenceView({
    required this.childId,
    required this.repository,
    required this.showCreatedNotice,
    this.clock,
  });

  final String childId;
  final ChildAbsenceRepository repository;
  final bool showCreatedNotice;
  final DateTime Function()? clock;

  @override
  State<_ChildAbsenceView> createState() => _ChildAbsenceViewState();
}

class _ChildAbsenceViewState extends State<_ChildAbsenceView> {
  // Chặn bấm 2 lần push 2 form
  bool _opening = false;
  late bool _created = widget.showCreatedNotice;

  Future<void> _openForm(BuildContext context) async {
    if (_opening) return;
    _opening = true;
    try {
      await _pushForm(context);
    } finally {
      _opening = false;
    }
  }

  Future<void> _pushForm(BuildContext context) async {
    final cubit = context.read<ChildAbsenceListCubit>();
    final created = await Navigator.of(context).push<AbsenceRequest>(
      parentScopedRoute<AbsenceRequest>(
        context,
        (_) => ChildAbsenceFormScreen(
          childId: widget.childId,
          repository: widget.repository,
          clock: widget.clock,
        ),
      ),
    );
    if (created == null || cubit.isClosed || !mounted) return;
    cubit.requestCreated(created);
    setState(() => _created = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<ChildAbsenceListCubit, ChildAbsenceListState>(
      listenWhen: (prev, next) =>
          next.notice != null && prev.notice != next.notice,
      listener: (context, state) {
        final notice = state.notice!;
        final failure = notice.failure;
        final text = switch (notice.kind) {
          ChildAbsenceNoticeKind.cancelled =>
            l10n.parentP2AbsenceCancelledNotice,
          ChildAbsenceNoticeKind.cancelFailed =>
            failure == null
                ? l10n.parentP2ErrorCancel
                : childRecordsFailureText(
                    l10n,
                    failure,
                    action: ChildRecordsAction.cancel,
                  ),
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
      },
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChildAbsenceListCubit, ChildAbsenceListState>(
              builder: (context, state) {
                final cubit = context.read<ChildAbsenceListCubit>();
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    children: [
                      if (_created)
                        ChildRecordsNote(
                          text: l10n.parentP2AbsenceCreatedNotice,
                        ),
                      _FilterBar(
                        selected: state.filter,
                        onSelected: cubit.changeFilter,
                      ),
                      ..._content(context, state, cubit, l10n),
                    ],
                  ),
                );
              },
            ),
          ),
          Builder(
            builder: (context) => ChildRecordsFooter(
              child: ChildAbsenceCreateButton(
                onPressed: () => _openForm(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ChildAbsenceListState state,
    ChildAbsenceListCubit cubit,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final failure = state.failure;
    if (state.status == ChildAbsenceListStatus.failure &&
        failure != null &&
        state.items.isEmpty) {
      return [
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.load,
        ),
      ];
    }
    return [
      if (failure != null && !state.failedOnLoadMore)
        ChildRecordsStaleBanner(onRetry: cubit.load),
      if (state.items.isEmpty)
        ChildRecordsEmpty(
          message: state.filter == null
              ? l10n.parentP2AbsenceEmpty
              : l10n.parentP2AbsenceEmptyFiltered,
          icon: Icons.event_busy_outlined,
        )
      else
        ParentStatusRows(
          children: [
            for (final item in state.items)
              _RequestRow(
                key: Key('absence_request_${item.id}'),
                request: item,
                onTap: () => _showDetail(context, cubit, item),
              ),
          ],
        ),
      if (failure != null && state.failedOnLoadMore)
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.loadMore,
        )
      else if (state.hasMore)
        Center(
          child: TextButton(
            onPressed: state.loadingMore ? null : cubit.loadMore,
            child: state.loadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.parentP2LoadMore),
          ),
        ),
    ];
  }

  Future<void> _showDetail(
    BuildContext context,
    ChildAbsenceListCubit cubit,
    AbsenceRequest request,
  ) async {
    final cancel = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => _RequestDetailSheet(
        request: request,
        cancelling: cubit.state.cancellingIds.contains(request.id),
      ),
    );
    if (cancel == true && context.mounted) {
      await _confirmCancel(context, cubit, request);
    }
  }

  Future<void> _confirmCancel(
    BuildContext context,
    ChildAbsenceListCubit cubit,
    AbsenceRequest request,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.parentP2AbsenceCancelConfirmTitle),
        content: Text(l10n.parentP2AbsenceCancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.parentP2AbsenceKeep),
          ),
          FilledButton(
            key: const Key('absence_cancel_confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.parentP2AbsenceCancelAction),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.cancel(request.id);
  }
}

/// Lọc trạng thái: một dòng chip cuộn ngang.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelected});

  final AbsenceRequestStatus? selected;
  final ValueChanged<AbsenceRequestStatus?> onSelected;

  static const _filters = <AbsenceRequestStatus?>[
    null,
    AbsenceRequestStatus.pending,
    AbsenceRequestStatus.approved,
    AbsenceRequestStatus.rejected,
    AbsenceRequestStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final filter in _filters) ...[
            ChoiceChip(
              label: Text(filter?.label(l10n) ?? l10n.parentP2AbsenceFilterAll),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
            ),
            AppSpacing.hGap8,
          ],
        ],
      ),
    );
  }
}

/// Dòng đơn (v7): vạch màu theo trạng thái (chờ cam, duyệt xanh, từ chối
/// đỏ, huỷ xám) · cột ngày dd/MM + thứ · lớp + lý do · nhãn trạng thái.
class _RequestRow extends StatelessWidget {
  const _RequestRow({super.key, required this.request, required this.onTap});

  final AbsenceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = request.sessionDate;
    return ParentStatusRow(
      leading: date == null
          ? null
          : ParentTimeCell(
              start: formatChildShortDay(date),
              end: parentWeekdayShort(l10n, date.weekday),
            ),
      // Tiêu đề = lớp; lý do ở dòng phụ (số buổi xem ở chi tiết đơn)
      title: request.className ?? l10n.parentP2UnknownClass,
      subtitle: request.isFiledByStudent
          ? '${l10n.parentAbsenceFiledByChild} · ${request.reason}'
          : request.reason,
      tone: _tone(request.status),
      trailingLabel: request.status.label(l10n),
      onTap: onTap,
    );
  }

  static ParentTone _tone(AbsenceRequestStatus status) => switch (status) {
    AbsenceRequestStatus.pending => ParentTone.warning,
    AbsenceRequestStatus.approved => ParentTone.success,
    AbsenceRequestStatus.rejected => ParentTone.danger,
    AbsenceRequestStatus.cancelled ||
    AbsenceRequestStatus.unknown => ParentTone.neutral,
  };
}

/// Chi tiết đơn; pop `true` khi chọn huỷ đơn.
class _RequestDetailSheet extends StatelessWidget {
  const _RequestDetailSheet({required this.request, required this.cancelling});

  final AbsenceRequest request;
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    final when = absenceSessionTimeText(
      request.sessionDate,
      request.startTime,
      request.endTime,
    );
    final createdAt = request.createdAt;
    final note = request.reviewNote;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              request.className ?? l10n.parentP2UnknownClass,
              style: tt.titleMedium,
            ),
            if (request.sessionNumber > 0)
              Text(
                l10n.parentP2SessionNumber(request.sessionNumber),
                style: muted,
              ),
            AppSpacing.vGap4,
            ChildRecordsStatus(
              label: request.status.label(l10n),
              tone: request.status.tone,
            ),
            if (when.isNotEmpty) ...[
              AppSpacing.vGap8,
              Text(when, style: muted),
            ],
            if (createdAt != null)
              Text(
                l10n.parentP2AbsenceSentAt(formatChildVnDateTime(createdAt)),
                style: muted,
              ),
            if (request.isFiledByStudent)
              Text(l10n.parentAbsenceFiledByChild, style: muted),
            AppSpacing.vGap12,
            Text(
              l10n.parentP2AbsenceReason(request.reason),
              style: tt.bodyMedium,
            ),
            if (note != null) ...[
              AppSpacing.vGap4,
              Text(l10n.parentP2AbsenceReviewNote(note), style: tt.bodyMedium),
            ],
            // Đơn con tự gửi: phụ huynh không huỷ được (403)
            if (request.canParentCancel) ...[
              AppSpacing.vGap16,
              AppButton(
                key: const Key('absence_cancel'),
                label: l10n.parentP2AbsenceCancelAction,
                variant: AppButtonVariant.secondary,
                loading: cancelling,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
