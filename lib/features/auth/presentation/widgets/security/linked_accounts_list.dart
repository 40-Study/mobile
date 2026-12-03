import 'package:flutter/material.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/widgets/security/linked_account_item.dart';
import 'package:study/features/auth/presentation/widgets/security/settings_card.dart';
import 'package:study/theme/theme.dart';

class LinkedAccountsList extends StatelessWidget {
  const LinkedAccountsList({
    super.key,
    required this.linkedAccounts,
    required this.isLoading,
    required this.unlinkingProvider,
    required this.onUnlink,
    required this.onLink,
  });

  final List<LinkedAccountModel> linkedAccounts;
  final bool isLoading;
  final String? unlinkingProvider;
  final void Function(String provider) onUnlink;
  final void Function(String provider) onLink;

  // Supported OAuth providers
  static const _providers = ['google', 'facebook', 'github'];

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SettingsCard(
        children: [
          Padding(
            padding: AppSpacing.paddingXl,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    // Dùng chung SettingsCard (có Material cho ink splash của ListTile)
    return SettingsCard(
      children: _providers.asMap().entries.map((entry) {
        final index = entry.key;
        final provider = entry.value;
        final linkedAccount = linkedAccounts
            .cast<LinkedAccountModel?>()
            .firstWhere(
              (a) => a?.provider.toLowerCase() == provider,
              orElse: () => null,
            );
        final isLinked = linkedAccount != null;
        final isUnlinking = unlinkingProvider == provider;

        return Column(
          children: [
            LinkedAccountItem(
              provider: provider,
              email: linkedAccount?.email,
              isLinked: isLinked,
              isLoading: isUnlinking,
              onTap: () => isLinked ? onUnlink(provider) : onLink(provider),
            ),
            if (index < _providers.length - 1) const SettingsDivider(),
          ],
        );
      }).toList(),
    );
  }
}
