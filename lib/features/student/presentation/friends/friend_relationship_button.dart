import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/friends/friend_relationship_cubit.dart';
import 'package:study/features/student/data/friends/friend_models.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';
import 'package:study/features/student/presentation/friends/friend_widgets.dart';
import 'package:study/features/student/presentation/friends/open_friends.dart';
import 'package:study/l10n/app_localizations.dart';

/// B4: nút quan hệ dùng lại được (hồ sơ công khai, kết quả tìm kiếm).
///
/// Kết bạn · Đã gửi (huỷ) · Chấp nhận/Từ chối · Bạn bè (menu: huỷ kết bạn, chặn) ·
/// Bỏ chặn. Ẩn khi là chính mình, vai không dùng bạn bè hoặc người kia
/// không phải học viên.
class FriendRelationshipButton extends StatelessWidget {
  const FriendRelationshipButton({
    super.key,
    required this.userId,
    this.displayName,
    this.initialRelationship,
    this.onMessageTap,
    this.onGiftTap,
    this.onChanged,
    this.repository,
    this.changes,
  });

  final String userId;

  /// Tên cho câu xác nhận huỷ kết bạn/chặn.
  final String? displayName;

  /// Có sẵn (vd từ tìm kiếm) → không gọi `GET /friends/relationship`.
  final FriendRelationship? initialRelationship;

  /// Có giá trị → hiện "Nhắn tin" khi đã là bạn bè.
  final VoidCallback? onMessageTap;

  /// Có giá trị → menu "Bạn bè" có thêm "Tặng xu".
  final VoidCallback? onGiftTap;

  /// Gọi sau mỗi action thành công (đồng bộ list/tóm tắt bên ngoài).
  final ValueChanged<FriendRelationship>? onChanged;

  /// Mặc định lấy từ DI; test truyền repository giả.
  final FriendsRepository? repository;

  /// Sự kiện bạn bè; mặc định nghe `FriendsRealtime` trong DI (nếu có).
  final Stream<FriendChange>? changes;

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthBloc?>()?.state;
    if (auth != null && !friendsAvailableFor(auth)) {
      return const SizedBox.shrink();
    }
    // Hồ sơ của chính mình → không có gì để kết bạn
    if (auth is AuthAuthenticated && auth.user.id == userId) {
      return const SizedBox.shrink();
    }
    return BlocProvider(
      key: ValueKey('friend-rel-provider-$userId'),
      create: (_) {
        final cubit = FriendRelationshipCubit(
          repository ?? diContainer<FriendsRepository>(),
          userId,
          initial: initialRelationship,
          changes:
              changes ??
              (diContainer.isRegistered<FriendsRealtime>()
                  ? diContainer<FriendsRealtime>().changes
                  : null),
        );
        if (initialRelationship == null) cubit.load();
        return cubit;
      },
      child: _RelationshipView(
        displayName: displayName,
        onMessageTap: onMessageTap,
        onGiftTap: onGiftTap,
        onChanged: onChanged,
      ),
    );
  }
}

class _RelationshipView extends StatelessWidget {
  const _RelationshipView({
    this.displayName,
    this.onMessageTap,
    this.onGiftTap,
    this.onChanged,
  });

