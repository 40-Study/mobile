import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Nhóm dòng phẳng (v7): tiêu đề mục 17/900 (+ link phải 12.5) rồi các dòng
/// kẻ mảnh, không card.
class ParentFlatSection extends StatelessWidget {
  const ParentFlatSection({
    super.key,
    this.title,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    required this.children,
  });

  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              kParentSectionHPadding,
              14,
              kParentSectionHPadding,
              6,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: tt.titleMedium?.copyWith(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                  ),
                ),
                // Không Flexible: chia flex đẩy link ra giữa
                if (actionLabel != null && onAction != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.45,
                    ),
                    child: TextButton(
                      key: actionKey,
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        foregroundColor: cs.primary,
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.sm,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        textStyle: tt.labelLarge?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(
                        actionLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        AppRowGroup(surface: false, children: children),
      ],
    );
  }
}

/// Avatar chữ cho dòng con / giáo viên.
class ParentRowAvatar extends StatelessWidget {
  const ParentRowAvatar({super.key, required this.name, this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) => CachedAvatar(
    url: url,
    radius: AppIconSize.avatar / 2,
    backgroundColor: context.tokens.roleContainer(
      AppRole.parent,
      Theme.of(context).colorScheme,
    ),
    name: name,
  );
}

/// Dòng hành động chữ màu (Liên kết thêm con, Đăng xuất, Huỷ liên kết).
class ParentActionRow extends StatelessWidget {
  const ParentActionRow({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.destructive = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool destructive;

  /// Đang chạy → thay icon bằng spinner nhỏ.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = destructive ? cs.error : cs.primary;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                if (busy)
                  const SizedBox.square(
                    dimension: AppIconSize.md,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else if (icon != null)
                  SizedBox(
                    width: AppIconSize.avatar,
                    child: Icon(icon, color: color, size: AppIconSize.lg),
                  ),
                if (busy || icon != null) AppSpacing.hGap12,
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: enabled ? color : cs.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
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

/// Cặp nhãn – giá trị một dòng (Email, Ngày sinh…).
class ParentKeyValueRow extends StatelessWidget {
  const ParentKeyValueRow({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
