import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Màu nền tối của editor (dark mode giữ nền tối nhất của theme).
({Color bg, Color fg, Color muted, Color cursor}) codeEditorColors(
  BuildContext context,
) {
  final cs = Theme.of(context).colorScheme;
  final dark = Theme.of(context).brightness == Brightness.dark;
  final bg = dark ? cs.surfaceContainerLowest : cs.inverseSurface;
  final fg = dark ? cs.onSurface : cs.onInverseSurface;
  return (
    bg: bg,
    fg: fg,
    muted: fg.withValues(alpha: 0.5),
    cursor: dark ? cs.primary : cs.inversePrimary,
  );
}

/// Style monospace theo cỡ chữ chọn được (0 nhỏ, 1 vừa, 2 lớn).
TextStyle codeTextStyle(BuildContext context, {int size = 1, Color? color}) {
  final tt = Theme.of(context).textTheme;
  final base = switch (size) {
    0 => tt.bodySmall,
    2 => tt.bodyLarge,
    _ => tt.bodyMedium,
  };
  return (base ?? const TextStyle()).copyWith(
    fontFamily: 'monospace',
    fontFamilyFallback: const ['Menlo', 'Courier'],
    height: 1.5,
    color: color,
  );
}

/// Editor có cột số dòng; không wrap dòng (cuộn ngang) để số dòng luôn khớp.
class CodeEditorField extends StatelessWidget {
  const CodeEditorField({
    super.key,
    required this.controller,
    this.focusNode,
    this.readOnly = false,
    this.fontSize = 1,
    this.errorLine,
    this.scrollController,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool readOnly;
  final int fontSize;

  /// Dòng lỗi biên dịch (1-based) tô đỏ ở cột số.
  final int? errorLine;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final colors = codeEditorColors(context);
    final cs = Theme.of(context).colorScheme;
    final style = codeTextStyle(context, size: fontSize, color: colors.fg);
    final strut = StrutStyle.fromTextStyle(style, forceStrutHeight: true);
    final scaler = MediaQuery.textScalerOf(context);
    final charWidth = (TextPainter(
      text: TextSpan(text: 'M', style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout()).width;

    return ColoredBox(
      color: colors.bg,
      child: LayoutBuilder(
        builder: (context, constraints) => ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) {
            final lines = value.text.split('\n');
            final longest = lines.fold(0, (m, l) => math.max(m, l.length));
            final gutterChars = math.max(2, '${lines.length}'.length);
            final gutterWidth = charWidth * gutterChars + AppSpacing.md * 2;
            final available = math.max(
              0.0,
              constraints.maxWidth - gutterWidth - AppSpacing.md,
            );
            final width = math.max(
              available,
              charWidth * (longest + 2) + AppSpacing.md,
            );
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cột số dòng; đọc màn hình bỏ qua
                  ExcludeSemantics(
                    child: SizedBox(
                      width: gutterWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (var i = 1; i <= lines.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.md,
                              ),
                              child: Text(
                                '$i',
                                strutStyle: strut,
                                style: style.copyWith(
                                  color: i == errorLine
                                      ? cs.error
                                      : colors.muted,
                                  fontWeight: i == errorLine
                                      ? FontWeight.w800
                                      : null,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: AppSpacing.md),
                      child: SizedBox(
                        width: width,
                        child: TextField(
                          key: const Key('code_editor_field'),
                          controller: controller,
                          focusNode: focusNode,
                          readOnly: readOnly,
                          maxLines: null,
                          keyboardType: TextInputType.multiline,
                          autocorrect: false,
                          enableSuggestions: false,
                          smartQuotesType: SmartQuotesType.disabled,
                          smartDashesType: SmartDashesType.disabled,
                          textCapitalization: TextCapitalization.none,
                          style: style,
                          strutStyle: strut,
                          cursorColor: colors.cursor,
                          scrollPhysics: const NeverScrollableScrollPhysics(),
                          decoration: const InputDecoration.collapsed(
                            hintText: null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Ký tự chèn nhanh; Tab = 4 dấu cách.
const codeQuickKeys = [
  'Tab', '{', '}', '(', ')', '[', ']', ':', ';', '"', "'", '<', '>', '=', //
  '+', '#',
];

/// Chèn [key] vào vị trí con trỏ.
void insertCodeKey(TextEditingController c, String key) {
  final text = key == 'Tab' ? '    ' : key;
  final sel = c.selection;
  final value = c.text;
  final start = sel.isValid ? sel.start : value.length;
  final end = sel.isValid ? sel.end : value.length;
  c.value = TextEditingValue(
    text: value.replaceRange(start, end, text),
    selection: TextSelection.collapsed(offset: start + text.length),
  );
}

class CodeQuickKeysBar extends StatelessWidget {
  const CodeQuickKeysBar({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final style = codeTextStyle(context, color: cs.onSurface);
    return Semantics(
      container: true,
      label: l10n.studentCodeQuickKeys,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: cs.surfaceContainerHigh,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        child: SizedBox(
          height: 48,
          child: ListView(
            key: const Key('code_quick_keys'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            children: [
              for (final k in codeQuickKeys)
                Semantics(
                  button: true,
                  label: l10n.studentCodeInsertKey(k),
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => onKey(k),
                    // Không lấy focus để bàn phím không đóng
                    canRequestFocus: false,
                    borderRadius: AppRadius.borderSm,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 44),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          child: Text(k, style: style),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khối chữ monospace (input/output/compile output).
class CodeMonoBlock extends StatelessWidget {
  const CodeMonoBlock(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.sm),
      padding: AppSpacing.paddingSm,
      decoration: BoxDecoration(
        color: error
            ? cs.errorContainer.withValues(alpha: 0.5)
            : cs.surfaceContainerHighest,
        borderRadius: AppRadius.borderSm,
      ),
      child: SelectableText(
        text,
        style: codeTextStyle(
          context,
          size: 0,
          color: error ? cs.onErrorContainer : cs.onSurface,
        ),
      ),
    );
  }
}

/// Nhãn nhỏ phía trên khối mono.
class CodeLabel extends StatelessWidget {
  const CodeLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Một số in đậm + nhãn nhỏ (số liệu inline, không thẻ).
class CodeInlineStat extends StatelessWidget {
  const CodeInlineStat({
    super.key,
    required this.value,
    required this.label,
    this.unit,
    this.color,
    this.big = false,
  });

  final String value;
  final String label;
  final String? unit;
  final Color? color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              text: value,
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
            style: (big ? tt.headlineMedium : tt.titleLarge)?.copyWith(
              fontWeight: FontWeight.w900,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Sheet xác nhận 2 nút (rời editor / kết thúc thi). Trả true khi xác nhận.
Future<bool> showCodeConfirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  bool danger = false,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final tt = Theme.of(sheet).textTheme;
      final cs = Theme.of(sheet).colorScheme;
      return SafeArea(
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
              Icon(icon, size: 32, color: context.tokens.warningText),
              AppSpacing.vGap12,
              Text(
                title,
                textAlign: TextAlign.center,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              Text(
                message,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      key: const Key('code_confirm_cancel'),
                      label: cancelLabel,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(sheet, false),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      key: const Key('code_confirm_ok'),
                      label: confirmLabel,
                      variant: danger
                          ? AppButtonVariant.danger
                          : AppButtonVariant.primary,
                      onPressed: () => Navigator.pop(sheet, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok == true;
}
