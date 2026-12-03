import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/teacher_contacts/parent_teacher_contacts_cubit.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/empty_state.dart';

/// Danh bạ giáo viên của con; chọn 1 người → mở chat 1-1.
/// Cần [ParentTeacherContactsCubit] ở trên cây.
class ParentTeacherContactsScreen extends StatelessWidget {
  const ParentTeacherContactsScreen({super.key, required this.onContactTap});

  final ValueChanged<ParentTeacherContact> onContactTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scope = context.read<ParentChildScopeCubit?>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentP5TeacherContactsTitle),
        bottom: const ParentChildBar(),
      ),
      // Có scope → chỉ giáo viên của con đang chọn
      body: scope == null
          ? _body(context, null)
          : BlocBuilder<ParentChildScopeCubit, ParentChildScopeState>(
              bloc: scope,
              buildWhen: (a, b) => a.singleChildId != b.singleChildId,
              builder: (context, s) => _body(context, s.singleChildId),
            ),
    );
  }

  Widget _body(BuildContext context, String? childId) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ParentTeacherContactsCubit, ParentTeacherContactsState>(
      builder: (context, state) {
        final cubit = context.read<ParentTeacherContactsCubit>();
        final contacts = childId == null
            ? state.result.contacts
            : [for (final c in state.result.contacts) ?c.forChild(childId)];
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
          ParentTeacherContactsStatus.success when contacts.isEmpty => _Message(
            icon: Icons.person_search_outlined,
            text: state.result.missingInstructor
                ? l10n.parentP5TeacherContactsMissingInstructor
                : l10n.parentP5TeacherContactsNoCourses,
            onRetry: cubit.load,
          ),
          ParentTeacherContactsStatus.success => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              children: [
                ParentStatusRows(
                  children: [
                    for (final c in contacts)
                      _ContactRow(contact: c, onTap: () => onContactTap(c)),
                  ],
                ),
              ],
            ),
          ),
        };
      },
    );
  }
}

/// Dòng giáo viên v7: vạch teal, avatar, tên, môn/con ở dòng phụ, "Nhắn ›".
class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.contact, required this.onTap});

  final ParentTeacherContact contact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = contact.name.isEmpty
        ? l10n.parentP5TeacherFallbackName
        : contact.name;
    final contexts = [
      for (final ctx in contact.contexts)
        l10n.parentP5TeacherContext(ctx.courseName, ctx.childName),
    ];
    return Semantics(
      hint: l10n.parentP5MessageTeacher,
      child: ParentStatusRow(
        key: Key('parent_teacher_contact_${contact.id}'),
        leading: ParentRowAvatar(name: name),
        title: name,
        subtitle: contexts.isEmpty ? null : contexts.join('\n'),
        tone: ParentTone.info,
        trailingLabel: l10n.parentTeacherMessageShort,
        onTap: onTap,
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
