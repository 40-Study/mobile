import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/groups/group_list_cubits.dart';
import 'package:study/features/student/bloc/groups/group_paged_cubit.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';
import 'package:study/features/student/presentation/groups/group_form_screen.dart';
import 'package:study/features/student/presentation/groups/group_widgets.dart';
import 'package:study/features/student/presentation/groups/open_groups.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// G1: Khám phá · Nhóm của tôi (đã tham gia / tôi tạo), giống web `/groups`.
class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key, required this.deps});

  final GroupsDeps deps;

  @override
  Widget build(BuildContext context) {
    final repo = deps.repository;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              GroupDiscoverCubit(repo, debounce: deps.keywordDebounce),
        ),
        BlocProvider(create: (_) => _JoinedGroupsCubit(repo)),
        BlocProvider(create: (_) => _OwnedGroupsCubit(repo)),
      ],
      child: DefaultTabController(
        length: 2,
        child: _GroupsScaffold(deps: deps),
      ),
    );
  }
}

// Subclass riêng để BlocProvider phân biệt theo type
class _JoinedGroupsCubit extends MyGroupsCubit {
  _JoinedGroupsCubit(GroupsRepository repo) : super(repo, MyGroupsKind.joined);
}

class _OwnedGroupsCubit extends MyGroupsCubit {
  _OwnedGroupsCubit(GroupsRepository repo) : super(repo, MyGroupsKind.owned);
}

class _GroupsScaffold extends StatelessWidget {
  const _GroupsScaffold({required this.deps});

  final GroupsDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentGroupsTitle),
        bottom: TabBar(
          dividerColor: Theme.of(context).colorScheme.outlineVariant,
          tabs: [
            Tab(text: l10n.studentGroupTabDiscover),
            Tab(text: l10n.studentGroupTabMine),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('group-create'),
        onPressed: () => _create(context, deps),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.studentGroupCreate),
      ),
      body: TabBarView(
        children: [
          _DiscoverTab(deps: deps),
          _MineTab(deps: deps),
        ],
      ),
    );
  }
}

/// Tạo nhóm xong → mở chi tiết nhóm mới, rồi đồng bộ list.
Future<void> _create(BuildContext context, GroupsDeps deps) async {
  final created = await Navigator.of(context).push(
    MaterialPageRoute<StudyGroup>(
      builder: (_) => GroupFormScreen(repository: deps.repository),
    ),
  );
  if (created == null || !context.mounted) return;
  await _openDetail(context, deps, created);
}

/// Mở chi tiết rồi đồng bộ mọi list khi quay lại (đã tham gia/rời).
Future<void> _openDetail(
  BuildContext context,
  GroupsDeps deps,
  StudyGroup group,
) async {
  final discover = context.read<GroupDiscoverCubit>();
  final joined = context.read<_JoinedGroupsCubit>();
  final owned = context.read<_OwnedGroupsCubit>();
  await pushGroupDetail(context, deps, group.slug);
  await Future.wait([
    discover.refreshIfLoaded(),
    joined.refreshIfLoaded(),
    owned.refreshIfLoaded(),
  ]);
}

class _DiscoverTab extends StatefulWidget {
  const _DiscoverTab({required this.deps});

  final GroupsDeps deps;

  @override
  State<_DiscoverTab> createState() => _DiscoverTabState();
}

// Keep-alive để ô tìm giữ chữ khớp bộ lọc khi đổi tab
class _DiscoverTabState extends State<_DiscoverTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final deps = widget.deps;
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<GroupDiscoverCubit>();
    return GroupAutoLoad(
      cubit: cubit,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: TextField(
              key: const ValueKey('group-search'),
              onChanged: cubit.keywordChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.studentGroupSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          BlocSelector<
            GroupDiscoverCubit,
            GroupPagedState<StudyGroup>,
            GroupPrivacy?
          >(
            selector: (s) => s.privacy,
            builder: (context, privacy) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  for (final option in <GroupPrivacy?>[
                    null,
                    GroupPrivacy.public,
                    GroupPrivacy.private,
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: ChoiceChip(
                        key: ValueKey('group-filter-${option?.apiValue}'),
                        label: Text(
                          option == null
                              ? l10n.studentGroupFilterAll
                              : groupPrivacyLabel(l10n, option),
                        ),
                        selected: privacy == option,
                        onSelected: (_) => cubit.privacyChanged(option),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: GroupPagedList<StudyGroup>(
              cubit: cubit,
              empty:
                  BlocSelector<
                    GroupDiscoverCubit,
                    GroupPagedState<StudyGroup>,
                    bool
                  >(
                    selector: (s) => s.isFiltered,
                    builder: (_, filtered) => GroupMessageView(
                      icon: filtered
                          ? Icons.search_off_rounded
                          : Icons.groups_outlined,
                      message: filtered
                          ? l10n.studentGroupEmptyFiltered
                          : l10n.studentGroupEmptyDiscover,
                    ),
                  ),
              itemBuilder: (context, group, _) => GroupTile(
                key: ValueKey('group-${group.id}'),
                group: group,
                onTap: () => _openDetail(context, deps, group),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MineTab extends StatefulWidget {
  const _MineTab({required this.deps});

  final GroupsDeps deps;

  @override
  State<_MineTab> createState() => _MineTabState();
}

class _MineTabState extends State<_MineTab> with AutomaticKeepAliveClientMixin {
  var _kind = MyGroupsKind.joined;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final joined = _kind == MyGroupsKind.joined;
    final cubit = joined
        ? context.read<_JoinedGroupsCubit>() as MyGroupsCubit
        : context.read<_OwnedGroupsCubit>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<MyGroupsKind>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: MyGroupsKind.joined,
                  label: Text(l10n.studentGroupMineJoined),
                ),
                ButtonSegment(
                  value: MyGroupsKind.owned,
                  label: Text(l10n.studentGroupMineOwned),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() => _kind = s.first),
            ),
          ),
        ),
        Expanded(
          child: GroupAutoLoad(
            key: ValueKey(_kind),
            cubit: cubit,
            child: GroupPagedList<StudyGroup>(
              cubit: cubit,
              empty: GroupMessageView(
                icon: Icons.groups_outlined,
                message: joined
                    ? l10n.studentGroupEmptyJoined
                    : l10n.studentGroupEmptyOwned,
                actionLabel: l10n.studentGroupFindGroups,
                onAction: () => DefaultTabController.of(context).animateTo(0),
              ),
              itemBuilder: (context, group, _) => GroupTile(
                key: ValueKey('mine-${group.id}'),
                group: group,
                onTap: () => _openDetail(context, widget.deps, group),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
