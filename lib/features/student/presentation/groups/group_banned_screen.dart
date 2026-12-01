import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/widgets/cached_avatar.dart';

/// G4: người bị cấm (`members?status=BANNED`, OWNER/ADMIN) + bỏ cấm.
class GroupBannedScreen extends StatelessWidget {
  const GroupBannedScreen({super.key, required this.deps, required this.group});

  final GroupsDeps deps;
  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GroupBannedCubit(deps.repository, group.id)..load(),
      child: const _BannedView(),
    );
  }
}

class _BannedView extends StatelessWidget {
  const _BannedView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupBannedCubit>();
    return MultiBlocListener(
      listeners: [
        BlocListener<GroupBannedCubit, GroupPagedState<GroupMember>>(
          listenWhen: (a, b) =>
              a.actionSeq != b.actionSeq && b.actionFailure != null,
          listener: (context, s) => showGroupFailure(context, s.actionFailure!),
        ),
        BlocListener<GroupBannedCubit, GroupPagedState<GroupMember>>(
          listenWhen: (a, b) => a.changeSeq != b.changeSeq,
          listener: (context, _) =>
              showGroupSnack(context, l10n.studentGroupUnbannedToast),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.studentGroupBanned)),
        body: GroupPagedList<GroupMember>(
          cubit: cubit,
          empty: GroupMessageView(
            icon: Icons.block_outlined,
            message: l10n.studentGroupBannedEmpty,
          ),
          itemBuilder: _tile,
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, GroupMember member, bool busy) {
    final l10n = AppLocalizations.of(context)!;
    final name = member.isAnonymous
        ? l10n.studentGroupAnonymousMember
        : member.displayName;
    return Padding(
      key: ValueKey('banned-${member.userId}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CachedAvatar(url: member.avatarUrl, name: name, radius: 20),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  name,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          OutlinedButton(
            key: ValueKey('banned-unban-${member.userId}'),
            onPressed: busy
                ? null
                : () async {
                    final cubit = context.read<GroupBannedCubit>();
                    final ok = await confirmGroupAction(
                      context,
                      title: l10n.studentGroupUnbanTitle,
                      message: l10n.studentGroupUnbanMessage(name),
                      confirmLabel: l10n.studentGroupUnban,
                    );
                    if (ok != null) await cubit.unban(member.userId);
                  },
            child: Text(l10n.studentGroupUnban),
          ),
        ],
      ),
    );
  }
}
