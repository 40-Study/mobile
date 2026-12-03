import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/app_drawer.dart' show AppDrawerBadge;

/// Một mục drawer; [badge] > 0 hiện số (vd đơn chờ duyệt).
class TeacherDrawerItem {
  const TeacherDrawerItem({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });
  final Key key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badge;
}

class TeacherDrawerGroup {
  const TeacherDrawerGroup(this.title, this.items);
  final String title;
  final List<TeacherDrawerItem> items;
}

/// Menu ☰ giáo viên: chỉ mục không có lối vào khác (theo menu web).
class TeacherDrawer extends StatelessWidget {
  const TeacherDrawer({
    super.key,
    required this.name,
    required this.subtitle,
    required this.groups,
  });
  final String name;
  final String subtitle;
  final List<TeacherDrawerGroup> groups;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? cs.primaryContainer : cs.primary;
    final fg = dark ? cs.onPrimaryContainer : cs.onPrimary;
    final initials = name.trim().isEmpty
        ? '?'
        : name
              .trim()
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .map((w) => w.characters.first)
              .toList()
              .reversed
              .take(2)
              .toList()
              .reversed
              .join()
              .toUpperCase();
    return Drawer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: bg,
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 16,
              16,
              14,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: cs.surface,
                  foregroundColor: cs.primary,
                  child: Text(
                    initials,
                    style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.titleMedium?.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tt.bodySmall?.copyWith(
                          color: fg.withValues(alpha: .85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              children: [
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                    child: Text(
                      group.title.toUpperCase(),
                      style: tt.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .6,
                      ),
                    ),
                  ),
                  for (final item in group.items)
                    ListTile(
                      key: item.key,
                      minTileHeight: 44,
                      leading: Icon(item.icon, color: cs.onSurfaceVariant),
                      title: Text(item.label),
                      trailing: item.badge > 0
                          ? AppDrawerBadge(count: item.badge)
                          : null,
                      onTap: () {
                        // Đóng menu trước rồi mới push
                        Navigator.of(context).pop();
                        item.onTap();
                      },
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
