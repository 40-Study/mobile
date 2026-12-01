import 'package:flutter/material.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/theme/theme.dart';

class CourseManagementActions extends StatelessWidget {
  const CourseManagementActions({
    super.key,
    required this.onEnrollments,
  });
  final VoidCallback onEnrollments;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Học viên',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: cs.onSurface,
          ),
        ),
        AppSpacing.vGap12,
        TeacherSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              TeacherActionTile(
                icon: Icons.people_outline,
                title: 'Học viên đã đăng ký khóa',
                subtitle: 'Theo dõi học viên và tiến độ học tập',
                onTap: onEnrollments,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
