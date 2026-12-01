import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Header Parent Home: icon gia đình + greeting + chuông + avatar.
class ParentHomeHeader extends StatelessWidget {
  const ParentHomeHeader({
    super.key,
    this.titleOverride,
    this.onNotificationTap,
    this.onAvatarTap,
    this.hasUnreadNotifications = false,
  });

  /// Tiêu đề ghi đè (ví dụ "Trang chủ Phụ huynh" khi chưa có con).
  final String? titleOverride;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  // Badge theo unread_count server, mặc định tắt
  final bool hasUnreadNotifications;

  static String getDynamicGreeting(AppLocalizations l10n, String? fullName) {
    final hour = DateTime.now().hour;
    final String timeGreeting;
    if (hour < 11) {
      timeGreeting = l10n.goodMorning;
    } else if (hour < 18) {
      timeGreeting = l10n.goodAfternoon;
    } else {
      timeGreeting = l10n.goodEvening;
    }

    if (fullName == null || fullName.trim().isEmpty) {
      return l10n.parentHomeGreetingFamily(timeGreeting);
    }
    return l10n.parentHomeGreetingName(timeGreeting, fullName.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final isAuth = state is AuthAuthenticated;
        final user = isAuth ? state.user : null;
        final displayName = user?.fullName ?? user?.username ?? 'PH';
        final greetingText =
            titleOverride ??
            getDynamicGreeting(l10n, user?.fullName ?? user?.username);

        return Container(
          color: cs.surface,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.family_restroom_rounded,
                  color: cs.blue600,
                  size: 24,
                ),
              ),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.parentHomeHeaderBrand,
                      style: tt.labelSmall?.copyWith(
                        color: cs.slate500,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      greetingText,
                      style: tt.titleLarge?.copyWith(
                        color: cs.slate900,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Tin nhắn (B6) trước chuông, cùng màu icon header
              ParentMessagesButton(color: cs.slate700),
              AppSpacing.hGap4,
              Badge(
                isLabelVisible: hasUnreadNotifications,
                backgroundColor: AchievementColors.red,
                smallSize: 8,
                child: IconButton(
                  onPressed: onNotificationTap,
                  icon: Icon(Icons.notifications_outlined, color: cs.slate700),
                ),
              ),
              AppSpacing.hGap8,
              GestureDetector(
                onTap: onAvatarTap,
                child: CachedAvatar(
                  url: user?.avatarUrl,
                  radius: 20,
                  backgroundColor: cs.slate900,
                  name: displayName,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
