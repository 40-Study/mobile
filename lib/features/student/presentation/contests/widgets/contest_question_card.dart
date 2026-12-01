import 'package:flutter/material.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'contest_format.dart';

/// Một câu hỏi khi làm bài; chỉ đọc field không chứa đáp án.
class ContestQuestionCard extends StatefulWidget {
  const ContestQuestionCard({
    super.key,
    required this.index,
    required this.question,
    required this.draft,
    required this.enabled,
    required this.onToggle,
    required this.onText,
  });

  final int index;
  final ContestQuestion question;
  final ContestAnswerDraft? draft;
  final bool enabled;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onText;

  @override
  State<ContestQuestionCard> createState() => _ContestQuestionCardState();
}

class _ContestQuestionCardState extends State<ContestQuestionCard> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.draft?.text ?? '',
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
    final q = widget.question;
    final selected = widget.draft?.selected ?? const <String>[];
    final image = q.imageUrl;
    return Card(
      key: Key('contest_question_${q.id}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: AppSpacing.paddingLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.studentContestQuestionLabel(widget.index + 1)}'
                    ' · ${_hint(l10n, q.type)}',
                    style: tt.labelLarge?.copyWith(color: cs.primary),
                  ),
                ),
                if (q.points != null)
                  Text(
                    l10n.studentContestPoints(
                      ContestFormat.number(l10n, q.points!),
                    ),
                    style: tt.labelSmall,
                  ),
              ],
            ),
            AppSpacing.vGap8,
            Text(q.text, style: tt.bodyLarge),
            // Chỉ load ảnh https
            if (image != null && image.startsWith('https://')) ...[
              AppSpacing.vGap8,
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: Image.network(
                  image,
                  height: 200,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ],
            AppSpacing.vGap8,
            switch (q.type) {
              ContestQuestionType.fillBlank => TextField(
                key: Key('contest_text_${q.id}'),
                controller: _controller,
                enabled: widget.enabled,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: l10n.studentContestAnswerPlaceholder,
                  border: const OutlineInputBorder(),
                ),
                onChanged: widget.onText,
              ),
              ContestQuestionType.unsupported => const SizedBox.shrink(),
              _ => Column(
                children: [
                  for (final o in q.options)
                    _OptionTile(
                      key: Key('contest_option_${o.id}'),
                      text: o.text,
                      multi: q.type == ContestQuestionType.multipleChoice,
                      checked: selected.contains(o.id),
                      onTap: widget.enabled
                          ? () => widget.onToggle(o.id)
                          : null,
                    ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }

  static String _hint(AppLocalizations l10n, ContestQuestionType type) =>
      switch (type) {
        ContestQuestionType.singleChoice => l10n.studentContestHintSingle,
        ContestQuestionType.multipleChoice => l10n.studentContestHintMultiple,
        ContestQuestionType.trueFalse => l10n.studentContestHintTrueFalse,
        ContestQuestionType.fillBlank => l10n.studentContestHintFill,
        ContestQuestionType.unsupported => l10n.studentContestHintUnsupported,
      };
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    super.key,
    required this.text,
    required this.multi,
    required this.checked,
    required this.onTap,
  });

  final String text;
  final bool multi;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = multi
        ? (checked ? Icons.check_box : Icons.check_box_outline_blank)
        : (checked ? Icons.radio_button_checked : Icons.radio_button_unchecked);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: checked ? cs.primaryContainer : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onTap,
          child: Semantics(
            checked: checked,
            child: Padding(
              padding: AppSpacing.paddingMd,
              child: Row(
                children: [
                  Icon(icon, color: checked ? cs.primary : cs.onSurfaceVariant),
                  AppSpacing.hGap12,
                  Expanded(child: Text(text)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
