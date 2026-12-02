import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Bottom Sheet chia sẻ thông tin ca học
void showShareSessionSheet(
  BuildContext context, {
  required String childName,
  required String subjectName,
  required String timeRangeText,
  required DateTime startTime,
  required String? roomOrPlatform,
  required String instructorName,
}) {
  final l10n = AppLocalizations.of(context)!;
  final tt = Theme.of(context).textTheme;
  final summary = l10n.parentSessionShareSummary(
    childName,
    subjectName,
    timeRangeText,
    _formatDateFull(startTime, l10n.localeName),
    roomOrPlatform ?? l10n.parentOnline,
    instructorName,
  );

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.parentShareSessionTitle, style: tt.titleMedium),
          AppSpacing.vGap12,
          Text(summary, style: tt.bodyMedium?.copyWith(height: 1.4)),
          AppSpacing.vGap16,
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(sheetContext).pop();
                // Copy thật vào clipboard rồi mới báo thành công
                try {
                  await Clipboard.setData(ClipboardData(text: summary));
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.parentSummaryCopied),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } catch (_) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(l10n.parentSummaryCopyFailed),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.parentCopySummary),
            ),
          ),
        ],
      ),
    ),
  );
}

// Thứ theo locale hiện tại (vi vẫn ra "Thứ Hai, 27/11/2026")
String _formatDateFull(DateTime date, String locale) =>
    DateFormat('EEEE, dd/MM/yyyy', locale).format(date);
