import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Lối tắt Trang chủ (.qk): lưới 4 cột Xin phép · Chuyên cần · Bài tập ·
/// Nhắn GV. Ô icon 44×44 radius 14 nền primaryContainer, nhãn 11/700.
class HomeShortcuts extends StatelessWidget {
  const HomeShortcuts({
    super.key,
    required this.onAbsence,
    required this.onAttendance,
    required this.onHomework,
    required this.onMessage,
  });

  final VoidCallback onAbsence;
  final VoidCallback onAttendance;
  final VoidCallback onHomework;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Shortcut(
            key: const Key('home_shortcut_absence'),
            icon: Icons.add_rounded,
            label: l10n.parentHomeShortcutAbsence,
            onTap: onAbsence,
          ),
          _Shortcut(
            key: const Key('home_shortcut_attendance'),
            icon: Icons.check_rounded,
            label: l10n.parentDrawerAttendance,
            onTap: onAttendance,
          ),
          _Shortcut(
            key: const Key('home_shortcut_homework'),
            icon: Icons.format_list_bulleted_rounded,
            label: l10n.parentHomeShortcutHomework,
            onTap: onHomework,
          ),
          _Shortcut(
            key: const Key('home_shortcut_message'),
            icon: Icons.mail_outline_rounded,
            label: l10n.parentHomeShortcutMessage,
            onTap: onMessage,
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Expanded(
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, size: 22, color: cs.onPrimaryContainer),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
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
