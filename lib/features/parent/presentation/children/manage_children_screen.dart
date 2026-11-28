import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_cubit.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_state.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/presentation/children/child_detail_screen.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/presentation/children/widgets/widgets.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Kết quả khi rời [ManageChildrenScreen].
@immutable
class ManageChildrenResult {
  const ManageChildrenResult({required this.changed, this.latestChildIds});

  /// Danh sách con đổi so với lần load đầu trong màn (unlink / con mới).
  final bool changed;

  /// Id con của lần load thành công gần nhất; null nếu chưa load được.
  final Set<String>? latestChildIds;
}

class ManageChildrenScreen extends StatelessWidget {
  const ManageChildrenScreen({
    super.key,
    this.linkRepository,
    this.onChildrenChanged,
    this.onChildrenLoaded,
  });

  /// Inject cho test; mặc định build từ [ParentHomeApiClient] trong DI.
  final ParentLinkRepository? linkRepository;

  /// Gọi khi danh sách con khác lúc mở màn.
  final VoidCallback? onChildrenChanged;

  /// Gọi mỗi lần load danh sách con thành công.
  final ValueChanged<Set<String>>? onChildrenLoaded;

  /// Push màn, trả về thay đổi + danh sách con mới nhất khi quay lại.
  // Dùng callback thay vì pop(result) để back/swipe hệ thống vẫn trả đúng
  static Future<ManageChildrenResult> push(BuildContext context) async {
    var changed = false;
    Set<String>? latest;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ManageChildrenScreen(
          onChildrenChanged: () => changed = true,
          onChildrenLoaded: (ids) => latest = ids,
        ),
      ),
    );
    return ManageChildrenResult(changed: changed, latestChildIds: latest);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              ManageChildrenCubit(context.read<AuthRepository>())
                ..loadChildren(),
        ),
        BlocProvider(
          create: (_) => ParentLinkCubit(
            linkRepository ??
                ParentLinkRepositoryImpl(
                  apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                      ? diContainer<ParentHomeApiClient>()
                      : null,
                ),
          ),
        ),
      ],
      child: _ManageChildrenContent(
        onChildrenChanged: onChildrenChanged,
        onChildrenLoaded: onChildrenLoaded,
      ),
    );
  }
}

class _ManageChildrenContent extends StatelessWidget {
  const _ManageChildrenContent({this.onChildrenChanged, this.onChildrenLoaded});

  final VoidCallback? onChildrenChanged;
  final ValueChanged<Set<String>>? onChildrenLoaded;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ManageChildrenCubit, ManageChildrenState>(
          listenWhen: (_, curr) =>
              curr is ManageChildrenSuccess && curr.childrenChanged,
          listener: (_, _) => onChildrenChanged?.call(),
        ),
        // Báo list mới nhất để caller đối chiếu với list shell đang giữ
        BlocListener<ManageChildrenCubit, ManageChildrenState>(
          listenWhen: (_, curr) => curr is ManageChildrenSuccess,
          listener: (_, state) => onChildrenLoaded?.call(
            (state as ManageChildrenSuccess).children.map((c) => c.id).toSet(),
          ),
        ),
        // Unlink xong: báo changed ngay rồi mới reload list
        BlocListener<ParentLinkCubit, ParentLinkState>(
          listenWhen: (prev, curr) =>
              prev.childrenSyncSeq != curr.childrenSyncSeq,
          listener: (context, _) {
            onChildrenChanged?.call();
            context.read<ManageChildrenCubit>().refresh();
          },
        ),
        BlocListener<ParentLinkCubit, ParentLinkState>(
          listenWhen: (prev, curr) =>
              curr.notice != null && prev.notice != curr.notice,
          listener: (context, state) {
            final notice = state.notice!;
            final cs = Theme.of(context).colorScheme;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    AppLocalizations.of(
                      context,
                    )!.parentLinkNoticeMessage(notice),
                  ),
                  backgroundColor: notice.isError ? cs.error : null,
                ),
              );
          },
        ),
      ],
      // Giữ route tới khi DELETE unlink xong để kết quả sync về shell
      child: BlocSelector<ParentLinkCubit, ParentLinkState, bool>(
        selector: (state) => state.unlinkingChildId != null,
        builder: (context, isUnlinking) => PopScope(
          canPop: !isUnlinking,
          child: Scaffold(
            appBar: AppBar(
              title: Text(AppLocalizations.of(context)!.parentManageChildren),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => _navigateToAddChild(context),
                  tooltip: AppLocalizations.of(context)!.parentLinkChild,
                ),
                AppSpacing.hGap8,
              ],
            ),
            body: BlocBuilder<ManageChildrenCubit, ManageChildrenState>(
              builder: (context, state) {
                return switch (state) {
                  ManageChildrenInitial() ||
                  ManageChildrenLoading() => const ChildrenLoading(),
                  ManageChildrenSuccess(:final children) =>
                    children.isEmpty
                        ? ChildrenEmptyState(
                            onAddChild: () => _navigateToAddChild(context),
                          )
                        : _ChildrenList(
                            children: children,
                            onChildTap: (child) =>
                                _navigateToChildDetail(context, child),
                            onAddChild: () => _navigateToAddChild(context),
                          ),
                  ManageChildrenFailure(:final message) => ChildrenError(
                    message: message,
                    onRetry: () =>
                        context.read<ManageChildrenCubit>().refresh(),
                  ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToAddChild(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const AddChildScreen()),
    ).then((_) {
      if (context.mounted) context.read<ManageChildrenCubit>().refresh();
    });
  }

  void _navigateToChildDetail(BuildContext context, UserModel child) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ChildDetailScreen(child: child)),
    );
  }
}

class _ChildrenList extends StatelessWidget {
  const _ChildrenList({
    required this.children,
    required this.onChildTap,
    required this.onAddChild,
  });

  final List<UserModel> children;
  final ValueChanged<UserModel> onChildTap;
  final VoidCallback onAddChild;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParentLinkCubit, ParentLinkState>(
      buildWhen: (prev, curr) =>
          prev.unlinkingChildId != curr.unlinkingChildId ||
          prev.isBusy != curr.isBusy,
      builder: (context, linkState) {
        return RefreshIndicator(
          onRefresh: () => context.read<ManageChildrenCubit>().refresh(),
          child: ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: children.length + 1,
            itemBuilder: (context, index) {
              if (index == children.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.lg),
                  child: AddChildButton(onTap: onAddChild),
                );
              }
              final child = children[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < children.length - 1 ? AppSpacing.md : 0,
                ),
                child: ChildCard(
                  child: child,
                  onTap: () => onChildTap(child),
                  onUnlink: () => _confirmUnlink(context, child),
                  isUnlinking: linkState.unlinkingChildId == child.id,
                  unlinkEnabled: !linkState.isBusy,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _confirmUnlink(BuildContext context, UserModel child) async {
    final l10n = AppLocalizations.of(context)!;
    final name =
        child.fullName ?? child.username ?? l10n.parentChildFallbackName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.parentUnlinkChildTitle),
        content: Text(l10n.parentUnlinkChildContent(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.parentNo),
          ),
          FilledButton(
            key: const Key('unlink_child_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.parentUnlinkChild),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ParentLinkCubit>().unlinkChild(child.id);
  }
}
