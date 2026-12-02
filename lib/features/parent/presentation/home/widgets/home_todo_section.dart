import 'package:flutter/material.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/presentation/home/widgets/home_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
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
/// Không có việc → ẩn hẳn khối.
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
    if (!loading && !failed && items.isEmpty) return const SizedBox.shrink();

    final more = items.length > maxRows;
    return ParentSection(
      title: l10n.parentHomeTodoTitle,
      actionLabel: more ? l10n.parentHomeViewAllCount('${items.length}') : null,
      onAction: more ? () => showHomeTodoSheet(context, items) : null,
      children: [
        if (loading) ...const [HomeSkeletonRow(), HomeSkeletonRow()],
        if (failed)
          HomeInlineError(
            message: errorMessage ?? l10n.parentHomeActionLoadFailed,
            onRetry: onRetry,
          ),
        for (final item in items.take(maxRows)) HomeTodoRow(item: item),
      ],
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
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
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
                  child: ListView(
                    key: const Key('home_todo_sheet'),
                    shrinkWrap: true,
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
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Dòng phẳng: padding 10/0, min 52, viền dưới 1dp; tiêu đề 13/700,
/// dòng phụ 11.5 onSurfaceVariant, trạng thái chấm + chữ bên phải.
class HomeTodoRow extends StatelessWidget {
  HomeTodoRow({required this.item, VoidCallback? onTap})
    : _onTap = onTap ?? item.onTap,
      super(key: item.key);

  final HomeTodoItem item;
  final VoidCallback? _onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final (text, dot) = switch (item.tone) {
      HomeTodoTone.danger => (cs.error, cs.error),
      HomeTodoTone.warning => (tokens.warningText, tokens.warning),
      HomeTodoTone.info => (cs.primary, cs.primary),
      HomeTodoTone.neutral => (cs.onSurfaceVariant, cs.onSurfaceVariant),
    };
    final subtitle = item.subtitle;
    final status = item.status;

    final row = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.title,
                      style: tt.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        color: cs.onSurface,
                      ),
                    ),
                    if (subtitle != null && subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: tt.bodySmall?.copyWith(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 11),
              if (status != null && status.isNotEmpty)
                Flexible(
                  child: HomeStatusLabel(
                    label: status,
                    color: text,
                    dotColor: dot,
                  ),
                )
              else if (_onTap != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
    if (_onTap == null) return row;
    return InkWell(onTap: _onTap, child: row);
  }
}
