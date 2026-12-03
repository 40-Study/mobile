import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/l10n/app_localizations.dart';

/// Mục "Lớp đang học": tối đa [maxRows] dòng vạch teal, đuôi điểm TB
/// Nunito 900 16 (xanh ≥8, cam 5–8, đỏ <5; thiếu điểm → không hiện).
class HomeClassSection extends StatelessWidget {
  const HomeClassSection({
    super.key,
    required this.classes,
    required this.analytics,
    this.showChildName = false,
    this.onOpenLearning,
    this.onOpenClass,
  });

  final List<ParentHomeClass> classes;

  /// Nguồn điểm theo lớp (classGrades) của từng con.
  final List<ParentAnalyticsData> analytics;

  /// "Cả nhà": tên con đứng đầu dòng phụ.
  final bool showChildName;
  final VoidCallback? onOpenLearning;
  final ValueChanged<ParentHomeClass>? onOpenClass;

  static const maxRows = 4;

  /// Điểm TB thang 10 của lớp; null = chưa có điểm.
  static double? scoreOf(
    ParentHomeClass c,
    List<ParentAnalyticsData> analytics,
  ) {
    final name = c.summary.name.trim();
    if (name.isEmpty) return null;
    for (final a in analytics) {
      if (a.childId != null && a.childId != c.childId) continue;
      for (final g in a.classGrades) {
        if (g.className.trim() == name && g.maxScore > 0) {
          return g.score / g.maxScore * 10;
        }
      }
    }
    return null;
  }

  static ParentTone toneOf(double score) => score >= 8
      ? ParentTone.success
      : score >= 5
      ? ParentTone.warning
      : ParentTone.danger;

  @override
  Widget build(BuildContext context) {
    if (classes.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final scoreFormat = NumberFormat.decimalPattern(locale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = 1;
    return Column(
      key: const Key('home_class_section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ParentSectionHeader(
          l10n.parentLearnSectionClasses,
          actionLabel: onOpenLearning == null ? null : l10n.parentLearning,
          onAction: onOpenLearning,
        ),
        ParentStatusRows(
          children: [
            for (final c in classes.take(maxRows))
              Builder(
                builder: (context) {
                  final score = scoreOf(c, analytics);
                  final sub = [
                    if (showChildName && c.childName.isNotEmpty) c.childName,
                    ?_text(c.summary.teacherName),
                    ?_text(c.summary.scheduleSummary),
                  ].join(' · ');
                  return ParentStatusRow(
                    key: Key('home_class_${c.childId}_${c.summary.id}'),
                    title: c.summary.name.isEmpty
                        ? l10n.parentClassDefaultName
                        : c.summary.name,
                    subtitle: sub.isEmpty ? null : sub,
                    tone: ParentTone.info,
                    trailing: score == null
                        ? null
                        : Text(
                            scoreFormat.format(score),
                            style: tt.titleMedium?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: toneOf(score).textColor(context),
                            ),
                          ),
                    onTap: onOpenClass == null ? null : () => onOpenClass!(c),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  static String? _text(String? s) {
    final t = s?.trim();
    return t == null || t.isEmpty ? null : t;
  }
}