  final String? displayName;
  final VoidCallback? onMessageTap;
  final VoidCallback? onGiftTap;
  final ValueChanged<FriendRelationship>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MultiBlocListener(
      listeners: [
        BlocListener<FriendRelationshipCubit, FriendRelationshipState>(
          listenWhen: (a, b) =>
              a.actionSeq != b.actionSeq && b.actionFailure != null,
          listener: (context, s) =>
              showFriendFailure(context, s.actionFailure!),
        ),
        BlocListener<FriendRelationshipCubit, FriendRelationshipState>(
          // Chỉ báo thay đổi do action (busy → xong); reload đồng bộ thì không
          // để tránh vòng đồng bộ hai chiều
          listenWhen: (a, b) =>
              a.busy &&
              !b.busy &&
              b.relationship != null &&
              a.relationship != b.relationship,
          listener: (context, s) => onChanged?.call(s.relationship!),
        ),
      ],
      child: BlocBuilder<FriendRelationshipCubit, FriendRelationshipState>(
        builder: (context, state) {
          final cubit = context.read<FriendRelationshipCubit>();
          switch (state.status) {
            case FriendRelationshipStatus.initial:
            case FriendRelationshipStatus.loading:
              return const SizedBox(
                height: 40,
                width: 40,
                child: Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            case FriendRelationshipStatus.hidden:
              return const SizedBox.shrink();
            case FriendRelationshipStatus.failure:
              return IconButton(
                key: const ValueKey('friend-rel-retry'),
                tooltip: l10n.studentFriendRetryStatus,
                onPressed: cubit.load,
                icon: const Icon(Icons.refresh_rounded),
              );
            case FriendRelationshipStatus.ready:
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: _buttons(context, state, cubit, l10n),
              );
          }
        },
      ),
    );
  }

  String _name(AppLocalizations l10n) =>
      (displayName?.trim().isNotEmpty ?? false)
      ? displayName!.trim()
      : l10n.studentFriendThisPerson;

  Future<void> _block(BuildContext context, FriendRelationshipCubit c) async {
    final l10n = AppLocalizations.of(context)!;
    if (await confirmBlock(context, _name(l10n))) await c.block();
  }

  Future<void> _unfriend(
    BuildContext context,
    FriendRelationshipCubit c,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (await confirmUnfriend(context, _name(l10n))) await c.unfriend();
  }

  List<Widget> _buttons(
    BuildContext context,
    FriendRelationshipState state,
    FriendRelationshipCubit cubit,
    AppLocalizations l10n,
  ) {
    final busy = state.busy;
    VoidCallback? enabled(VoidCallback action) => busy ? null : action;
    Widget icon(IconData data) => busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(data, size: 18);

    // onSelected chạy sau khi menu đóng → mở dialog xác nhận an toàn
    final blockMenu = PopupMenuButton<String>(
      key: const ValueKey('friend-rel-more'),
      tooltip: l10n.studentFriendMoreActions,
      enabled: !busy,
      onSelected: (_) => _block(context, cubit),
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          key: const ValueKey('friend-rel-block'),
          value: 'block',
          child: Text(l10n.studentFriendBlock),
        ),
      ],
    );

    switch (state.relation) {
      case FriendRelationStatus.none:
        return [
          FilledButton.icon(
            key: const ValueKey('friend-rel-add'),
            onPressed: enabled(cubit.sendRequest),
            icon: icon(Icons.person_add_alt_1_rounded),
            label: Text(l10n.studentFriendAdd),
          ),
          blockMenu,
        ];
      case FriendRelationStatus.pendingOut:
        return [
          OutlinedButton.icon(
            key: const ValueKey('friend-rel-cancel'),
            onPressed: state.relationship?.requestId == null
                ? null
                : enabled(cubit.cancelRequest),
            icon: icon(Icons.schedule_send_rounded),
            label: Text(l10n.studentFriendCancelRequest),
          ),
          blockMenu,
        ];
      case FriendRelationStatus.pendingIn:
        final hasId = state.relationship?.requestId != null;
        return [
          FilledButton.icon(
            key: const ValueKey('friend-rel-accept'),
            onPressed: hasId ? enabled(cubit.acceptRequest) : null,
            icon: icon(Icons.check_rounded),
            label: Text(l10n.studentFriendAccept),
          ),
          OutlinedButton(
            key: const ValueKey('friend-rel-decline'),
            onPressed: hasId ? enabled(cubit.declineRequest) : null,
            child: Text(l10n.studentFriendDecline),
          ),
          blockMenu,
        ];
      case FriendRelationStatus.friends:
        return [
          MenuAnchor(
            menuChildren: [
              if (onGiftTap != null)
                MenuItemButton(
                  key: const ValueKey('friend-rel-gift'),
                  leadingIcon: const Icon(Icons.card_giftcard_rounded),
                  onPressed: onGiftTap,
                  child: Text(l10n.studentCoinGiftTitle),
                ),
              MenuItemButton(
                key: const ValueKey('friend-rel-unfriend'),
                leadingIcon: const Icon(Icons.person_remove_alt_1_outlined),
                onPressed: () => _unfriend(context, cubit),
                child: Text(l10n.studentFriendUnfriend),
              ),
              MenuItemButton(
                key: const ValueKey('friend-rel-block'),
                leadingIcon: const Icon(Icons.block_rounded),
                onPressed: () => _block(context, cubit),
                child: Text(l10n.studentFriendBlock),
              ),
            ],
            builder: (context, controller, _) => OutlinedButton.icon(
              key: const ValueKey('friend-rel-friends'),
              onPressed: enabled(
                () =>
                    controller.isOpen ? controller.close() : controller.open(),
              ),
              icon: icon(Icons.how_to_reg_rounded),
              label: Text(l10n.studentFriendFriends),
            ),
          ),
          if (onMessageTap != null)
            FilledButton.tonalIcon(
              key: const ValueKey('friend-rel-message'),
              onPressed: enabled(onMessageTap!),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              label: Text(l10n.studentFriendMessage),
            ),
        ];
      case FriendRelationStatus.blockedByMe:
        return [
          OutlinedButton.icon(
            key: const ValueKey('friend-rel-unblock'),
            onPressed: enabled(cubit.unblock),
            icon: icon(Icons.block_rounded),
            label: Text(l10n.studentFriendUnblock),
          ),
        ];
      case FriendRelationStatus.self:
      case null:
        return const [];
    }
  }
}
