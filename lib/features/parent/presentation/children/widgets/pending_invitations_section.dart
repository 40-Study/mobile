import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/parent_invitations/parent_invitations_cubit.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/cached_avatar.dart';

/// Lời mời con gửi phụ huynh (chấp nhận / từ chối); rỗng → ẩn.
/// Cần [ParentInvitationsCubit] ở trên cây.
class PendingInvitationsSection extends StatelessWidget {
  const PendingInvitationsSection({super.key, this.now});

  /// Inject cho test để tính hạn ổn định.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return BlocBuilder<ParentInvitationsCubit, ParentInvitationsState>(
      builder: (context, state) {
        final cubit = context.read<ParentInvitationsCubit>();
        if (state.status == ParentInvitationsStatus.failure) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: cs.error, size: 20),
                AppSpacing.hGap8,
                Expanded(
                  child: Text(
                    familyLinkFailureText(
                      l10n,
                      state.loadFailure!,
                      fallback: l10n.parentP5InvitationsLoadFailed,
                    ),
                    style: tt.bodySmall?.copyWith(color: cs.error),
                  ),
                ),
                TextButton(
                  onPressed: cubit.load,
                  child: Text(l10n.parentP5Retry),
                ),
              ],
            ),
          );
        }
        if (state.invitations.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.parentP5InvitationsTitle,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              AppSpacing.vGap12,
              for (final inv in state.invitations) ...[
                _InvitationCard(
                  invitation: inv,
                  now: (now ?? DateTime.now)(),
                  respondingAccept: state.respondingId == inv.id
                      ? state.respondingAccept
                      : null,
                  enabled: !state.isBusy,
                ),
                AppSpacing.vGap12,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.now,
    required this.respondingAccept,
    required this.enabled,
  });

  final ParentInvitationModel invitation;
  final DateTime now;

  /// null = item không chạy; true/false = đang accept/reject.
  final bool? respondingAccept;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final name = invitation.studentName ?? l10n.parentP5InvitationUnknownChild;
    final expiry = _expiryText(l10n);
    final message = invitation.message;

    return Container(
      key: Key('parent_invitation_${invitation.id}'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CachedAvatar(
                url: invitation.studentAvatarUrl,
                radius: 24,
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
                    ),
                    Text(
                      l10n.parentP5InvitationInvitesYou(
                        familyLinkRelationshipText(
                          l10n,
                          invitation.relationship,
                        ).toLowerCase(),
                      ),
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    if (expiry != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          expiry.text,
                          style: tt.labelSmall?.copyWith(
                            color: expiry.urgent
                                ? cs.error
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (message != null) ...[
            AppSpacing.vGap12,
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: AppRadius.borderMd,
              ),
              child: Text(
                '"$message"',
                style: tt.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          ],
          AppSpacing.vGap12,
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.end,
            children: [
              OutlinedButton(
                key: Key('parent_invitation_reject_${invitation.id}'),
                onPressed: enabled ? () => _confirmReject(context, name) : null,
                child: respondingAccept == false
                    ? const _Spinner()
                    : Text(l10n.parentP5InvitationReject),
              ),
              FilledButton(
                key: Key('parent_invitation_accept_${invitation.id}'),
                onPressed: enabled
                    ? () => context.read<ParentInvitationsCubit>().respond(
                        invitation.id,
                        accept: true,
                      )
                    : null,
                child: respondingAccept == true
                    ? const _Spinner()
                    : Text(l10n.parentP5InvitationAccept),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ({String text, bool urgent})? _expiryText(AppLocalizations l10n) {
    final exp = invitation.expiresAt;
    if (exp == null) return null;
    final left = exp.difference(now);
    if (left <= Duration.zero) {
      return (text: l10n.parentP5InvitationExpired, urgent: true);
    }
    // < 24h hiện theo giờ như web
    if (left < const Duration(hours: 24)) {
      final hours = (left.inMinutes / 60).ceil();
      return (text: l10n.parentP5InvitationExpiresInHours(hours), urgent: true);
    }
    final days = (left.inHours / 24).ceil();
    return (
      text: l10n.parentP5InvitationExpiresInDays(days),
      urgent: days <= 1,
    );
  }

  Future<void> _confirmReject(BuildContext context, String name) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ParentInvitationsCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.parentP5InvitationRejectTitle),
        content: Text(l10n.parentP5InvitationRejectContent(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.parentNo),
          ),
          FilledButton(
            key: const Key('parent_invitation_reject_confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.parentP5InvitationReject),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await cubit.respond(invitation.id, accept: false);
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}
