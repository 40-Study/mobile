import 'package:flutter/material.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Khung chờ ca học: vài dòng skeleton phẳng.
class LoadingSchedule extends StatelessWidget {
  const LoadingSchedule({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Row(
              children: [
                AppSkeleton(width: AppSpacing.xxxl, height: AppSpacing.xl),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSkeleton(height: AppSpacing.md + 2),
                      AppSpacing.vGap8,
                      AppSkeleton(width: 120, height: AppSpacing.md),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
