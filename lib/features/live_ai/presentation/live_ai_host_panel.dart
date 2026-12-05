import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/live_ai/data/live_ai_models.dart';
import 'package:study/features/live_ai/data/live_ai_repository.dart';
import 'package:study/features/live_ai/presentation/live_ai_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Chọn tệp học liệu; trả null khi huỷ. Tách ra để test thay được.
typedef LiveAiFilePicker = Future<PlatformFile?> Function();

Future<PlatformFile?> _pickFile() async {
  final result = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: liveAiFileExtensions,
    withData: true,
  );
  return result?.files.single;
}

/// Tab "AI" của giáo viên chủ phòng: xem nội dung AI đang dùng và đưa học
/// liệu (tải tệp hoặc dán). Chép lời mic, bộ câu hỏi, kết quả quiz chỉ có
/// trên web.
class LiveAiHostPanel extends StatefulWidget {
  const LiveAiHostPanel({
    super.key,
    required this.sessionId,
    required this.repository,
    this.pickFile,
  });

  final String sessionId;
  final LiveAiRepository repository;
  final LiveAiFilePicker? pickFile;

  @override
  State<LiveAiHostPanel> createState() => _LiveAiHostPanelState();
}

class _LiveAiHostPanelState extends State<LiveAiHostPanel> {
  LiveAiContextInfo? info;
  Failure? loadError;
  bool loading = true, saving = false;

  // Học liệu đưa trong phiên này (server không trả tên/độ dài)
  String? materialName;
  int? materialChars;
  bool truncated = false;

