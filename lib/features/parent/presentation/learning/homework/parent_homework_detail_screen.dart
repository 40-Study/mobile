import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/homework/homework_l10n.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Chi tiết bài tập của con (chỉ xem): đầu màn, hạn/nộp bài, điểm + lời phê,
/// đề bài; đáy "Nhắc con" (sao chép lời nhắn) + "Nhắn giáo viên".
class ParentHomeworkDetailScreen extends StatefulWidget {
  const ParentHomeworkDetailScreen({
    super.key,
    required this.homeworkId,
    this.childId,
    this.initialItem,
    this.repository,
  });

  final String homeworkId;
  final String? childId;
  // Giữ để tương thích call site; detail luôn lấy từ /assignments/:id
  final ParentHomeworkItem? initialItem;
  final ParentLearningRepository? repository;

  @override
  State<ParentHomeworkDetailScreen> createState() =>
      _ParentHomeworkDetailScreenState();
}

class _ParentHomeworkDetailScreenState
    extends State<ParentHomeworkDetailScreen> {
  late final ParentLearningRepository _repo;
  bool _isLoading = true;
  Object? _error;
  ParentHomeworkDetailModel? _detail;

  @override
  void initState() {
    super.initState();
    _repo =
        widget.repository ??
        (diContainer.isRegistered<ParentLearningRepository>()
            ? diContainer<ParentLearningRepository>()
            : ParentLearningRepositoryImpl(
                apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                    ? diContainer<ParentHomeApiClient>()
                    : null,
              ));
    _load();
  }

  // Luôn gọi /assignments/:id để có đề, điểm, nhận xét, GV; 404 => null
  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final detail = await _repo.getHomeworkDetail(
        widget.homeworkId,
        childId: widget.childId,
      );
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  // Sao chép lời nhắn để phụ huynh dán vào Zalo/SMS
  Future<void> _copyReminder(ParentHomeworkDetailModel detail) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final childName =
        context
            .read<ParentChildScopeCubit?>()
            ?.state
            .childById(widget.childId)
            ?.name ??
        l10n.parentChildDefaultName;
    final text = l10n.parentReminderMessage(
      childName,
      l10n.parentHomeworkTitleOf(detail.title),
    );
    try {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.parentReminderCopied)),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.parentReminderCopyFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parentHomeworkDetailTitle)),
      body: _buildBody(context, l10n),
      bottomNavigationBar: detail == null || detail.isPreview
          ? null
          : _Footer(
              done:
                  detail.score != null ||
                  detail.status == ParentHomeworkStatus.completed ||
                  detail.status == ParentHomeworkStatus.graded,
              onRemind: () => _copyReminder(detail),
              onMessage: () => openParentTeacherContacts(context),
            ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_error case final error?) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        isError: true,
        title: parentApiErrorMessage(
          l10n,
          error,
          fallback: l10n.parentHomeworkDetailLoadFailed,
        ),
        actionLabel: l10n.tryAgainButton,
        onAction: _load,
      );
    }
    final detail = _detail;
    if (detail == null) {
      return AppStateView(
        icon: Icons.assignment_outlined,
        title: l10n.parentHomeworkDetailNotFound,
      );
    }
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final subject = [?detail.subjectName, ?detail.teacherName].join(' · ');
    final submittedAt = l10n.parentHomeworkDetailSubmittedAt(detail);
    final testCases = l10n.parentHomeworkDetailTestCases(detail);
    final count = detail.submissionCount;
    final submission = [
      if (count != null)
        l10n.parentHomeworkSubmissionCount(count)
      else if (!detail.hasSubmission)
        l10n.parentHomeworkNoSubmission,
      ?submittedAt,
      ?testCases,
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subject.isNotEmpty)
                Text(
                  subject,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.parentHomeworkTitleOf(detail.title),
                style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              LearningStatusText(
                label: l10n.parentHomeworkDetailStatus(detail),
                tone: _tone(detail.status),
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 0.5),
        _KeyValue(
          label: l10n.parentLearnDueLabel,
          value: [
            l10n.parentHomeworkDetailDueDate(detail),
            l10n.parentHomeworkDetailTime(detail),
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
        if (submission.isNotEmpty)
          _KeyValue(
            label: l10n.parentLearnSubmissionLabel,
            value: submission.join('\n'),
          ),
        if (detail.score != null) _GradeRow(detail: detail),
        LearningSectionHeader(title: l10n.parentLearnSectionRequirements),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Text(
            detail.description ?? l10n.parentHomeworkNoRequirements,
            style: tt.bodyMedium?.copyWith(
              color: detail.description == null ? cs.onSurfaceVariant : null,
              height: 1.5,
            ),
          ),
        ),
        for (final file in detail.attachments) _FileLine(name: file),
        if (detail.submittedFiles.isNotEmpty ||
            detail.studentSubmissionNote != null) ...[
          LearningSectionHeader(title: l10n.parentLearnSectionChildWork),
          if (detail.studentSubmissionNote != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                detail.studentSubmissionNote!,
                style: tt.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          for (final file in detail.submittedFiles) _FileLine(name: file),
        ],
      ],
    );
  }

  static LearningTone _tone(ParentHomeworkStatus status) => switch (status) {
    // Đỏ chỉ quá hạn; sắp hạn cam
    ParentHomeworkStatus.overdue => LearningTone.error,
    ParentHomeworkStatus.urgent => LearningTone.warning,
    ParentHomeworkStatus.completed ||
    ParentHomeworkStatus.graded => LearningTone.success,
    ParentHomeworkStatus.inProgress ||
    ParentHomeworkStatus.submitted => LearningTone.info,
    ParentHomeworkStatus.notStarted => LearningTone.neutral,
  };
}

/// Cặp nhãn – giá trị trên 1 dòng.
class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: tt.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: tt.bodyMedium)),
        ],
      ),
    );
  }
}

/// Điểm to + lời phê như tin nhắn của giáo viên.
class _GradeRow extends StatelessWidget {
  const _GradeRow({required this.detail});

  final ParentHomeworkDetailModel detail;

  static String _format(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final score = detail.score!;
    final ratio = detail.maxScore > 0 ? score / detail.maxScore : 0.0;
    final color = learningToneColor(
      context,
      ratio >= 0.8
          ? LearningTone.success
          : ratio >= 0.5
          ? LearningTone.warning
          : LearningTone.error,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.teacherName ?? l10n.parentHomeworkGradedResult,
                  style: tt.titleSmall,
                ),
                if (detail.teacherFeedback != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    detail.teacherFeedback!,
                    style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _format(score),
                  style: tt.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: ' / ${_format(detail.maxScore)}',
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FileLine extends StatelessWidget {
  const _FileLine({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        0,
      ),
      child: Row(
        children: [
          Icon(Icons.attach_file_rounded, size: 18, color: cs.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.done,
    required this.onRemind,
    required this.onMessage,
  });

  /// Bài đã xong → chỉ còn "Nhắn giáo viên".
  final bool done;
  final VoidCallback onRemind;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            if (!done) ...[
              Expanded(
                child: AppButton(
                  key: const Key('parent_homework_remind'),
                  label: l10n.parentLearnRemindChild,
                  variant: AppButtonVariant.secondary,
                  onPressed: onRemind,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: AppButton(
                key: const Key('parent_homework_message_teacher'),
                label: l10n.parentP5MessageTeacher,
                variant: done
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                onPressed: onMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
