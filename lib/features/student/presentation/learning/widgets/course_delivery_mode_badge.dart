import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Pill "Tự học" / "Học theo lớp" theo `delivery_mode`; không rõ → không render.
class CourseDeliveryModeBadge extends StatelessWidget {
  const CourseDeliveryModeBadge({super.key, required this.mode});

  final CourseDeliveryMode? mode;

  @override
  Widget build(BuildContext context) {
    final mode = this.mode;
    if (mode == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final isCohort = mode == CourseDeliveryMode.cohort;

    return Container(
      key: const Key('course_delivery_mode_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isCohort ? cs.secondaryContainer : cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCohort ? Icons.groups_rounded : Icons.person_rounded,
            size: 12,
            color: isCohort ? cs.onSecondaryContainer : cs.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              isCohort
                  ? l10n.courseDeliveryCohort
                  : l10n.courseDeliverySelfPaced,
              style: tt.labelSmall?.copyWith(
                color: isCohort ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
