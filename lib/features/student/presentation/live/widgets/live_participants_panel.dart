import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/live/student_live_participants_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Danh sách người trong phòng: chỉ tên + vai trò, không lộ id/giờ vào.
class StudentLiveParticipantsPanel extends StatelessWidget {
  const StudentLiveParticipantsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BlocBuilder<
      StudentLiveParticipantsCubit,
      StudentLiveParticipantsState
    >(
      builder: (context, state) {
        final people = state.participants;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: people.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xs,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.studentLiveParticipantsTitle(state.count),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (state.rosterFailure != null)
                      Text(
                        l10n.studentLiveParticipantsRolesUnavailable,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              );
            }
            final person = people[index - 1];
            final role = switch (person.role) {
              StudentLiveParticipantRole.teacher => l10n.studentLiveRoleTeacher,
              StudentLiveParticipantRole.assistant =>
                l10n.studentLiveRoleAssistant,
              StudentLiveParticipantRole.student => null,
            };
            final name = person.name.trim().isEmpty
                ? l10n.studentLiveChatUnknownSender
                : person.name.trim();
            return ListTile(
              key: ValueKey(person.key),
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: Text(name.characters.first.toUpperCase()),
              ),
              tileColor: person.isMe
                  ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
                  : null,
              title: Text(
                person.isMe ? l10n.studentLiveParticipantYou(name) : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: role == null
                  ? null
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: person.role == StudentLiveParticipantRole.teacher
                            ? theme.colorScheme.primaryContainer
                            : theme.colorScheme.surfaceContainerHigh,
                        borderRadius: AppRadius.borderFull,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm + 2,
                          vertical: AppSpacing.xs,
                        ),
                        child: Text(
                          role,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color:
                                person.role ==
                                    StudentLiveParticipantRole.teacher
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}
