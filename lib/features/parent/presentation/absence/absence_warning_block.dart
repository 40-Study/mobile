import 'package:flutter/material.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Các dòng cảnh báo theo mã (l10n từ số liệu); mã lạ dùng câu của server.
List<String> absenceWarningLines(AppLocalizations l10n, AbsenceStats stats) => [
  for (final w in stats.warnings)
    switch (w.code) {
      AbsenceWarningCode.monthly when stats.monthNumber > 0 =>
        l10n.absenceWarningMonthly(stats.monthNumber, stats.monthAbsences),
      AbsenceWarningCode.classRate when stats.classSessions > 0 =>
        l10n.absenceWarningClassRate(
          stats.classAbsences,
          stats.classSessions,
          (stats.classAbsences * 100 / stats.classSessions).round(),
        ),
      AbsenceWarningCode.consecutive => l10n.absenceWarningConsecutive(
        stats.consecutiveAbsences,
      ),
      _ => w.message,
    },
].where((line) => line.isNotEmpty).toList();

/// Khối cam "vắng khá nhiều" dùng chung cho form học viên và phụ huynh
/// (khối nổi duy nhất của màn). Chỉ cảnh báo, không chặn gửi.
class AbsenceWarningBlock extends StatelessWidget {
  const AbsenceWarningBlock({
    super.key,
    required this.title,
    required this.stats,
  });

  final String title;
  final AbsenceStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final lines = absenceWarningLines(l10n, stats);
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        key: const Key('absence_warning_block'),
        decoration: BoxDecoration(
          color: tokens.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: tokens.warning.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: tokens.warningText,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.titleSmall?.copyWith(
                        color: tokens.warningText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    for (final line in lines) ...[
                      AppSpacing.vGap4,
                      Text(
                        line,
                        style: tt.bodyMedium?.copyWith(color: cs.onSurface),
                      ),
                    ],
                    AppSpacing.vGap4,
                    Text(
                      l10n.absenceWarningFooter,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
