import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/parent_invitations/parent_invitations_cubit.dart';
import 'package:study/features/parent/data/models/parent_invitation_model.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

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
        return ParentFlatSection(
          title: l10n.parentP5InvitationsTitle,
          children: [
            for (final inv in state.invitations)
              _InvitationRow(
                invitation: inv,
                now: (now ?? DateTime.now)(),
                respondingAccept: state.respondingId == inv.id
                    ? state.respondingAccept
                    : null,
                enabled: !state.isBusy,
              ),
          ],
        );
      },
    );
  }
}

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({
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

    return Padding(
      key: Key('parent_invitation_${invitation.id}'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ParentRowAvatar(name: name, url: invitation.studentAvatarUrl),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: tt.titleSmall),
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
                      Text(
                        expiry.text,
                        style: tt.labelSmall?.copyWith(
                          color: expiry.urgent ? cs.error : cs.onSurfaceVariant,
                        ),
                      ),
                    if (message != null) ...[
                      AppSpacing.vGap4,
                      Text(
                        '"$message"',
                        style: tt.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.vGap8,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.end,
            children: [
              TextButton(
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
