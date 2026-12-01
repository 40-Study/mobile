import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/app_radius.dart';

/// Ô nhập chat dùng chung: giữ nháp qua [initialText]/[onChanged],
/// chế độ sửa tin ([editing]), khoá khi [enabled] = false.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.onSend,
    this.initialText = '',
    this.onChanged,
    this.enabled = true,
    this.disabledText,
    this.maxLength = 4000,
    this.editing = false,
    this.onCancelEdit,
    this.controller,
  });

  /// Nhận text đã trim; composer tự xoá ô sau khi gọi.
  final ValueChanged<String> onSend;
  final String initialText;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  /// Lý do khoá (vd bị chặn) hiện thay ô nhập.
  final String? disabledText;
  final int maxLength;
  final bool editing;
  final VoidCallback? onCancelEdit;

  /// Truyền vào khi màn cần đặt text (vd bắt đầu sửa tin).
  final TextEditingController? controller;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialText);

  @override
  void initState() {
    super.initState();
    if (widget.controller != null && _controller.text.isEmpty) {
      _controller.text = widget.initialText;
    }
    _controller.addListener(_onText);
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > widget.maxLength || !widget.enabled) {
      return;
    }
    // Clear trước để onSend có thể đặt lại text (vd khôi phục nháp sau khi sửa)
    _controller.clear();
    widget.onChanged?.call('');
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    if (!widget.enabled && widget.disabledText != null) {
      return SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: cs.surfaceContainerHighest,
          child: Row(
            children: [
              Icon(Icons.block, size: 18, color: cs.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.disabledText!,
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final text = _controller.text.trim();
    final tooLong = text.length > widget.maxLength;
    final canSend = widget.enabled && text.isNotEmpty && !tooLong;
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border(top: BorderSide(color: cs.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.editing)
              Row(
                children: [
                  Icon(Icons.edit, size: 16, color: cs.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.studentMsgEditing,
                      style: tt.labelMedium?.copyWith(color: cs.primary),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.studentMsgCancelEdit,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: widget.onCancelEdit,
                  ),
                ],
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: widget.enabled,
                    minLines: 1,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: widget.onChanged,
                    decoration: InputDecoration(
                      hintText: l10n.studentMsgComposerHint,
                      errorText: tooLong ? l10n.studentMsgTooLong : null,
                      isDense: true,
                      filled: true,
                      fillColor: cs.surfaceContainerHighest,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.borderXl,
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.studentMsgSend,
                  onPressed: canSend ? _submit : null,
                  icon: Icon(
                    widget.editing ? Icons.check : Icons.send,
                    color: canSend ? cs.primary : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
