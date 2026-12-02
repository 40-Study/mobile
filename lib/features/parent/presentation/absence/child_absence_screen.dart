import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/absence/child_absence_list_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mở màn xin phép vắng của con.
Future<void> openChildAbsence(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) => ChildAbsenceScreen(childId: childId, childName: childName),
  ),
);

class ChildAbsenceScreen extends StatelessWidget {
  const ChildAbsenceScreen({
    super.key,
    required this.childId,
    this.childName,
    this.repository,
    this.clock,
  });

  final String childId;
  final String? childName;

  /// Inject cho test; mặc định lấy từ DI.
  final ChildAbsenceRepository? repository;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? diContainer<ChildAbsenceRepository>();
    return BlocProvider(
      create: (_) => ChildAbsenceListCubit(repo, childId: childId)..load(),
      child: _ChildAbsenceView(
        childId: childId,
        childName: childName,
        repository: repo,
        clock: clock,
      ),
    );
  }
}

class _ChildAbsenceView extends StatefulWidget {
  const _ChildAbsenceView({
    required this.childId,
    required this.repository,
    this.childName,
    this.clock,
  });

  final String childId;
  final String? childName;
  final ChildAbsenceRepository repository;
  final DateTime Function()? clock;

  @override
  State<_ChildAbsenceView> createState() => _ChildAbsenceViewState();
}

class _ChildAbsenceViewState extends State<_ChildAbsenceView> {
  // Chặn bấm FAB 2 lần push 2 form
  bool _opening = false;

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
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final created = await Navigator.of(context).push<AbsenceRequest>(
      MaterialPageRoute<AbsenceRequest>(
        builder: (_) => ChildAbsenceFormScreen(
          childId: widget.childId,
          repository: widget.repository,
          clock: widget.clock,
        ),
      ),
    );
    if (created == null || cubit.isClosed) return;
    cubit.requestCreated(created);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.parentP2AbsenceCreatedNotice)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = widget.childName;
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
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            name == null || name.isEmpty
                ? l10n.parentP2AbsenceTitle
                : '${l10n.parentP2AbsenceTitle} · $name',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            key: const Key('absence_create'),
            onPressed: () => _openForm(context),
            icon: const Icon(Icons.edit_calendar_outlined),
            label: Text(l10n.parentP2AbsenceCreate),
          ),
        ),
        body: BlocBuilder<ChildAbsenceListCubit, ChildAbsenceListState>(
          builder: (context, state) {
            final cubit = context.read<ChildAbsenceListCubit>();
            return RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                // Chừa chỗ cho FAB
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  96,
                ),
                children: [
                  _FilterBar(
                    selected: state.filter,
                    onSelected: cubit.changeFilter,
                  ),
                  AppSpacing.vGap12,
                  ..._content(context, state, cubit, l10n),
                ],
              ),
            );
          },
        ),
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
        for (final item in state.items) ...[
          _RequestCard(
            request: item,
            cancelling: state.cancellingIds.contains(item.id),
            onCancel: () => _confirmCancel(context, cubit, item),
          ),
          AppSpacing.vGap8,
        ],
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
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.parentP2AbsenceCancelAction),
          ),
        ],
      ),
    );
    if (confirmed == true) await cubit.cancel(request.id);
  }
}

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
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final filter in _filters)
          ChoiceChip(
            label: Text(filter?.label(l10n) ?? l10n.parentP2AbsenceFilterAll),
            selected: filter == selected,
            onSelected: (_) => onSelected(filter),
          ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.cancelling,
    required this.onCancel,
  });

  final AbsenceRequest request;
  final bool cancelling;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final title = [
      request.className ?? l10n.parentP2UnknownClass,
      if (request.sessionNumber > 0)
        l10n.parentP2SessionNumber(request.sessionNumber),
    ].join(' · ');
    final when = absenceSessionTimeText(
      request.sessionDate,
      request.startTime,
      request.endTime,
    );
    final createdAt = request.createdAt;
    final note = request.reviewNote;
    final muted = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);
    return ChildRecordsCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                title,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              ChildRecordsChip(
                label: request.status.label(l10n),
                tone: request.status.tone,
                icon: request.status.icon,
              ),
            ],
          ),
          if (when.isNotEmpty) ...[AppSpacing.vGap4, Text(when, style: muted)],
          if (createdAt != null)
            Text(
              l10n.parentP2AbsenceSentAt(formatChildVnDateTime(createdAt)),
              style: muted,
            ),
          AppSpacing.vGap8,
          Text(
            l10n.parentP2AbsenceReason(request.reason),
            style: tt.bodyMedium,
          ),
          if (note != null) ...[
            AppSpacing.vGap4,
            Text(l10n.parentP2AbsenceReviewNote(note), style: tt.bodyMedium),
          ],
          if (request.isPending) ...[
            AppSpacing.vGap8,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: cancelling ? null : onCancel,
                icon: cancelling
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.close, size: 18),
                label: Text(l10n.parentP2AbsenceCancelAction),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
