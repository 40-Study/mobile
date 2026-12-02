import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Thanh hành động cố định ở đáy màn con (foot): kẻ mảnh phía trên,
/// các nút chia đều chiều ngang, [top] là dòng ghi chú phía trên nút.
class CommunityFootBar extends StatelessWidget {
  const CommunityFootBar({super.key, required this.children, this.top});

  final List<Widget> children;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (top != null) ...[top!, const SizedBox(height: AppSpacing.sm)],
              if (children.isNotEmpty)
                Row(
                  children: [
                    for (var i = 0; i < children.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.md),
                      Expanded(child: children[i]),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dòng ghi chú nhỏ có icon (vd "Bạn là trưởng nhóm…", "Đã gửi yêu cầu…").
class CommunityNoteLine extends StatelessWidget {
  const CommunityNoteLine({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppIconSize.sm, color: c),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: c),
          ),
        ),
      ],
    );
  }
}

/// Hộp ghi chú tô nền nhạt (DEMO, riêng tư, nhóm đầy…).
class CommunityNoteBox extends StatelessWidget {
  const CommunityNoteBox({
    super.key,
    required this.icon,
    required this.text,
    this.warning = false,
  });

  final IconData icon;
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final bg = warning ? tokens.streakContainer : cs.surfaceContainerHigh;
    final fg = warning ? tokens.streak : cs.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.borderMd),
      child: Row(
        children: [
          Icon(icon, size: AppIconSize.md, color: fg),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

enum CommunityChipTone { neutral, primary, warning, success }

/// Nhãn nhỏ bo tròn (quyền riêng tư, vai, trạng thái, chủ đề).
class CommunityChip extends StatelessWidget {
  const CommunityChip({
    super.key,
    required this.label,
    this.icon,
    this.tone = CommunityChipTone.neutral,
  });

  final String label;
  final IconData? icon;
  final CommunityChipTone tone;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final (bg, fg) = switch (tone) {
      CommunityChipTone.neutral => (
        cs.surfaceContainerHigh,
        cs.onSurfaceVariant,
      ),
      CommunityChipTone.primary => (cs.primaryContainer, cs.onPrimaryContainer),
      CommunityChipTone.warning => (tokens.streakContainer, tokens.streak),
      CommunityChipTone.success => (
        tokens.successContainer,
        tokens.onSuccessContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.borderFull),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppIconSize.xs, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: fg),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Đường kẻ mảnh giữa các dòng phẳng, thụt theo avatar.
class CommunityRowDivider extends StatelessWidget {
  const CommunityRowDivider({super.key, this.indent = AppSpacing.lg});

  final double indent;

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: indent,
    endIndent: AppSpacing.lg,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

/// Skeleton danh sách người/nhóm khi tải lần đầu.
class CommunitySkeletonList extends StatelessWidget {
  const CommunitySkeletonList({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      itemCount: count,
      separatorBuilder: (_, _) => const CommunityRowDivider(indent: 72),
      itemBuilder: (_, i) => const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            AppSkeleton(width: 44, height: 44, radius: AppRadius.full),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppSkeleton(width: 160, height: 14),
                  SizedBox(height: AppSpacing.sm),
                  AppSkeleton(width: 96, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trạng thái trống cuộn được (để kéo làm mới), dùng [AppStateView].
class CommunityEmptyView extends StatelessWidget {
  const CommunityEmptyView({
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
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      children: [
        AppStateView(
          icon: icon,
          title: message,
          actionLabel: actionLabel,
          onAction: onAction,
        ),
      ],
    );
  }
}

/// Khối lỗi: icon nền lỗi + câu thân thiện + nút Thử lại (OutlinedButton).
class CommunityErrorBlock extends StatelessWidget {
  const CommunityErrorBlock({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: cs.errorContainer,
              borderRadius: AppRadius.borderXl,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.cloud_off_rounded,
              size: 36,
              color: cs.onErrorContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(message, style: tt.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}

/// Lỗi cuộn được (kéo làm mới).
class CommunityErrorView extends StatelessWidget {
  const CommunityErrorView({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      children: [
        CommunityErrorBlock(
          message: message,
          retryLabel: retryLabel,
          onRetry: onRetry,
        ),
      ],
    );
  }
}

/// Tiêu đề mục trong màn cộng đồng (Giới thiệu, Bình luận…).
class CommunitySectionTitle extends StatelessWidget {
  const CommunitySectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Hộp xác nhận dạng sheet đáy: icon, tiêu đề, mô tả, nút xác nhận + Huỷ.
/// [extra] là nội dung thêm (vd ô nhập) nằm trên các nút.
Future<T?> showCommunityConfirmSheet<T>(
  BuildContext context, {
  required String title,
  required String message,
  required String cancelLabel,
  required Widget Function(BuildContext sheetContext) confirmBuilder,
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
  Widget? extra,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final cs = Theme.of(sheetContext).colorScheme;
      final tt = Theme.of(sheetContext).textTheme;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: AppIconBadge(
                  icon,
                  size: 56,
                  color: destructive ? cs.onErrorContainer : null,
                  background: destructive ? cs.errorContainer : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: tt.titleLarge, textAlign: TextAlign.center),
              if (message.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
              if (extra != null) ...[
                const SizedBox(height: AppSpacing.lg),
                extra,
              ],
              const SizedBox(height: AppSpacing.lg),
              confirmBuilder(sheetContext),
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(cancelLabel),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Style FilledButton xác nhận trong sheet (cao 48, đỏ nếu nguy hiểm).
ButtonStyle communityConfirmStyle(
  BuildContext context, {
  bool destructive = false,
}) {
  final cs = Theme.of(context).colorScheme;
  return FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    backgroundColor: destructive ? cs.error : null,
    foregroundColor: destructive ? cs.onError : null,
  );
}

// ===================================================================
// Tab nhảy nhanh tới mục (chỉ cuộn, không đổi dữ liệu)
// ===================================================================

/// Giữ key từng mục + ScrollController; [jumpTo] cuộn mục lên ngay dưới
/// thanh tab dính, [selected] cập nhật theo vị trí cuộn.
class SectionJumpController extends ChangeNotifier {
  SectionJumpController() {
    scroll.addListener(_onScroll);
  }

  final ScrollController scroll = ScrollController();
  final Map<Object, GlobalKey> _keys = {};
  List<Object> _ids = const [];
  Object? _selected;
  bool _jumping = false;

  /// Chiều cao thanh tab đang dính ở đầu vùng cuộn.
  double pinnedExtent = 0;

  Object? get selected => _selected ?? (_ids.isEmpty ? null : _ids.first);

  /// Khai báo thứ tự mục hiện có; mục đã chọn không còn → về mục đầu.
  void setSections(List<Object> ids) {
    _ids = List.of(ids);
    if (_selected != null && !_ids.contains(_selected)) _selected = null;
  }

  GlobalKey keyOf(Object id) =>
      _keys.putIfAbsent(id, () => GlobalKey(debugLabel: 'section-$id'));

  double? _offsetOf(Object id) {
    final box = _keys[id]?.currentContext?.findRenderObject();
    if (box == null || !box.attached) return null;
    final viewport = RenderAbstractViewport.maybeOf(box);
    return viewport?.getOffsetToReveal(box, 0).offset;
  }

  Future<void> jumpTo(Object id, Duration duration) async {
    _selected = id;
    notifyListeners();
    final offset = _offsetOf(id);
    if (offset == null || !scroll.hasClients) return;
    final position = scroll.position;
    final target = (offset - pinnedExtent).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _jumping = true;
    try {
      if (duration == Duration.zero) {
        scroll.jumpTo(target);
      } else {
        await scroll.animateTo(
          target,
          duration: duration,
          curve: AppMotion.standard,
        );
      }
    } finally {
      _jumping = false;
    }
  }

  void _onScroll() {
    if (_jumping || !scroll.hasClients || _ids.isEmpty) return;
    final current = scroll.offset + pinnedExtent + 1;
    var next = _ids.first;
    for (final id in _ids) {
      final o = _offsetOf(id);
      if (o != null && o <= current) next = id;
    }
    // Cuộn chạm đáy → chọn mục cuối
    if (scroll.position.extentAfter < 1) next = _ids.last;
    if (next != selected) {
      _selected = next;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }
}

/// Header dính chứa hàng tab gạch chân nhảy tới mục.
class SectionJumpHeader extends StatelessWidget {
  const SectionJumpHeader({
    super.key,
    required this.controller,
    required this.ids,
    required this.labels,
  });

  final SectionJumpController controller;
  final List<Object> ids;
  final List<String> labels;

  static double extentOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(20) + 28 + 1;

  @override
  Widget build(BuildContext context) {
    final extent = extentOf(context);
    controller
      ..pinnedExtent = extent
      ..setSections(ids);
    return SliverPersistentHeader(
      pinned: true,
      delegate: _JumpHeaderDelegate(
        extent: extent,
        child: _JumpBar(controller: controller, ids: ids, labels: labels),
      ),
    );
  }
}

class _JumpHeaderDelegate extends SliverPersistentHeaderDelegate {
  _JumpHeaderDelegate({required this.extent, required this.child});

  final double extent;
  final Widget child;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      child;

  @override
  bool shouldRebuild(_JumpHeaderDelegate old) =>
      old.extent != extent || old.child != child;
}

class _JumpBar extends StatelessWidget {
  const _JumpBar({
    required this.controller,
    required this.ids,
    required this.labels,
  });

  final SectionJumpController controller;
  final List<Object> ids;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Material(
      color: cs.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: ListenableBuilder(
          listenable: controller,
          // Row chia đều (không Scrollable) để không lẫn với vùng cuộn chính
          builder: (context, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                for (var i = 0; i < ids.length; i++)
                  Expanded(
                    child: _JumpTab(
                      label: labels[i],
                      selected: controller.selected == ids[i],
                      onTap: () => controller.jumpTo(
                        ids[i],
                        AppMotion.of(context, AppMotion.medium),
                      ),
                      color: cs.primary,
                      muted: cs.onSurfaceVariant,
                      style: tt.labelLarge,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JumpTab extends StatelessWidget {
  const _JumpTab({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
    required this.muted,
    required this.style,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final Color muted;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          constraints: const BoxConstraints(minWidth: 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? color : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: style?.copyWith(color: selected ? color : muted),
            ),
          ),
        ),
      ),
    );
  }
}
