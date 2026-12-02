import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/instructor/instructor_reviews_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'instructor_detail_screen.dart';

/// Tất cả đánh giá của giảng viên (`/teachers/:id/reviews`), mở từ
/// "Xem tất cả" ở hồ sơ giảng viên.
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
    final tt = Theme.of(context).textTheme;
    return BlocProvider(
      create: (_) => diContainer<InstructorReviewsCubit>()..load(instructorId),
      child: Scaffold(
        backgroundColor: context.surfaceBg,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.studentInstructorReviewsTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (instructorName.isNotEmpty)
                Text(
                  instructorName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: const [InstructorReviewsSection(showHeader: false)],
          ),
        ),
      ),
    );
  }
}
