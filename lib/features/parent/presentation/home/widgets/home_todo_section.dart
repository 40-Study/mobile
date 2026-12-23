import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/widgets.dart';

/// Màu trạng thái việc cần xử lý: đỏ chỉ quá hạn, cam vắng chưa phép.
enum HomeTodoTone { danger, warning, info, neutral }

/// Hạn của việc, quyết định nhãn đầu thẻ "Làm trước".
enum HomeTodoDue { none, overdue, today }

/// Một việc trong "Cần xử lý": tiêu đề đậm + dòng phụ (hạn/ngày).
class HomeTodoItem {
  const HomeTodoItem({
    required this.key,
    required this.title,
    required this.tone,
    this.subtitle,
    this.status,
    this.onTap,
    this.due = HomeTodoDue.none,
    this.headline,
    this.detail,
    this.restLabel,
  });

  final Key key;
  final String title;
  final String? subtitle;

  /// null → dòng trung tính, chỉ có chevron (vd. học phí).
  final String? status;
  final HomeTodoTone tone;
  final VoidCallback? onTap;
  final HomeTodoDue due;

  /// Tiêu đề trên thẻ việc gấp nhất ("An · Toán"); null → [title].
  final String? headline;

  /// Mô tả trên thẻ việc gấp nhất; null → [subtitle].
  final String? detail;

  /// Cụm ngắn trong dòng "Còn n việc: …"; null → [title].
  final String? restLabel;
}

/// Khối "Cần xử lý": thẻ việc gấp nhất + dòng tóm tắt các việc còn lại
/// (chạm mở sheet đủ danh sách). Không có việc → dòng xanh "Mọi thứ ổn".
class HomeTodoSection extends StatelessWidget {
  const HomeTodoSection({
    super.key,
    required this.items,
    required this.status,
    required this.onRetry,
    this.errorMessage,
  });

  /// Đã sắp theo mức ưu tiên; phần tử đầu là việc gấp nhất.
  final List<HomeTodoItem> items;

  /// Trạng thái nguồn cảnh báo chính (bài quá hạn).
  final HomeSectionStatus status;
  final VoidCallback onRetry;
  final String? errorMessage;

  /// Số cụm tối đa trong dòng tóm tắt, phần dư thành "…".
  static const maxRestLabels = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loading =
        status == HomeSectionStatus.initial ||
        status == HomeSectionStatus.loading;
    final failed = status == HomeSectionStatus.failure;
    final allClear = !loading && !failed && items.isEmpty;

    final first = items.firstOrNull;
    final rest = items.skip(1).toList();
    String? restSummary;
    if (rest.isNotEmpty) {
      final labels = [
        for (final item in rest.take(maxRestLabels))
          item.restLabel ?? item.title,
      ].join(', ');
      restSummary = l10n.homeRestTasks(
        rest.length,
        rest.length > maxRestLabels ? '$labels…' : labels,
      );
    }
    final detail = first?.detail ?? first?.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ParentSectionHeader(l10n.parentHomeTodoTitle),
        if (loading) ...const [
          HomeSkeletonRow(horizontalPadding: kParentSectionHPadding),
          HomeSkeletonRow(horizontalPadding: kParentSectionHPadding),
        ],
        if (failed)
          HomeInlineError(
            message: errorMessage ?? l10n.parentHomeActionLoadFailed,
            padding: const EdgeInsetsDirectional.only(
              start: kParentSectionHPadding,
              end: AppSpacing.sm,
            ),
            onRetry: onRetry,
          ),
        if (allClear) const _AllClearRow(),
        if (first != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: kParentSectionHPadding,
            ),
            child: UrgentTaskCard(
              key: first.key,
              label: switch (first.due) {
                HomeTodoDue.overdue => l10n.homeDoFirstOverdue,
                HomeTodoDue.today => l10n.homeDoFirstDueToday,
                HomeTodoDue.none => l10n.homeDoFirst,
              },
              title: first.headline ?? first.title,
              subtitle: detail == null || detail.isEmpty ? null : detail,
              tone: switch (first.tone) {
                HomeTodoTone.danger => UrgentTaskTone.danger,
                HomeTodoTone.warning => UrgentTaskTone.warning,
                HomeTodoTone.info ||
                HomeTodoTone.neutral => UrgentTaskTone.neutral,
              },
              actionLabel: first.onTap == null ? null : l10n.homeActionView,
              onAction: first.onTap,
              restSummary: restSummary,
              onRestTap: restSummary == null
                  ? null
                  : () => showHomeTodoSheet(context, items),
            ),
          ),
      ],
    );
  }
}

/// Dòng "Mọi thứ ổn" (.okrow): nền successContainer radius 12.
class _AllClearRow extends StatelessWidget {
  const _AllClearRow();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tt = Theme.of(context).textTheme;
    return Container(
      key: const Key('home_todo_all_clear'),
      margin: const EdgeInsets.symmetric(horizontal: kParentSectionHPadding),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.successContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.check_rounded, size: 18, color: tokens.onSuccessContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.parentHomeAllClear,
              style: tt.bodyMedium?.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: tokens.onSuccessContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sheet đủ danh sách việc cần xử lý.
Future<void> showHomeTodoSheet(BuildContext context, List<HomeTodoItem> items) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final tt = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
          ),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    kParentSectionHPadding,
                    0,
                    kParentSectionHPadding,
                    6,
                  ),
                  child: Semantics(
                    header: true,
                    child: Text(
                      AppLocalizations.of(
                        sheetContext,
                      )!.parentHomeTodoAllTitle('${items.length}'),
                      style: tt.titleLarge?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    key: const Key('home_todo_sheet'),
                    child: ParentStatusRows(
                      children: [
                        for (final item in items)
                          HomeTodoRow(
                            item: item,
                            // Đóng sheet rồi mới mở màn đích
                            onTap: item.onTap == null
                                ? null
                                : () {
                                    Navigator.pop(sheetContext);
                                    item.onTap!();
                                  },
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Dòng việc cần xử lý = [ParentStatusRow] (vạch màu theo mức).
class HomeTodoRow extends StatelessWidget {
  HomeTodoRow({required this.item, VoidCallback? onTap})
    : _onTap = onTap ?? item.onTap,
      super(key: item.key);

  final HomeTodoItem item;
  final VoidCallback? _onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = item.subtitle;
    final status = item.status;
    return ParentStatusRow(
      title: item.title,
      subtitle: subtitle == null || subtitle.isEmpty ? null : subtitle,
      tone: switch (item.tone) {
        HomeTodoTone.danger => ParentTone.danger,
        HomeTodoTone.warning => ParentTone.warning,
        HomeTodoTone.info => ParentTone.info,
        HomeTodoTone.neutral => ParentTone.neutral,
      },
      trailingLabel: status == null || status.isEmpty ? null : status,
      onTap: _onTap,
    );
  }
}
