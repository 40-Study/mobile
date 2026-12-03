import 'package:flutter/material.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.helpCenterTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          // Đầu trang: icon + câu hỏi trên nền trơn
          Center(
            child: AppIconBadge(
              Icons.support_agent_rounded,
              size: 64,
              color: cs.onPrimaryContainer,
              background: cs.primaryContainer,
            ),
          ),
          AppSpacing.vGap12,
          Text(
            l10n.helpCenterQuestion,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          SettingsGroup(
            title: l10n.helpContactSupport,
            children: [
              _ContactRow(
                icon: Icons.email_outlined,
                title: l10n.helpEmail,
                subtitle: l10n.studentHelpEmailAddress,
                onTap: () => _launchEmail(context),
              ),
              _ContactRow(
                icon: Icons.chat_outlined,
                title: l10n.studentHelpUnavailable,
                subtitle: l10n.studentHelpUnavailableDescription,
                onTap: null,
              ),
            ],
          ),
          SettingsGroup(
            title: l10n.helpFaq,
            children: [
              _FaqItem(
                question: l10n.helpFaqPasswordChange,
                answer: l10n.helpFaqPasswordChangeAnswer,
              ),
              _FaqItem(
                question: l10n.helpFaqForgotPassword,
                answer: l10n.helpFaqForgotPasswordAnswer,
              ),
              _FaqItem(
                question: l10n.helpFaqViewCertificate,
                answer: l10n.helpFaqViewCertificateAnswer,
              ),
              _FaqItem(
                question: l10n.helpFaqRefund,
                answer: l10n.helpFaqRefundAnswer,
              ),
            ],
          ),
          AppSpacing.vGap24,
          Center(
            child: Text(
              l10n.version('1.2.0'),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchEmail(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri(scheme: 'mailto', path: l10n.studentHelpEmailAddress);
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {
      opened = false;
    }
    // Máy không có app email → báo rõ, không im lặng
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              l10n.studentHelpEmailOpenFailed(l10n.studentHelpEmailAddress),
            ),
          ),
        );
    }
  }
}

/// Dòng liên hệ; onTap null → mờ đi (tính năng chưa khả dụng).
class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: InkWell(
        onTap: onTap,
        child: AppListRow(
          title: title,
          subtitle: subtitle,
          showChevron: enabled,
          leading: AppIconBadge(
            icon,
            color: enabled ? cs.onPrimaryContainer : cs.onSurfaceVariant,
            background: enabled
                ? cs.primaryContainer
                : cs.surfaceContainerHighest,
          ),
        ),
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Semantics(
      expanded: _expanded,
      button: true,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: AnimatedSize(
              duration: AppMotion.of(context, AppMotion.fast),
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.question,
                          style: tt.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        _expanded ? Icons.expand_less : Icons.expand_more,
                        color: cs.onSurfaceVariant,
                      ),
                    ],
                  ),
                  if (_expanded) ...[
                    AppSpacing.vGap8,
                    Text(
                      widget.answer,
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
