import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/ai/ai_errors.dart';
import 'package:study/features/student/data/ai/code_hint_repository.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_view.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_hint_cubit.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sheet gợi ý code: hỏi mức 1 ngay khi mở, "Gợi ý kỹ hơn" lên mức sau.
Future<void> showCodeHintSheet(
  BuildContext context, {
  required CodeHintRepository repository,
  required CodeHintRequest request,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => BlocProvider(
    create: (_) => CodeHintCubit(repository, request)..start(),
    child: const CodeHintSheet(),
  ),
);

class CodeHintSheet extends StatelessWidget {
  const CodeHintSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;
    return BlocBuilder<CodeHintCubit, CodeHintState>(
      builder: (context, state) {
        final cubit = context.read<CodeHintCubit>();
        final rateLimited =
            state.failure != null &&
            aiErrorKindOf(state.failure!) == AiErrorKind.rateLimited;
        final canRetry =
            !state.loading &&
            !rateLimited &&
            (state.failure != null || state.problem == CodeHintProblem.busy);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.studentCodeHintTitle,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (state.category case final category?) ...[
                    AppSpacing.vGap4,
                    Text.rich(
                      key: const Key('code_hint_category'),
                      TextSpan(
                        text: l10n.studentCodeHintLastSubmission,
                        children: [
                          TextSpan(
                            text: _categoryLabel(l10n, category),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                  AppSpacing.vGap12,
                  SegmentedButton<int>(
                    key: const Key('code_hint_levels'),
                    showSelectedIcon: false,
                    segments: [
                      for (var i = 1; i <= CodeHintRequest.maxLevel; i++)
                        ButtonSegment(
                          value: i,
                          label: Text(
                            _levelLabel(l10n, i),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    selected: {state.level},
                    onSelectionChanged: state.loading
                        ? null
                        : (s) => cubit.select(s.first),
                  ),
                  AppSpacing.vGap16,
                  Flexible(
                    child: SingleChildScrollView(
                      child: _Body(state: state, rateLimited: rateLimited),
                    ),
                  ),
                  AppSpacing.vGap16,
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          key: const Key('code_hint_close'),
                          label: l10n.studentCodeHintClose,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                      if (state.canGoDeeper || canRetry) ...[
                        AppSpacing.hGap12,
                        Expanded(
                          child: state.canGoDeeper
                              ? AppButton(
                                  key: const Key('code_hint_deeper'),
                                  label: l10n.studentCodeHintMore,
                                  onPressed: cubit.deeper,
                                )
                              : AppButton(
                                  key: const Key('code_hint_retry'),
                                  label: l10n.tryAgainButton,
                                  onPressed: cubit.retry,
                                ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.rateLimited});

  final CodeHintState state;
  final bool rateLimited;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    if (state.loading) {
      return Semantics(
        liveRegion: true,
        child: Row(
          key: const Key('code_hint_loading'),
          children: [
            const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            AppSpacing.hGap12,
            Expanded(
              child: Text(
                l10n.studentCodeHintThinking,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }
    if (rateLimited) {
      return _Note(
        icon: Icons.schedule_rounded,
        title: l10n.studentCodeHintRateLimitedTitle,
        message: l10n.studentCodeHintRateLimitedMessage,
      );
    }
    final failure = state.failure;
    if (failure != null) {
      return _Note(
        icon: Icons.error_outline_rounded,
        title: l10n.studentCodeHintFailedTitle,
        message: l10n.codeError(failure),
      );
    }
    switch (state.problem) {
      case CodeHintProblem.busy:
        return _Note(
          icon: Icons.hourglass_empty_rounded,
          title: l10n.studentCodeHintBusyTitle,
          message: l10n.studentCodeHintBusyMessage,
        );
      case CodeHintProblem.emptyCode:
        return _Note(
          icon: Icons.edit_note_rounded,
          title: l10n.studentCodeHintFailedTitle,
          message: l10n.studentCodeHintEmptyCode,
        );
      case CodeHintProblem.tooLong:
        return _Note(
          icon: Icons.edit_note_rounded,
          title: l10n.studentCodeHintFailedTitle,
          message: l10n.studentCodeHintTooLong,
        );
      case null:
        break;
    }
    final hint = state.hint;
    if (hint == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: KeyedSubtree(
        key: const Key('code_hint_text'),
        child: AiMarkdownView(text: hint),
      ),
    );
  }
}

/// Dòng thông báo phẳng: icon cam + tiêu đề + câu giải thích.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.tokens.warningText),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                AppSpacing.vGap4,
                Text(
                  message,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _levelLabel(AppLocalizations l10n, int level) => switch (level) {
  1 => l10n.studentCodeHintLevelLight,
  2 => l10n.studentCodeHintLevelSpecific,
  _ => l10n.studentCodeHintLevelClose,
};

String _categoryLabel(AppLocalizations l10n, CodeHintCategory c) => switch (c) {
  CodeHintCategory.syntax => l10n.studentCodeHintCategorySyntax,
  CodeHintCategory.runtime => l10n.studentCodeHintCategoryRuntime,
  CodeHintCategory.timeLimit => l10n.studentCodeHintCategoryTimeLimit,
  CodeHintCategory.memoryLimit => l10n.studentCodeHintCategoryMemoryLimit,
  CodeHintCategory.wrongAnswer => l10n.studentCodeHintCategoryWrongAnswer,
};
