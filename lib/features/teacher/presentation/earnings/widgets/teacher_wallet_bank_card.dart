import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import '../../widgets/teacher_surface.dart';
import '../wallet_format.dart';

class TeacherWalletBankCard extends StatelessWidget {
  const TeacherWalletBankCard({
    super.key,
    required this.wallet,
    required this.onEdit,
  });
  final Map<String, dynamic> wallet;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TeacherSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${wallet['bank_name'] ?? l10n.teacherWalletNoBank}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${wallet['bank_account_name'] ?? ''}\n${teacherMaskedAccount('${wallet['bank_account_number'] ?? ''}', l10n)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.edit_outlined, size: 18),
              onPressed: onEdit,
              label: Text(l10n.teacherWalletUpdateBank),
            ),
          ),
          Text(l10n.teacherWalletBankChangeNote),
        ],
      ),
    );
  }
}
