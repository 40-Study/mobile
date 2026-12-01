import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_session_detail_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Card kết quả bài tập trên lớp (Quiz)
class SessionQuizResultCard extends StatelessWidget {
  const SessionQuizResultCard({
    super.key,
    required this.detail,
    this.onViewDetailsTap,
  });

  final ParentSessionDetail detail;

  /// null = không có chi tiết đáp án → ẩn link.
  final VoidCallback? onViewDetailsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final analysis = detail.completedAnalysis;
    final correct = analysis?.quizCorrectAnswers ?? 3;
    final total = analysis?.quizTotalQuestions ?? 5;
    final percentage = analysis?.quizPercentage ?? 60;
    final scoreLabel = analysis?.scoreLabel ?? l10n.parentQuizNeedsPractice;

    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.parentQuizResultHeader,
                style: tt.labelSmall?.copyWith(
                  color: cs.slate400,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: AppRadius.borderSm,
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Text(
                  scoreLabel,
                  style: tt.labelSmall?.copyWith(
                    color: const Color(0xFFB45309),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            analysis?.quizTitle ?? 'Quiz & Thực hành tính toán nhanh',
            style: tt.titleMedium?.copyWith(
              color: cs.slate900,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),

          // Khối thống kê
          Row(
            children: [
              SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: percentage / 100,
                      strokeWidth: 5.5,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: const AlwaysStoppedAnimation(
                        Color(0xFF2563EB),
                      ),
                    ),
                    Center(
                      child: Text(
                        '$correct/$total',
                        style: tt.labelMedium?.copyWith(
                          color: cs.slate900,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.parentQuizCorrectRatio(correct, total),
                          style: tt.titleLarge?.copyWith(
                            color: cs.slate900,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$percentage%',
                            style: tt.labelSmall?.copyWith(
                              color: const Color(0xFF1D4ED8),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.parentQuizTimeSpent(
                        analysis?.timeSpentMins ?? 18,
                        analysis?.timeLimitMins ?? 25,
                      ),
                      style: tt.bodySmall?.copyWith(
                        color: cs.slate500,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Segment Bar
          Row(
            children: List.generate(total, (index) {
              final isCorrect = index < correct;
              return Expanded(
                child: Container(
                  height: 6,
                  margin: EdgeInsets.only(right: index < total - 1 ? 4 : 0),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF43F5E),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 14, color: cs.slate400),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  l10n.parentQuizSummaryHint(correct, total),
                  style: tt.labelSmall?.copyWith(
                    color: cs.slate600,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (onViewDetailsTap != null) ...[
            const SizedBox(height: 12),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 10),
            InkWell(
              onTap: onViewDetailsTap,
              borderRadius: AppRadius.borderSm,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      l10n.parentQuizViewDetails,
                      style: tt.labelMedium?.copyWith(color: cs.blue600),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: cs.blue600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Card đánh giá và nhận xét của giáo viên
class SessionTeacherFeedbackCard extends StatelessWidget {
  const SessionTeacherFeedbackCard({super.key, required this.detail});

  final ParentSessionDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final analysis = detail.completedAnalysis;
    final teacher = detail.teacherInfo;
    final comment =
        analysis?.teacherComment ?? l10n.parentTeacherCommentPending;

    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x050F172A),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.parentTeacherFeedbackHeader,
            style: tt.labelSmall?.copyWith(
              color: cs.slate400,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 12),

          // Thông tin giáo viên
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFEFF6FF),
                child: Text(
                  teacher?.fullName.isNotEmpty == true
                      ? teacher!.fullName[0].toUpperCase()
                      : 'C',
                  style: const TextStyle(
                    color: Color(0xFF1D4ED8),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher?.displayTitleWithName ??
                          detail.session.instructorName,
                      style: tt.titleSmall?.copyWith(
                        color: cs.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Chỉ hiện môn/thời điểm khi API có, không dựng mẫu
                    if (analysis?.teacherSubject != null ||
                        analysis?.teacherCommentTime != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        [
                          ?analysis?.teacherSubject,
                          ?analysis?.teacherCommentTime,
                        ].join(' · '),
                        style: tt.labelSmall?.copyWith(
                          color: cs.slate500,
                          fontWeight: FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Hộp trích dẫn
          // Border bo góc cần 1 màu → viền xám ngoài + vạch xanh bên trong
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: cs.slate50,
              borderRadius: AppRadius.borderMd,
              border: Border.all(color: cs.slate200),
            ),
            child: Container(
              padding: AppSpacing.paddingMd,
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: cs.blue600, width: 3.5)),
              ),
              child: Text(
                '"$comment"',
                style: tt.bodySmall?.copyWith(color: cs.slate800, height: 1.45),
              ),
            ),
          ),
          // Tag chuyên cần: chỉ khi có dữ liệu buổi học thật
          if (analysis != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: AppRadius.borderSm,
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: Color(0xFF059669),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l10n.parentAttendanceTag(
                          switch (analysis.attendanceStatus) {
                            '' => l10n.parentClassAttendancePresent,
                            final status => status,
                          },
                        ),
                        style: tt.labelSmall?.copyWith(
                          color: const Color(0xFF065F46),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: AppRadius.borderSm,
                  ),
                  child: Text(
                    l10n.parentAttendedMinutes(
                      analysis.attendedMinutes,
                      analysis.totalMinutes,
                    ),
                    style: tt.labelSmall?.copyWith(color: cs.slate700),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Card bước tiếp theo: Bài tập về nhà + Link Insights
class SessionHomeworkNextStepCard extends StatelessWidget {
  const SessionHomeworkNextStepCard({
    super.key,
    required this.detail,
    required this.onInsightsTap,
  });

  final ParentSessionDetail detail;
  final VoidCallback onInsightsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final analysis = detail.completedAnalysis;

    return Container(
      width: double.infinity,
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  size: 16,
                  color: Color(0xFFD97706),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.parentNextStepsHeader,
                style: tt.labelSmall?.copyWith(
                  color: const Color(0xFFB45309),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          // Chỉ hiện bài tập khi có dữ liệu thật, không dựng mẫu
          if (analysis != null && analysis.hasHomework) ...[
            const SizedBox(height: 12),
            Text(
              l10n.parentHomeworkLabel,
              style: tt.labelMedium?.copyWith(color: cs.slate600),
            ),
            const SizedBox(height: 2),
            Text(
              analysis.homeworkTitle!,
              style: tt.titleSmall?.copyWith(
                color: cs.slate900,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (analysis.homeworkDueDate != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      analysis.homeworkDueDate!,
                      style: tt.labelSmall?.copyWith(
                        color: const Color(0xFFDC2626),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    analysis.homeworkStatus ??
                        l10n.parentHomeworkStatusNotSubmitted,
                    style: tt.labelSmall?.copyWith(
                      color: const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFFDE68A)),
          const SizedBox(height: 10),
          InkWell(
            onTap: onInsightsTap,
            borderRadius: AppRadius.borderSm,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.insights_rounded,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.parentViewInsightsTrend,
                    style: tt.labelMedium?.copyWith(
                      color: const Color(0xFFB45309),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
