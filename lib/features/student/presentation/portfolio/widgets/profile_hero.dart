import 'package:flutter/material.dart';
import 'package:study/features/student/bloc/portfolio/portfolio_state.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

import 'social_button.dart';

/// Đầu màn hồ sơ portfolio: avatar, tên, chức danh, liên kết, bio.
class ProfileHero extends StatelessWidget {
  const ProfileHero({
    super.key,
    required this.profile,
    required this.isEditMode,
    this.onEdit,
  });

  final PortfolioProfile profile;
  final bool isEditMode;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final meta = tt.bodySmall?.copyWith(color: cs.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        0,
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: cs.primaryContainer,
            child: Text(
              'LN',
              style: tt.headlineSmall?.copyWith(color: cs.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  profile.name,
                  textAlign: TextAlign.center,
                  style: tt.headlineSmall,
                ),
              ),
              if (isEditMode && onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  tooltip: l10n.editProfile,
                  icon: Icon(Icons.edit_outlined, color: cs.primary),
                ),
            ],
          ),
          Text(
            profile.title,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: AppIconSize.xs,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 2),
                  Flexible(child: Text(profile.location, style: meta)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.link, size: AppIconSize.xs, color: cs.primary),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      profile.website,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: meta?.copyWith(color: cs.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs + 2,
            children: [
              for (final link in profile.socialLinks)
                SocialButton(type: link.type),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            profile.bio,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
