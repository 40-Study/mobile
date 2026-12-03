import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/article_html.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Xem trước thân bài HTML bằng widget (tập con thẻ của trình soạn).
class TeacherArticlePreview extends StatelessWidget {
  const TeacherArticlePreview({super.key, required this.body, this.title});
  final String body;
  final String? title;

  TextSpan _span(BuildContext context, TeacherArticleSpan s, TextStyle? base) {
    final cs = Theme.of(context).colorScheme;
    return TextSpan(
      text: s.text,
      style: base?.copyWith(
        fontWeight: s.bold ? FontWeight.w800 : null,
        fontStyle: s.italic ? FontStyle.italic : null,
        fontFamily: s.code ? 'monospace' : null,
        color: s.link != null ? cs.primary : null,
        decoration: s.link != null ? TextDecoration.underline : null,
      ),
    );
  }

  Widget _block(BuildContext context, TeacherArticleBlock b) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    Text rich(TextStyle? style) => Text.rich(
      TextSpan(children: [for (final s in b.spans) _span(context, s, style)]),
    );
    switch (b.kind) {
      case TeacherArticleBlockKind.heading:
        return rich(
          (b.level <= 2 ? tt.titleLarge : tt.titleMedium)?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        );
      case TeacherArticleBlockKind.bullet || TeacherArticleBlockKind.numbered:
        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: b.kind == TeacherArticleBlockKind.bullet
                ? (b.level - 1).clamp(0, 4) * AppSpacing.lg
                : 0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: AppSpacing.xl,
                child: Text(
                  b.kind == TeacherArticleBlockKind.bullet
                      ? '•'
                      : '${b.level}.',
                  style: tt.bodyLarge,
                ),
              ),
              Expanded(child: rich(tt.bodyLarge)),
            ],
          ),
        );
      case TeacherArticleBlockKind.code:
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: AppRadius.borderMd,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              b.text,
              style: tt.bodyMedium?.copyWith(fontFamily: 'monospace'),
            ),
          ),
        );
      case TeacherArticleBlockKind.image:
        final uri = Uri.tryParse(b.text);
        final ok =
            uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
        final fallback = Text(
          AppLocalizations.of(context)!.teacherArticleImageFailed,
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        );
        if (!ok) return fallback;
        return ClipRRect(
          borderRadius: AppRadius.borderMd,
          child: Image.network(
            b.text,
            cacheWidth: 1080,
            fit: BoxFit.fitWidth,
            semanticLabel: AppLocalizations.of(context)!.teacherArticleImage,
            errorBuilder: (_, _, _) => fallback,
          ),
        );
      case TeacherArticleBlockKind.paragraph:
        return rich(tt.bodyLarge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocks = teacherParseArticle(body);
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null && title!.trim().isNotEmpty) ...[
          Text(
            title!.trim(),
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (blocks.isEmpty)
          Text(
            AppLocalizations.of(context)!.teacherArticleEmpty,
            style: tt.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        for (final b in blocks)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _block(context, b),
          ),
      ],
    );
  }
}
