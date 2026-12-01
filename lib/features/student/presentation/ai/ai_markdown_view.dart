import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:study/features/student/presentation/ai/ai_markdown_parser.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const _monoFont = 'monospace';
const _monoFallback = ['Menlo', 'Roboto Mono', 'Courier New', 'Courier'];

/// Render câu trả lời AI dạng markdown tối giản.
class AiMarkdownView extends StatelessWidget {
  const AiMarkdownView({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final blocks = parseAiMarkdown(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _block(context, blocks[i]),
        ],
      ],
    );
  }

  Widget _block(BuildContext context, AiBlock block) {
    final tt = Theme.of(context).textTheme;
    return switch (block) {
      AiParagraph(:final spans) => _InlineText(
        spans: spans,
        style: tt.bodyMedium,
      ),
      AiHeading(:final level, :final spans) => Semantics(
        header: true,
        child: _InlineText(
          spans: spans,
          style: (level <= 2 ? tt.titleMedium : tt.titleSmall)?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      AiListBlock() => _ListView(block: block),
      AiCodeBlock() => AiCodeBlockView(block: block),
    };
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.block});

  final AiListBlock block;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < block.items.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 4, end: 8),
                  child: Text(
                    block.ordered ? '${block.start + i}.' : '•',
                    style: style,
                  ),
                ),
                Expanded(
                  child: _InlineText(spans: block.items[i], style: style),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Text.rich có link; recognizer phải dispose nên dùng StatefulWidget.
class _InlineText extends StatefulWidget {
  const _InlineText({required this.spans, this.style});

  final List<AiSpan> spans;
  final TextStyle? style;

  @override
  State<_InlineText> createState() => _InlineTextState();
}

class _InlineTextState extends State<_InlineText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void didUpdateWidget(covariant _InlineText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _disposeRecognizers();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  Future<void> _open(Uri uri) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failedText = AppLocalizations.of(context)!.studentAiOpenLinkFailed;
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger?.showSnackBar(SnackBar(content: Text(failedText)));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Recognizer mới mỗi lần build; cái cũ đã dispose ở didUpdateWidget
    _disposeRecognizers();
    final cs = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        style: widget.style,
        children: [for (final span in widget.spans) _span(span, cs)],
      ),
    );
  }

  InlineSpan _span(AiSpan span, ColorScheme cs) {
    if (span.code) {
      return TextSpan(
        text: span.text,
        style: TextStyle(
          fontFamily: _monoFont,
          fontFamilyFallback: _monoFallback,
          backgroundColor: cs.surfaceContainerHighest,
        ),
      );
    }
    final url = span.url;
    if (url != null) {
      final recognizer = TapGestureRecognizer()..onTap = () => _open(url);
      _recognizers.add(recognizer);
      return TextSpan(
        text: span.text,
        recognizer: recognizer,
        style: TextStyle(
          color: cs.primary,
          decoration: TextDecoration.underline,
          fontWeight: span.bold ? FontWeight.w700 : null,
        ),
      );
    }
    return TextSpan(
      text: span.text,
      style: span.bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
    );
  }
}

/// Code block: font mono, cuộn ngang, nút copy.
class AiCodeBlockView extends StatelessWidget {
  const AiCodeBlockView({super.key, required this.block});

  final AiCodeBlock block;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    block.language ?? l10n.studentAiCode,
                    style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: const ValueKey('ai-copy-code'),
                  tooltip: l10n.studentAiCopyCode,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    await Clipboard.setData(ClipboardData(text: block.code));
                    messenger?.showSnackBar(
                      SnackBar(content: Text(l10n.studentAiCopied)),
                    );
                  },
                ),
              ],
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Text(
              block.code,
              softWrap: false,
              style: tt.bodySmall?.copyWith(
                fontFamily: _monoFont,
                fontFamilyFallback: _monoFallback,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
