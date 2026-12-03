import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Xem lại code một lần nộp (chỉ đọc). "Mở trong editor" pop trả về [result].
class SubmissionCodeScreen extends StatefulWidget {
  const SubmissionCodeScreen({
    super.key,
    required this.result,
    this.repository,
    this.assignmentId,
  });

  final CodeJudgeResult result;
  final CodeSubmissionRepository? repository;
  final String? assignmentId;

  @override
  State<SubmissionCodeScreen> createState() => _SubmissionCodeScreenState();
}

class _SubmissionCodeScreenState extends State<SubmissionCodeScreen> {
  late final _controller = TextEditingController(
    text: widget.result.code ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final r = widget.result;
    final at = r.createdAt;
    final graded = r.verdict.isFinal && r.total > 0;
    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(
        title: Text(
          at == null
              ? l10n.studentCodeHistoryTitle
              : l10n.studentCodeHistoryItemTitle(formatCodeDateTime(at)),
        ),
        actions: [
          IconButton(
            key: const Key('submission_copy'),
            tooltip: l10n.studentCodeCopy,
            icon: const Icon(Icons.copy_rounded),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: r.code ?? ''));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.studentCodeCopied)));
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.codeVerdict(r.verdict),
                  style: tt.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: codeVerdictColor(context, r.verdict),
                  ),
                ),
                Text(
                  [
                    codeLanguageLabel(r.language),
                    if (graded) l10n.studentCodePoints(r.score),
                  ].join(' · '),
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Expanded(
            child: CodeEditorField(controller: _controller, readOnly: true),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  key: const Key('submission_view_result'),
                  label: l10n.studentCodeViewResult,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => openSubmissionResult(
                    context,
                    result: r,
                    repository: widget.repository,
                    showEdit: false,
                  ),
                ),
              ),
              AppSpacing.hGap8,
              Expanded(
                child: AppButton(
                  key: const Key('submission_open_editor'),
                  label: l10n.studentCodeOpenInEditor,
                  onPressed: r.code == null
                      ? null
                      : () => Navigator.of(context).pop(r),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
