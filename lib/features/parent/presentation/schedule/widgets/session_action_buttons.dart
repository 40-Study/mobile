import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Sticky Bottom Action Bar cho màn hình chi tiết ca học
class SessionDetailBottomBar extends StatelessWidget {
  const SessionDetailBottomBar({
    super.key,
    required this.isCompleted,
    this.onTeacherChat,
    required this.onReminder,
    this.onAbsenceRequest,
  });

  final bool isCompleted;

  /// null = chưa xác định được giáo viên (preview/thiếu instructor_id).
  final VoidCallback? onTeacherChat;
  final VoidCallback onReminder;

  /// null = buổi đã/đang diễn ra hoặc đã có đơn.
  final VoidCallback? onAbsenceRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: isCompleted
            ? _buildCompletedActions(cs, tt, l10n)
            : _buildUpcomingActions(cs, tt, l10n),
      ),
    );
  }

  Widget _buildCompletedActions(
    ColorScheme cs,
    TextTheme tt,
    AppLocalizations l10n,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              onPressed: onTeacherChat,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
              label: Text(l10n.parentMessageTeacher),
              style: OutlinedButton.styleFrom(
                textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                foregroundColor: cs.slate700,
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: onReminder,
              icon: const Icon(Icons.notifications_active_rounded, size: 17),
              label: Text(l10n.parentSessionRemindChild),
              style: FilledButton.styleFrom(
                textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpcomingActions(
    ColorScheme cs,
    TextTheme tt,
    AppLocalizations l10n,
  ) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              key: const Key('session_absence_request'),
              onPressed: onAbsenceRequest,
              icon: Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: onAbsenceRequest == null
                    ? null
                    : const Color(0xFFD97706),
              ),
              label: Text(l10n.parentSessionAbsenceLate),
              style: OutlinedButton.styleFrom(
                textStyle: tt.labelLarge,
                foregroundColor: cs.slate700,
                side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: onTeacherChat,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
              label: Text(l10n.parentSessionMessageTeacher),
              style: FilledButton.styleFrom(
                textStyle: tt.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
