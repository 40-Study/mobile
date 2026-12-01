import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:study/features/parent/data/models/parent_session_detail_model.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Bottom Sheet chi tiết bài Quiz trên lớp
void showQuizAnswersSheet(BuildContext context) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cs.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.parentQuizSheetTitle,
                style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Học sinh làm đúng 3 / 5 câu trắc nghiệm (60%)',
            style: tt.bodyMedium?.copyWith(color: cs.slate600),
          ),
          const Divider(height: 24),
          _QuizAnswerTile(
            questionNum: 1,
            topic: 'Xác định tập nghiệm phương trình bậc nhất',
            isCorrect: true,
            detail: 'Đúng · Hoàn thành trong 2.5 phút',
          ),
          _QuizAnswerTile(
            questionNum: 2,
            topic: 'Biến đổi phân thức đại số cơ bản',
            isCorrect: true,
            detail: 'Đúng · Hoàn thành trong 3 phút',
          ),
          _QuizAnswerTile(
            questionNum: 3,
            topic: 'Quy đồng mẫu thức chứa tham số',
            isCorrect: false,
            detail: 'Chưa chính xác · Chọn B (Đáp án đúng: C)',
          ),
          _QuizAnswerTile(
            questionNum: 4,
            topic: 'Rút gọn biểu thức điều kiện xác định',
            isCorrect: true,
            detail: 'Đúng · Hoàn thành trong 4 phút',
          ),
          _QuizAnswerTile(
            questionNum: 5,
            topic: 'Tìm giá trị nguyên để biểu thức đạt cực đại',
            isCorrect: false,
            detail: 'Chưa chính xác · Chọn A (Đáp án đúng: D)',
          ),
        ],
      ),
    ),
  );
}

class _QuizAnswerTile extends StatelessWidget {
  const _QuizAnswerTile({
    required this.questionNum,
    required this.topic,
    required this.isCorrect,
    required this.detail,
  });

  final int questionNum;
  final String topic;
  final bool isCorrect;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEE2E2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCorrect ? Icons.check_rounded : Icons.close_rounded,
              size: 15,
              color: isCorrect
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  )!.parentQuizQuestionTitle(questionNum, topic),
                  style: tt.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: tt.labelSmall?.copyWith(
                    color: isCorrect
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB91C1C),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet nhắc con ôn luyện bài học
void showReminderActionSheet(
  BuildContext context, {
  required String childName,
  String? homeworkTitle,
}) {
  final cs = Theme.of(context).colorScheme;
  final tt = Theme.of(context).textTheme;
  final sheetL10n = AppLocalizations.of(context)!;
  final homework = homeworkTitle ?? sheetL10n.parentReminderDefaultHomework;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cs.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                sheetL10n.parentReminderSheetTitle,
                style: tt.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sheetL10n.parentReminderSheetBody(childName),
            style: tt.bodyMedium?.copyWith(color: cs.slate600, height: 1.4),
          ),
          const Divider(height: 24),
          // Backend chưa có API nhắc con -> disable, không báo đã gửi
          _ReminderOption(
            icon: Icons.notifications_active_rounded,
            iconColor: const Color(0xFF2563EB),
            bgColor: const Color(0xFFEFF6FF),
            borderColor: const Color(0xFFDBEAFE),
            title: sheetL10n.parentReminderPushOption,
            subtitle: AppLocalizations.of(context)!.parentUnavailable,
            titleColor: const Color(0xFF1E3A8A),
            onTap: null,
          ),
          const SizedBox(height: 12),
          _ReminderOption(
            icon: Icons.copy_rounded,
            iconColor: const Color(0xFF475569),
            bgColor: const Color(0xFFF8FAFC),
            borderColor: const Color(0xFFE2E8F0),
            title: sheetL10n.parentReminderCopyOption,
            subtitle: sheetL10n.parentReminderCopyPreview(childName, homework),
            titleColor: const Color(0xFF0F172A),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final l10n = AppLocalizations.of(context)!;
              Navigator.of(context).pop();
              // Copy thật vào clipboard rồi mới báo thành công
              try {
                await Clipboard.setData(
                  ClipboardData(
                    text: l10n.parentReminderMessage(childName, homework),
                  ),
                );
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.parentReminderCopied),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              } catch (_) {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.parentReminderCopyFailed),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          ),
        ],
      ),
    ),
  );
}

