import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Widget danh sách Lộ trình & Danh sách buổi học dạng Timeline dọc
class ClassLessonTimelineWidget extends StatelessWidget {
  const ClassLessonTimelineWidget({
    super.key,
    required this.lessons,
    this.onTapLesson,
  });

  final List<ClassLessonItem> lessons;
  final void Function(ClassLessonItem item)? onTapLesson;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tiêu đề header của section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.parentClassSessionsTitle,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              l10n.parentClassSessionCount(lessons.length),
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Container màu trắng chứa Timeline
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: lessons.isEmpty
              ? Text(
                  l10n.parentClassNoSessions,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 13,
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: lessons.length,
                  itemBuilder: (context, index) {
                    final item = lessons[index];
                    final isLast = index == lessons.length - 1;

                    return _buildTimelineItem(context, item, isLast);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    ClassLessonItem item,
    bool isLast,
  ) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Cột Icon Node + Đường line dọc
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 4),
                _buildDotIndicator(item.status),
                if (!isLast)
                  Expanded(
                    child: Container(width: 2, color: const Color(0xFFE2E8F0)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // 2. Nội dung thông tin buổi học
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hàng Tiêu đề buổi + Badge trạng thái
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            color: const Color(0xFF0F172A),
                            fontWeight:
                                item.status == ClassLessonStatus.completedToday
                                ? FontWeight.w800
                                : FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusBadge(item, _statusLabel(context, item)),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Dòng phụ đề tóm tắt buổi học
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _buildSubtitleText(context, item),
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // Nút link Xem bài học (nếu có)
                  if (item.canViewLesson &&
                      item.status == ClassLessonStatus.completedToday) ...[
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: onTapLesson == null
                          ? null
                          : () => onTapLesson!(item),
                      child: Text(
                        onTapLesson == null
                            ? AppLocalizations.of(
                                context,
                              )!.parentLabelUnavailable(
                                AppLocalizations.of(
                                  context,
                                )!.parentClassViewLesson,
                              )
                            : '${AppLocalizations.of(context)!.parentClassViewLesson} →',
                        style: TextStyle(
                          color: onTapLesson == null
                              ? const Color(0xFF94A3B8)
                              : const Color(0xFF2563EB),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDotIndicator(ClassLessonStatus status) {
    switch (status) {
      case ClassLessonStatus.completedToday:
        return Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(
            color: Color(0xFF16A34A),
            shape: BoxShape.circle,
          ),
        );
      case ClassLessonStatus.completed:
        return Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: Color(0xFF94A3B8),
            shape: BoxShape.circle,
          ),
        );
      case ClassLessonStatus.upcoming:
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFCBD5E1), width: 2),
          ),
        );
      case ClassLessonStatus.inProgress:
        return Container(
          width: 12,
          height: 12,
          decoration: const BoxDecoration(
            color: Color(0xFF2563EB),
            shape: BoxShape.circle,
          ),
        );
      case ClassLessonStatus.cancelled:
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFCA5A5), width: 2),
          ),
        );
    }
  }

  // Preview có nhãn sẵn; item API dựng theo locale từ status
  String _statusLabel(BuildContext context, ClassLessonItem item) {
    if (item.statusLabel.isNotEmpty) return item.statusLabel;
    final l10n = AppLocalizations.of(context)!;
    return switch (item.status) {
      ClassLessonStatus.completedToday => l10n.parentClassSessionToday,
      ClassLessonStatus.completed => l10n.parentClassSessionCompleted,
      ClassLessonStatus.upcoming => l10n.parentClassSessionUpcoming,
      ClassLessonStatus.inProgress => l10n.parentClassSessionInProgress,
      ClassLessonStatus.cancelled => l10n.parentClassSessionCancelled,
    };
  }

  Widget _buildStatusBadge(ClassLessonItem item, String label) {
    switch (item.status) {
      case ClassLessonStatus.completedToday:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF15803D),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        );
      case ClassLessonStatus.completed:
        return Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        );
      case ClassLessonStatus.inProgress:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFDBEAFE),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1D4ED8),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        );
      case ClassLessonStatus.cancelled:
        return Text(
          label,
          style: const TextStyle(
            color: Color(0xFFDC2626),
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        );
      case ClassLessonStatus.upcoming:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        );
    }
  }

  String _buildSubtitleText(BuildContext context, ClassLessonItem item) {
    final l10n = AppLocalizations.of(context)!;
    final parts = <String>[];
    if (item.timeSubtitle.isNotEmpty) {
      parts.add(item.timeSubtitle);
    }
    if (item.quizScoreText != null) {
      parts.add('Điểm quiz: ${item.quizScoreText}');
    }
    if (item.hasVideoRecording) {
      parts.add('Có video xem lại');
    }
    if (item.noteText != null) {
      parts.add(item.noteText!);
    }
    if (item.attendance case final attendance?) {
      parts.add(switch (attendance) {
        ClassAttendanceStatus.present => l10n.parentClassAttendancePresent,
        ClassAttendanceStatus.absent => l10n.parentClassAttendanceAbsent,
        ClassAttendanceStatus.late => l10n.parentClassAttendanceLate,
        ClassAttendanceStatus.excused => l10n.parentClassAttendanceExcused,
      });
    }
    return parts.join(' · ');
  }
}
