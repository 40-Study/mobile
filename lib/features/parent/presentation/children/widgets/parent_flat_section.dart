import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Nhóm dòng phẳng: tiêu đề nhỏ (+ link phải) rồi các dòng kẻ mảnh, không card.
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
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title!,
                      style: tt.titleSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(
                    key: actionKey,
                    onPressed: onAction,
                    child: Text(actionLabel!),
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

/// Đầu màn kiểu hồ sơ: tên to bên trái, dòng phụ, avatar bên phải.
class ParentProfileHeader extends StatelessWidget {
  const ParentProfileHeader({
    super.key,
    required this.name,
    this.subtitle,
    this.avatarUrl,
    this.action,
  });

  final String name;
  final String? subtitle;
  final String? avatarUrl;

  /// Link dưới tên (vd "Sửa hồ sơ").
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  AppSpacing.vGap4,
                  Text(
                    subtitle!,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
                ?action,
              ],
            ),
          ),
          AppSpacing.hGap16,
          CachedAvatar(
            url: avatarUrl,
            radius: AppIconSize.hero / 2 + AppSpacing.sm,
            backgroundColor: context.tokens.roleContainer(AppRole.parent, cs),
            name: name,
          ),
        ],
      ),
    );
  }
}
