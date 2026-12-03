import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màu trạng thái việc cần xử lý: đỏ chỉ quá hạn, cam vắng chưa phép.
enum HomeTodoTone { danger, warning, info, neutral }

/// Một việc trong "Cần xử lý": tiêu đề đậm + dòng phụ (hạn/ngày).
class HomeTodoItem {
  const HomeTodoItem({
    required this.key,
    required this.title,
    required this.tone,
    this.subtitle,
    this.status,
    this.onTap,
  });

  final Key key;
  final String title;
  final String? subtitle;

  /// null → dòng trung tính, chỉ có chevron (vd. học phí).
  final String? status;
  final HomeTodoTone tone;
  final VoidCallback? onTap;
}

/// Khối "Cần xử lý": tối đa [maxRows] dòng + "Xem tất cả (n)" mở sheet.
/// Không có việc → dòng xanh "Mọi thứ ổn".
class HomeTodoSection extends StatelessWidget {
  const HomeTodoSection({
    super.key,
    required this.items,
    required this.status,
    required this.onRetry,
    this.errorMessage,
  });

  /// Đã sắp theo mức ưu tiên.
  final List<HomeTodoItem> items;

  /// Trạng thái nguồn cảnh báo chính (bài quá hạn).
  final HomeSectionStatus status;
  final VoidCallback onRetry;
  final String? errorMessage;

  static const maxRows = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loading =
        status == HomeSectionStatus.initial ||
        status == HomeSectionStatus.loading;
    final failed = status == HomeSectionStatus.failure;
    final allClear = !loading && !failed && items.isEmpty;

    final more = items.length > maxRows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ParentSectionHeader(
          l10n.parentHomeTodoTitle,
          actionLabel: more
              ? l10n.parentHomeViewAllCount('${items.length}')
              : null,
          onAction: more ? () => showHomeTodoSheet(context, items) : null,
        ),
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
        ParentStatusRows(
          children: [
            for (final item in items.take(maxRows)) HomeTodoRow(item: item),
          ],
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
