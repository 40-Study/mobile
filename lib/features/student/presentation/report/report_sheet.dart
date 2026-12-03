import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/reports/report_sheet_cubit.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';
import 'package:study/features/student/presentation/friends/community_ui.dart';
import 'package:study/features/student/presentation/report/report_labels.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

export 'package:study/features/student/data/reports/report_models.dart'
    show ReportTargetType;

/// Mở sheet báo cáo vi phạm dùng chung (khoá học, đánh giá, bài diễn đàn,
/// hồ sơ). Gửi xong đóng sheet + snackbar "Đã gửi báo cáo".
Future<void> showReportSheet(
  BuildContext context, {
  required ReportTargetType type,
  required String id,
}) async {
  if (id.trim().isEmpty) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => BlocProvider(
      create: (_) => ReportSheetCubit(
        diContainer<ReportsRepository>(),
        type: type,
        id: id,
      ),
      child: const ReportSheet(),
    ),
  );
  if (sent == true) {
    messenger?.showSnackBar(SnackBar(content: Text(l10n.studentReportSent)));
  }
}

class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key});

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _description = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final cubit = context.read<ReportSheetCubit>();
    return BlocConsumer<ReportSheetCubit, ReportSheetState>(
      listenWhen: (p, c) =>
          p.status != c.status && c.status == ReportSheetStatus.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      builder: (context, state) {
        final duplicate = state.status == ReportSheetStatus.duplicate;
        final busy = state.status == ReportSheetStatus.submitting;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(reportSheetTitle(l10n, cubit.type), style: tt.titleLarge),
                if (!duplicate) ...[
                  AppSpacing.vGap4,
                  Text(
                    l10n.studentReportSubtitle,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
                AppSpacing.vGap12,
                if (duplicate)
                  CommunityNoteBox(
                    icon: Icons.info_outline_rounded,
                    text: l10n.studentReportDuplicate,
                    warning: true,
                  )
                else ...[
                  RadioGroup<ReportReason>(
                    groupValue: state.reason,
                    onChanged: (value) {
                      if (value != null && !busy) cubit.selectReason(value);
                    },
                    child: Column(
                      children: [
                        for (final (i, reason)
                            in ReportReason.values.indexed) ...[
                          if (i > 0) const Divider(height: 1),
                          RadioListTile<ReportReason>(
                            key: Key('report-reason-${reason.wire}'),
                            value: reason,
                            enabled: !busy,
                            contentPadding: EdgeInsets.zero,
                            title: Text(reportReasonLabel(l10n, reason)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSpacing.vGap12,
                  TextField(
                    key: const Key('report-description'),
                    controller: _description,
                    enabled: !busy,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 1000,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      labelText: l10n.studentReportDescriptionLabel,
                      hintText: l10n.studentReportDescriptionHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (state.status == ReportSheetStatus.failure)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(switch (state.failure) {
                        final NetworkFailure f => networkFailureText(l10n, f),
                        _ => l10n.studentReportFailed,
                      }, style: tt.bodySmall?.copyWith(color: cs.error)),
                    ),
                ],
                AppSpacing.vGap12,
                if (duplicate)
                  AppButton(
                    label: l10n.close,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  )
                else
                  AppButton(
                    key: const Key('report-submit'),
                    label: l10n.studentReportSubmit,
                    loading: busy,
                    onPressed: state.canSubmit
                        ? () => cubit.submit(_description.text)
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Nút ⋯ có mục "Báo cáo" để gắn vào AppBar/dòng nội dung.
class ReportMenuButton extends StatelessWidget {
  const ReportMenuButton({
    super.key,
    required this.type,
    required this.id,
    this.iconSize,
  });

  final ReportTargetType type;
  final String id;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<void>(
      tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
      icon: Icon(Icons.more_horiz_rounded, size: iconSize),
      itemBuilder: (_) => [
        PopupMenuItem<void>(
          onTap: () => showReportSheet(context, type: type, id: id),
          child: Row(
            children: [
              const Icon(Icons.flag_outlined),
              AppSpacing.hGap12,
              Text(l10n.studentReportAction),
            ],
          ),
        ),
      ],
    );
  }
}
