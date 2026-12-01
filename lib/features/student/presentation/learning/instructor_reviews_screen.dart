import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Backend chưa có API review theo giảng viên → chỉ hiện "Chưa có dữ liệu".
///
/// Trang giảng viên đã ẩn lối vào; giữ class cho call site/fixture cũ.
class InstructorReviewsScreen extends StatelessWidget {
  const InstructorReviewsScreen({
    super.key,
    required this.instructorId,
    required this.instructorName,
    this.instructorAvatar,
    this.instructorTitle,
  });

  final String instructorId;
  final String instructorName;
  final String? instructorAvatar;
  final String? instructorTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentInstructorReviewsTitle),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: AppSpacing.paddingScreenAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.rate_review_outlined,
                size: 48,
                color: cs.onSurfaceVariant,
              ),
              AppSpacing.vGap12,
              Text(
                l10n.studentInstructorReviewsNoData,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
