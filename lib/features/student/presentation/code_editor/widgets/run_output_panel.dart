import 'package:flutter/material.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

enum RunPanelMode { samples, custom }

/// Panel kết quả chạy dưới editor: kéo đổi cao, thu gọn, đóng.
class RunOutputPanel extends StatelessWidget {
  const RunOutputPanel({
    super.key,
    required this.mode,
    required this.expanded,
    required this.height,
    required this.running,
    required this.outputs,
    required this.customOutput,
    required this.failure,
    required this.customInput,
    required this.onToggle,
    required this.onClose,
    required this.onResize,
    required this.onRunCustom,
  });

  final RunPanelMode mode;
  final bool expanded;
  final double height;
  final bool running;
  final List<CodeRunOutput> outputs;
  final CodeRunOutput? customOutput;
  final Failure? failure;
  final TextEditingController customInput;
  final VoidCallback onToggle;
  final VoidCallback onClose;
  final ValueChanged<double> onResize;
  final VoidCallback onRunCustom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final compile = outputs
        .where((o) => o.verdict == CodeVerdict.compilationError)
        .firstOrNull;
    final passed = outputs.where((o) => o.verdict == CodeVerdict.accepted);
    final (title, titleColor) = switch (mode) {
      RunPanelMode.custom => (l10n.studentCodeCustomInput, null),
      _ when running => (l10n.studentCodeRunning, null),
      _ when compile != null => (l10n.studentCodeCompileError, cs.error),
      _ when outputs.isNotEmpty => (
        l10n.studentCodeSampleSummary(passed.length, outputs.length),
        null,
      ),
      _ => (l10n.studentCodeRunSamples, null),
    };

    return DecoratedBox(
      key: const Key('code_output_panel'),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header kéo được để đổi chiều cao
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: (d) => onResize(-d.delta.dy),
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: expanded
                        ? l10n.studentCodeOutputCollapse
                        : l10n.studentCodeOutputExpand,
                    onPressed: onToggle,
                    icon: Icon(
                      expanded
                          ? Icons.expand_more_rounded
                          : Icons.expand_less_rounded,
                    ),
                  ),
                  IconButton(
                    key: const Key('code_output_close'),
                    tooltip: l10n.studentCodeOutputClose,
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          ),
          if (running) const LinearProgressIndicator(minHeight: 2),
          if (expanded)
            SizedBox(
              height: height,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                children: [
                  if (failure != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        l10n.codeError(failure!),
                        key: const Key('code_run_error'),
                        style: tt.bodyMedium?.copyWith(color: cs.error),
                      ),
                    ),
                  if (mode == RunPanelMode.custom)
                    ..._custom(context, l10n)
                  else if (!running)
                    ..._samples(context, l10n, compile),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _samples(
    BuildContext context,
    AppLocalizations l10n,
    CodeRunOutput? compile,
  ) {
    if (compile != null) {
      return [CodeMonoBlock(compile.error ?? compile.output, error: true)];
    }
    if (outputs.isEmpty) return const [];
    final tt = Theme.of(context).textTheme;
    // Hiện chi tiết mẫu sai đầu tiên, không có thì mẫu đầu
    final focus = outputs.firstWhere(
      (o) => o.verdict != CodeVerdict.accepted,
      orElse: () => outputs.first,
    );
    return [
      Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          for (final (i, o) in outputs.indexed)
            Text(
              '${l10n.studentCodeSampleLabel(i + 1)} · '
              '${l10n.codeTestStatus(o.verdict)}',
              style: tt.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: codeVerdictColor(context, o.verdict),
              ),
            ),
        ],
      ),
      AppSpacing.vGap8,
      ..._detail(context, l10n, focus),
    ];
  }

  List<Widget> _detail(
    BuildContext context,
    AppLocalizations l10n,
    CodeRunOutput o,
  ) {
    final tt = Theme.of(context).textTheme;
    return [
      Text(
        [
          '${l10n.studentCodeTime} ${l10n.studentCodeMs(o.timeMs)}',
          if (o.memoryKb > 0) _memory(l10n, o.memoryKb),
        ].join(' · '),
        style: tt.bodySmall,
      ),
      AppSpacing.vGap8,
      if (o.input != null) ...[
        CodeLabel(l10n.studentCodeInput),
        CodeMonoBlock(o.input!),
      ],
      if (o.expected != null) ...[
        CodeLabel(l10n.studentCodeExpected),
        CodeMonoBlock(o.expected!),
      ],
      CodeLabel(
        o.expected != null ? l10n.studentCodeActual : l10n.studentCodeOutput,
      ),
      CodeMonoBlock(
        o.output.isEmpty ? l10n.studentCodeOutputEmpty : o.output,
        error: o.expected != null && o.verdict != CodeVerdict.accepted,
      ),
      if (o.error != null) CodeMonoBlock(o.error!, error: true),
    ];
  }

  List<Widget> _custom(BuildContext context, AppLocalizations l10n) {
    final cs = Theme.of(context).colorScheme;
    return [
      TextField(
        key: const Key('code_custom_input'),
        controller: customInput,
        minLines: 2,
        maxLines: 5,
        autocorrect: false,
        enableSuggestions: false,
        style: codeTextStyle(context, size: 0, color: cs.onSurface),
        decoration: InputDecoration(
          hintText: l10n.studentCodeCustomInputHint,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
      AppSpacing.vGap8,
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: ValueListenableBuilder(
          valueListenable: customInput,
          builder: (context, value, _) => AppButton(
            key: const Key('code_run_custom'),
            label: l10n.studentCodeRunCustom,
            icon: Icons.play_arrow_rounded,
            expand: false,
            loading: running,
            onPressed: running || value.text.trim().isEmpty
                ? null
                : onRunCustom,
          ),
        ),
      ),
      if (customOutput != null && !running) ...[
        AppSpacing.vGap8,
        if (customOutput!.verdict == CodeVerdict.compilationError)
          CodeMonoBlock(customOutput!.error ?? '', error: true)
        else
          ..._detail(context, l10n, customOutput!),
      ],
    ];
  }

  static String _memory(AppLocalizations l10n, int kb) {
    final mb = (kb / 1024).toStringAsFixed(1);
    return '${l10n.studentCodeMemory} $mb MB';
  }
}
