import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

/// Single student tile với avatar, tên, classes, quick actions.
class StudentListTile extends StatelessWidget {
  const StudentListTile({
    super.key,
    required this.name,
    required this.classes,
    this.phone,
    this.onMessage,
    this.onTap,
  });

  final String name;
  final List<String> classes;
  final String? phone;
  final VoidCallback? onMessage;
  final VoidCallback? onTap;

  String get _initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _callPhone(BuildContext context) async {
    final phoneNumber = phone?.replaceAll(RegExp(r'\s+'), '');
    if (phoneNumber == null || phoneNumber.isEmpty) return;

    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể gọi điện')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final hasPhone = phone != null && phone!.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: cs.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppSpacing.paddingLg,
          child: Row(
            children: [
              // Avatar với initials
              CircleAvatar(
                radius: 24,
                backgroundColor: cs.primaryContainer,
                child: Text(
                  _initials,
                  style: tt.titleMedium?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppSpacing.hGap12,
              // Info section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (classes.isNotEmpty) ...[
                      AppSpacing.vGap4,
                      Text(
                        classes.join(', '),
                        style: tt.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Quick actions
              if (hasPhone || onMessage != null) ...[
                AppSpacing.hGap8,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasPhone)
                      IconButton(
                        onPressed: () => _callPhone(context),
                        icon: const Icon(Icons.phone_outlined),
                        tooltip: 'Gọi điện',
                        iconSize: 20,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          foregroundColor: cs.primary,
                          backgroundColor: cs.primaryContainer,
                        ),
                      ),
                    if (onMessage != null) ...[
                      if (hasPhone) AppSpacing.hGap4,
                      IconButton(
                        onPressed: onMessage,
                        icon: const Icon(Icons.message_outlined),
                        tooltip: 'Nhắn tin',
                        iconSize: 20,
                        visualDensity: VisualDensity.compact,
                        style: IconButton.styleFrom(
                          foregroundColor: cs.secondary,
                          backgroundColor: cs.secondaryContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
