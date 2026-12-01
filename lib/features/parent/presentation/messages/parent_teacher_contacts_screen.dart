import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';
import 'package:study/widgets/empty_state.dart';

/// Danh bạ giáo viên của con; chọn 1 người → mở chat 1-1.
/// Cần [ParentTeacherContactsCubit] ở trên cây.
class ParentTeacherContactsScreen extends StatelessWidget {
  const ParentTeacherContactsScreen({super.key, required this.onContactTap});

  final ValueChanged<ParentTeacherContact> onContactTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.parentP5TeacherContactsTitle)),
      body: BlocBuilder<ParentTeacherContactsCubit, ParentTeacherContactsState>(
        builder: (context, state) {
          final cubit = context.read<ParentTeacherContactsCubit>();
          return switch (state.status) {
            ParentTeacherContactsStatus.initial ||
            ParentTeacherContactsStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            ParentTeacherContactsStatus.failure => _Message(
              icon: Icons.cloud_off_rounded,
              text: parentApiErrorMessage(
                l10n,
                state.failure!,
                fallback: l10n.parentP5TeacherContactsLoadFailed,
              ),
              onRetry: cubit.load,
            ),
            ParentTeacherContactsStatus.success
                when state.result.contacts.isEmpty =>
              _Message(
                icon: Icons.person_search_outlined,
                text: state.result.missingInstructor
                    ? l10n.parentP5TeacherContactsMissingInstructor
                    : l10n.parentP5TeacherContactsNoCourses,
                onRetry: cubit.load,
              ),
            ParentTeacherContactsStatus.success => RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: state.result.contacts.length + 1,
                separatorBuilder: (_, _) => AppSpacing.vGap12,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Text(
                      l10n.parentP5TeacherContactsHint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  final c = state.result.contacts[i - 1];
                  return _ContactCard(contact: c, onTap: () => onContactTap(c));
                },
              ),
            ),
          };
        },
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact, required this.onTap});

  final ParentTeacherContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final name = contact.name.isEmpty
        ? l10n.parentP5TeacherFallbackName
        : contact.name;
    return Material(
      color: cs.surfaceContainerLowest,
      borderRadius: AppRadius.borderLg,
      child: InkWell(
        borderRadius: AppRadius.borderLg,
        onTap: onTap,
        child: Container(
          padding: AppSpacing.paddingLg,
          decoration: BoxDecoration(
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              CachedAvatar(
                url: null,
                radius: 22,
                backgroundColor: cs.primaryContainer,
                name: name,
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    for (final ctx in contact.contexts)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.parentP5TeacherContext(
                            ctx.courseName,
                            ctx.childName,
                          ),
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              AppSpacing.hGap8,
              Icon(
                Icons.chat_bubble_outline_rounded,
                color: cs.primary,
                semanticLabel: l10n.parentP5MessageTeacher,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text, this.onRetry});

  final IconData icon;
  final String text;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: AppSpacing.paddingLg,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
          child: Center(
            child: EmptyState(
              icon: icon,
              message: text,
              actionLabel: onRetry == null ? null : l10n.parentP5Retry,
              onAction: onRetry == null ? null : () => onRetry!(),
            ),
          ),
        ),
      ),
    );
  }
}