class _ReminderOption extends StatelessWidget {
  const _ReminderOption({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final String title;
  final String subtitle;
  final Color titleColor;
  // null = action chưa khả dụng
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Container(
          padding: AppSpacing.paddingMd,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: AppRadius.borderMd,
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                padding: AppSpacing.paddingSm,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: tt.labelSmall?.copyWith(
                        color: cs.slate600,
                        fontWeight: FontWeight.w400,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

/// Bottom Sheet xin phép vắng hoặc đến muộn
class AbsenceRequestBottomSheet extends StatefulWidget {
  const AbsenceRequestBottomSheet({
    super.key,
    required this.childName,
    required this.sessionTime,
  });

  final String childName;
  final String sessionTime;

  @override
  State<AbsenceRequestBottomSheet> createState() =>
      _AbsenceRequestBottomSheetState();
}

class _AbsenceRequestBottomSheetState extends State<AbsenceRequestBottomSheet> {
  int _requestType = 0;
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cs.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.parentAbsenceSheetTitle,
                style: tt.titleSmall?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(
              context,
            )!.parentAbsenceSheetSubtitle(widget.childName, widget.sessionTime),
            style: tt.bodyMedium?.copyWith(color: cs.slate600),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Text(
                    AppLocalizations.of(context)!.parentAbsenceFullSession,
                  ),
                  selected: _requestType == 0,
                  onSelected: (val) => setState(() => _requestType = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Text(
                    AppLocalizations.of(context)!.parentAbsenceLateArrival,
                  ),
                  selected: _requestType == 1,
                  onSelected: (val) => setState(() => _requestType = 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.parentAbsenceReasonHint,
              hintStyle: tt.bodyMedium?.copyWith(color: cs.slate400),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: AppRadius.borderMd,
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            // Backend chưa có API xin phép vắng → disable, không báo đã gửi
            child: FilledButton(
              onPressed: null,
              style: FilledButton.styleFrom(
                backgroundColor: cs.slate900,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
              child: Text(
                AppLocalizations.of(context)!.parentLabelUnavailable(
                  AppLocalizations.of(context)!.parentSendNotice,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet thông tin và nhắn tin cho Giáo viên
class TeacherChatBottomSheet extends StatelessWidget {
  const TeacherChatBottomSheet({super.key, required this.teacher});

  final TeacherDetailInfo teacher;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cs.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFEFF6FF),
                child: Text(
                  teacher.fullName.isNotEmpty
                      ? teacher.fullName[0].toUpperCase()
                      : 'G',
                  style: TextStyle(
                    color: cs.blue700,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacher.displayTitleWithName,
                      style: tt.titleMedium?.copyWith(
                        color: cs.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (teacher.school != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        teacher.school!,
                        style: tt.bodySmall?.copyWith(color: cs.slate500),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const Divider(height: 24),
          Text(
            AppLocalizations.of(context)!.parentTeacherChatSheetBody,
            style: tt.bodyMedium?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            // Parent chưa có màn chat (API /conversations chỉ nối cho teacher) → disable
            child: FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: Text(
                AppLocalizations.of(context)!.parentLabelUnavailable(
                  AppLocalizations.of(context)!.parentChat,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: cs.blue600,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet đánh giá buổi học sau khi ca học đã kết thúc
class SessionFeedbackBottomSheet extends StatefulWidget {
  const SessionFeedbackBottomSheet({
    super.key,
    required this.subjectName,
    required this.instructorName,
  });

  final String subjectName;
  final String instructorName;

  @override
  State<SessionFeedbackBottomSheet> createState() =>
      _SessionFeedbackBottomSheetState();
}

class _SessionFeedbackBottomSheetState
    extends State<SessionFeedbackBottomSheet> {
  int _rating = 5;
  final _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cs.slate300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.parentFeedbackSheetTitle,
                style: tt.titleSmall?.copyWith(
                  color: cs.slate900,
                  fontWeight: FontWeight.w800,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.parentFeedbackSheetSubtitle(
              widget.subjectName,
              widget.instructorName,
            ),
            style: tt.bodyMedium?.copyWith(color: cs.slate600),
          ),
          const SizedBox(height: 16),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(5, (index) {
                final starIndex = index + 1;
                return IconButton(
                  onPressed: () => setState(() => _rating = starIndex),
                  icon: Icon(
                    starIndex <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 36,
                    color: const Color(0xFFD97706),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _feedbackController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.parentFeedbackHint,
              hintStyle: tt.bodyMedium?.copyWith(color: cs.slate400),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: AppRadius.borderMd,
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            // Backend chưa có API đánh giá buổi học → disable, không cảm ơn giả
            child: FilledButton(
              onPressed: null,
              style: FilledButton.styleFrom(
                backgroundColor: cs.slate900,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
              child: Text(
                AppLocalizations.of(context)!.parentLabelUnavailable(
                  AppLocalizations.of(context)!.parentSendReview,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet chia sẻ thông tin ca học
void showShareSessionSheet(
  BuildContext context, {
  required String childName,
  required String subjectName,
  required String timeRangeText,
  required DateTime startTime,
  required String? roomOrPlatform,
  required String instructorName,
}) {
  final l10n = AppLocalizations.of(context)!;
  final tt = Theme.of(context).textTheme;
  final summary = l10n.parentSessionShareSummary(
    childName,
    subjectName,
    timeRangeText,
    _formatDateFull(startTime, l10n.localeName),
    roomOrPlatform ?? l10n.parentOnline,
    instructorName,
  );

  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.parentShareSessionTitle,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Container(
            padding: AppSpacing.paddingMd,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(summary, style: tt.bodyMedium?.copyWith(height: 1.4)),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(sheetContext).pop();
                // Copy thật vào clipboard rồi mới báo thành công
                try {
                  await Clipboard.setData(ClipboardData(text: summary));
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.parentSummaryCopied),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (_) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.parentSummaryCopyFailed),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.parentCopySummary),
            ),
          ),
        ],
      ),
    ),
  );
}

// Thứ theo locale hiện tại (vi vẫn ra "Thứ Hai, 27/11/2026")
String _formatDateFull(DateTime date, String locale) =>
    DateFormat('EEEE, dd/MM/yyyy', locale).format(date);
