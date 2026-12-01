import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_contests_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_discussions_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_live_sessions_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_messages_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_video_upload_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class TeacherAdvancedScreen extends StatelessWidget {
  const TeacherAdvancedScreen({super.key, this.api, this.classId});
  final TeacherApi? api;
  final String? classId;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherAdvancedTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.sm,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        children: [
          Text(
            classId == null
                ? l10n.teacherAdvancedIntro
                : l10n.teacherAdvancedIntroClass,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          TeacherSectionTitle(title: l10n.teacherAdvancedTeachingSection),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                TeacherActionTile(
                  icon: Icons.videocam_outlined,
                  title: l10n.teacherAdvancedLiveTitle,
                  subtitle: l10n.teacherAdvancedLiveSubtitle,
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherLiveSessionsScreen(api: api, classId: classId),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.chat_bubble_outline,
                  title: l10n.teacherAdvancedMessagesTitle,
                  subtitle: l10n.teacherAdvancedMessagesSubtitle,
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherMessagesScreen(api: api),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.question_answer_outlined,
                  title: l10n.teacherAdvancedDiscussionsTitle,
                  subtitle: l10n.teacherAdvancedDiscussionsSubtitle,
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherDiscussionsScreen(api: api),
                  ),
                ),
              ],
            ),
          ),
          TeacherSectionTitle(title: l10n.teacherAdvancedMaterialsSection),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                TeacherActionTile(
                  icon: Icons.upload_file_outlined,
                  title: l10n.teacherAdvancedVideoTitle,
                  subtitle: l10n.teacherAdvancedVideoSubtitle,
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherVideoUploadScreen(api: api),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.emoji_events_outlined,
                  title: l10n.teacherAdvancedContestsTitle,
                  subtitle: l10n.teacherAdvancedContestsSubtitle,
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherContestsScreen(api: api),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