  // Tệp không đọc được chữ → ghi chú đỏ dưới mục Học liệu
  String? unreadableFile;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final result = await widget.repository.status(widget.sessionId);
    if (!mounted) return;
    setState(() {
      loading = false;
      result.when(
        success: (s) {
          info = s.context;
          loadError = null;
        },
        failure: (f) => loadError = f,
      );
    });
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context)!;
    PlatformFile? file;
    try {
      file = await (widget.pickFile ?? _pickFile)();
    } catch (_) {
      return;
    }
    if (file == null || !mounted) return;
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';
    if (!liveAiFileExtensions.contains(ext)) {
      _toast(l10n.liveAiFileType);
      return;
    }
    final bytes = file.bytes;
    if (file.size > liveAiFileMaxBytes ||
        (bytes != null && bytes.length > liveAiFileMaxBytes)) {
      _toast(l10n.liveAiFileTooLarge);
      return;
    }
    if (bytes == null) return;
    setState(() {
      saving = true;
      unreadableFile = null;
    });
    final extracted = await widget.repository.extractDocument(
      sessionId: widget.sessionId,
      fileName: file.name,
      bytes: bytes,
    );
    if (!mounted) return;
    final doc = extracted.valueOrNull;
    if (doc == null) {
      final failure = extracted.errorOrNull!;
      setState(() {
        saving = false;
        if (failure is ServerFailure &&
            failure.code == LiveAiErrorCodes.fileUnreadable) {
          unreadableFile = file!.name;
        }
      });
      if (unreadableFile == null) _toast(liveAiFailureText(l10n, failure));
      return;
    }
    final text = doc.text.trim();
    if (text.isEmpty) {
      setState(() {
        saving = false;
        unreadableFile = file!.name;
      });
      return;
    }
    await _save(text, doc.name.isNotEmpty ? doc.name : file.name);
  }

  Future<void> _paste() async {
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PasteSheet(),
    );
    if (text == null || text.trim().isEmpty || !mounted) return;
    await _save(text.trim(), AppLocalizations.of(context)!.liveAiPastedName);
  }

  /// Cắt về 12.000 ký tự (giới hạn /context) rồi đưa cho AI.
  Future<void> _save(String text, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final runes = text.runes;
    final cut = runes.length > liveAiMaterialsMaxRunes;
    final materials = cut
        ? String.fromCharCodes(runes.take(liveAiMaterialsMaxRunes))
        : text;
    setState(() {
      saving = true;
      unreadableFile = null;
    });
    final result = await widget.repository.saveMaterials(
      sessionId: widget.sessionId,
      materials: materials,
    );
    if (!mounted) return;
    setState(() => saving = false);
    result.when(
      success: (next) {
        setState(() {
          info = next;
          materialName = name;
          materialChars = materials.runes.length;
          truncated = cut;
        });
        _toast(l10n.liveAiSaved);
      },
      failure: (f) => _toast(liveAiFailureText(l10n, f)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    final current = info;
    if (loading && current == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (current == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                loadError == null
                    ? l10n.liveAiLoadFailed
                    : liveAiFailureText(l10n, loadError!),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap8,
              OutlinedButton(onPressed: _load, child: Text(l10n.liveAiRetry)),
            ],
          ),
        ),
      );
    }
    final name = materialName;
    final chars = materialChars;
    final transcript = current.hasTranscript
        ? l10n.liveAiTranscriptValue(
            current.segmentCount,
            liveAiTimestamp(current.lastEnd),
          )
        : l10n.liveAiTranscriptNone;
    final materialValue = name != null && chars != null
        ? l10n.liveAiMaterialsValue(name, number.format(chars))
        : current.hasMaterials
        ? l10n.liveAiMaterialsSet
        : l10n.liveAiMaterialsNone;
    final hasMaterial = current.hasMaterials || name != null;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          TeacherSection(
            title: l10n.liveAiContextTitle,
            children: [
              TeacherKeyValue(l10n.liveAiTranscriptLabel, transcript),
              TeacherKeyValue(l10n.liveAiMaterialsLabel, materialValue),
            ],
          ),
          TeacherSection(
            title: l10n.liveAiMaterialsLabel,
            children: [
              if (!hasMaterial)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    l10n.liveAiMaterialsEmpty,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                )
              else
                ListTile(
                  key: const ValueKey('live-ai-material'),
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: Text(name ?? l10n.liveAiMaterialsEarlier),
                  subtitle: Text(
                    [
                      if (chars != null)
                        l10n.liveAiMaterialsGiven(number.format(chars)),
                      if (truncated) l10n.liveAiTruncated,
                    ].join('\n'),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('live-ai-upload'),
                  onPressed: saving ? null : _upload,
                  icon: const Icon(Icons.upload_file_outlined, size: 18),
                  label: Text(l10n.liveAiUpload),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('live-ai-paste'),
                  onPressed: saving ? null : _paste,
                  icon: const Icon(Icons.notes_rounded, size: 18),
                  label: Text(l10n.liveAiPaste),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              0,
            ),
            child: Text(
              saving
                  ? l10n.liveAiSaving
                  : hasMaterial
                  ? '${l10n.liveAiFileHint}\n${l10n.liveAiMaterialsReplaceHint}'
                  : l10n.liveAiFileHint,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          if (unreadableFile != null)
            TeacherNote(
              key: const ValueKey('live-ai-unreadable'),
              tone: TeacherTone.danger,
              title: l10n.liveAiFileUnreadableTitle,
              text: l10n.liveAiFileUnreadable(unreadableFile!),
            ),
          TeacherNote(
            tone: TeacherTone.neutral,
            title: l10n.liveAiWebOnlyTitle,
            text: l10n.liveAiWebOnlyBody,
          ),
        ],
      ),
    );
  }
}

class _PasteSheet extends StatefulWidget {
  const _PasteSheet();

  @override
  State<_PasteSheet> createState() => _PasteSheetState();
}

class _PasteSheetState extends State<_PasteSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final number = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (context, value, _) {
          final length = value.text.trim().runes.length;
          final tooLong = length > liveAiMaterialsMaxRunes;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.liveAiPasteTitle, style: tt.titleMedium),
              Text(
                l10n.liveAiPasteSubtitle,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap12,
              TextField(
                key: const ValueKey('live-ai-paste-field'),
                controller: _text,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: l10n.liveAiPasteLabel,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  helperText: tooLong
                      ? null
                      : l10n.liveAiPasteCounter(number.format(length)),
                  errorText: tooLong ? l10n.liveAiPasteTooLong : null,
                ),
              ),
              AppSpacing.vGap12,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.liveAiCancel),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('live-ai-paste-submit'),
                      onPressed: length == 0 || tooLong
                          ? null
                          : () => Navigator.of(context).pop(_text.text),
                      child: Text(l10n.liveAiPasteSubmit),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
