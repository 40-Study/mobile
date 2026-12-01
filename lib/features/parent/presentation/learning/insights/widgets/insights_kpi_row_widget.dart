import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_learning_insights_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Widget hiển thị 3 chỉ số học tập trọng yếu và mức độ tập trung & tương tác
class InsightsKpiRowWidget extends StatelessWidget {
  const InsightsKpiRowWidget({super.key, required this.insights});

  final ParentLearningInsightsModel insights;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nhãn phụ UPPERCASE
        Text(
          l10n.parentInsightsKeyMetrics,
          style: tt.labelSmall?.copyWith(
            color: cs.slate500,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),

        // Tiêu đề phần + Badge tuần
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              insights.overviewTitle,
              style: tt.titleLarge?.copyWith(
                color: cs.slate900,
                fontWeight: FontWeight.w800,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    insights.weekBadge,
                    style: tt.labelMedium?.copyWith(
                      color: const Color(0xFF15803D),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Card chỉ số
        Container(
          padding: AppSpacing.paddingLg,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: cs.shadow.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              // 3 Cột chỉ số chính
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cột 1: Tham dự lớp
                  Expanded(
                    child: _buildKpiColumn(
                      tt: tt,
                      title: l10n.parentInsightsKpiAttendance,
                      value: '${insights.attendanceRatePercent}%',
                      valueColor: cs.slate900,
                      highlightText: '+4%',
                      highlightColor: const Color(0xFF16A34A),
                      subtext: ' (23/25 buổi)',
                    ),
                  ),
                  _buildDivider(),

                  // Cột 2: Hoàn thành bài
                  Expanded(
                    child: _buildKpiColumn(
                      tt: tt,
                      title: l10n.parentInsightsKpiCompletion,
                      value: '${insights.homeworkCompletionPercent}%',
                      valueColor: cs.slate900,
                      highlightText: l10n.parentInsightsKpiOnTime,
                      highlightColor: const Color(0xFF2563EB),
                      subtext: ' (17/20)',
                    ),
                  ),
                  _buildDivider(),

                  // Cột 3: Điểm trung bình
                  Expanded(
                    child: _buildKpiColumn(
                      tt: tt,
                      title: l10n.parentInsightsKpiAverage,
                      value: insights.averageGrade.toStringAsFixed(1),
                      valueColor: const Color(0xFF2563EB),
                      highlightText: '+0.8',
                      highlightColor: const Color(0xFF16A34A),
                      subtext: l10n.parentInsightsKpiVsTermStart,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              Divider(
                color: cs.outlineVariant.withValues(alpha: 0.35),
                height: 1,
              ),
              const SizedBox(height: 12),

              // Dòng chân card: Mức độ tập trung & tương tác trên lớp
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.parentInsightsFocusEngagement,
                      style: tt.bodyMedium?.copyWith(
                        color: cs.slate700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${insights.focusAndInteractionPercent}% ',
                          style: tt.titleSmall?.copyWith(
                            color: cs.slate900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: '(${insights.focusAndInteractionStatus})',
                          style: tt.bodySmall?.copyWith(color: cs.slate500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiColumn({
    required TextTheme tt,
    required String title,
    required String value,
    required Color valueColor,
    required String highlightText,
    required Color highlightColor,
    required String subtext,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: tt.bodySmall?.copyWith(
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: tt.headlineMedium?.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w800,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          text: TextSpan(
            children: [
              TextSpan(
                text: highlightText,
                style: tt.labelSmall?.copyWith(
                  color: highlightColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: subtext,
                style: tt.labelSmall?.copyWith(
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 48,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFFE2E8F0),
    );
  }
}
