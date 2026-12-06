import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/config/app_config.dart';
import 'package:study/config/environment.dart';
import 'package:study/features/account/presentation/delete_account_screen.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/security/security_cubit.dart';
import 'package:study/features/auth/bloc/security/security_state.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/change_password_screen.dart';
import 'package:study/features/auth/presentation/utils/auth_error_text.dart';
import 'package:study/features/auth/presentation/widgets/security/widgets.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:url_launcher/url_launcher.dart';

/// Bật lại mục "Liên kết tài khoản" khi backend nhận OAuth `?mode=link`
/// (hiện backend từ chối với link_unsupported).
const accountLinkingEnabled = false;

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  late final SecurityCubit _cubit;
  AuthBloc? _authBloc;

  @override
  void initState() {
    super.initState();
    _cubit = SecurityCubit(authRepository: context.read<AuthRepository>())
      ..loadDevices();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Store AuthBloc ref early để tránh deactivated widget issue
    _authBloc ??= context.read<AuthBloc>();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: cs.surface,
        appBar: AppBar(
          title: Text(l10n.passwordAndSecurity),
          centerTitle: false,
          backgroundColor: cs.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 0,
        ),
        body: BlocConsumer<SecurityCubit, SecurityState>(
          listener: _handleStateChange,
          builder: (context, state) {
            final devices = _getDevices(state);
            final linkedAccounts = _getLinkedAccounts(state);

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              children: [
                // Login section
                SectionHeader(title: l10n.loginSection),
                SettingsCard(
                  children: [
                    SettingsItem(
                      icon: Icons.lock_outline,
                      title: l10n.changePassword,
                      subtitle: l10n.changePasswordHint,
                      onTap: _showChangePasswordDialog,
                    ),
                  ],
                ),

                // Linked accounts section: ẩn tới khi backend hỗ trợ lại
                // OAuth ?mode=link (hiện trả link_unsupported)
                if (accountLinkingEnabled) ...[
                  SectionHeader(title: l10n.linkedAccounts),
                  LinkedAccountsList(
                    linkedAccounts: linkedAccounts,
                    isLoading: state is SecurityLoading,
                    unlinkingProvider: state is SecurityUnlinkingAccount
                        ? state.provider
                        : null,
                    onUnlink: _showUnlinkDialog,
                    onLink: _linkAccount,
                  ),
                ],

                // Devices section
                SectionHeader(
                  title: l10n.whereYouLoggedIn,
                  trailing: devices.length > 1
                      ? TextButton(
                          onPressed: _showLogoutAllDialog,
                          style: TextButton.styleFrom(
                            foregroundColor: cs.error,
                          ),
                          child: Text(l10n.logoutAll),
                        )
                      : null,
                ),
                DevicesList(
                  devices: devices,
                  isLoading: state is SecurityLoading,
                  onRefresh: () => _cubit.loadDevices(),
                ),

                // Advanced section
                SectionHeader(title: l10n.advanced),
                SettingsCard(
                  children: [
                    SettingsItem(
                      icon: Icons.email_outlined,
                      title: l10n.securityEmails,
                      subtitle: l10n.securityEmailsHint,
                      onTap: () {},
                    ),
                    const SettingsDivider(),
                    SettingsItem(
                      icon: Icons.history,
                      title: l10n.activityHistory,
                      subtitle: l10n.activityHistoryHint,
                      onTap: () {},
                    ),
                    const SettingsDivider(),
                    // Xoá tài khoản: bắt buộc với App Store/Google Play
                    SettingsItem(
                      key: const Key('security_delete_account'),
                      icon: Icons.delete_outline_rounded,
                      title: l10n.deleteAccount,
                      subtitle: l10n.accountDeleteRowSubtitle,
                      onTap: () => openDeleteAccount(context),
                    ),
                  ],
                ),
                AppSpacing.vGap24,

                // Footer
                _buildFooter(tt, cs, l10n),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFooter(TextTheme tt, ColorScheme cs, AppLocalizations l10n) {
    return Center(
      child: Column(
        children: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              var accountId = 'N/A';
              if (authState is AuthAuthenticated) {
                final id = authState.user.id;
                final shortId = id.substring(0, id.length > 8 ? 8 : id.length);
                accountId = 'ID-${shortId.toUpperCase()}';
              }
              return Text(
                l10n.accountId(accountId),
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              );
            },
          ),
          AppSpacing.vGap4,
          Text(
            '40STUDY SECURITY HUB',
            style: tt.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  void _handleStateChange(BuildContext context, SecurityState state) {
    final l10n = AppLocalizations.of(context)!;

    if (state is SecurityPasswordChanged) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.passwordChangedSuccess)));
    }
    if (state is SecurityLoggedOutAll) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.loggedOutAllDevices)));
      _authBloc?.add(AuthLoggedOut());
    }
    if (state is SecurityAccountUnlinked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.unlinkedAccount(_getProviderName(state.provider))),
        ),
      );
    }
    if (state is SecurityFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorText(l10n, state.reason))),
      );
    }
  }

  List<DeviceModel> _getDevices(SecurityState state) {
    return switch (state) {
      SecurityLoaded(:final devices) => devices,
      SecurityChangingPassword(:final devices) => devices,
      SecurityPasswordChanged(:final devices) => devices,
      SecurityLoggingOutAll(:final devices) => devices,
      SecurityUnlinkingAccount(:final devices) => devices,
      SecurityAccountUnlinked(:final devices) => devices,
      SecurityFailure(:final devices) => devices,
      _ => [],
    };
  }

  List<LinkedAccountModel> _getLinkedAccounts(SecurityState state) {
    return switch (state) {
      SecurityLoaded(:final linkedAccounts) => linkedAccounts,
      SecurityChangingPassword(:final linkedAccounts) => linkedAccounts,
      SecurityPasswordChanged(:final linkedAccounts) => linkedAccounts,
      SecurityLoggingOutAll(:final linkedAccounts) => linkedAccounts,
      SecurityUnlinkingAccount(:final linkedAccounts) => linkedAccounts,
      SecurityAccountUnlinked(:final linkedAccounts) => linkedAccounts,
      SecurityFailure(:final linkedAccounts) => linkedAccounts,
      _ => [],
    };
  }

  String _getProviderName(String provider) {
    return switch (provider.toLowerCase()) {
      'google' => 'Google',
      'facebook' => 'Facebook',
      'github' => 'GitHub',
      _ => provider,
    };
  }

  void _showChangePasswordDialog() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ChangePasswordScreen()),
    );
  }

  void _showLogoutAllDialog() {
    final l10n = AppLocalizations.of(context)!;
    _confirmSheet(
      icon: Icons.logout_rounded,
      title: l10n.logoutAllDevicesTitle,
      message: l10n.logoutAllDevicesContent,
      confirmLabel: l10n.logoutAll,
      onConfirm: _cubit.logoutAllDevices,
    );
  }

  void _showUnlinkDialog(String provider) {
    final l10n = AppLocalizations.of(context)!;
    final providerName = _getProviderName(provider);
    _confirmSheet(
      icon: Icons.link_off_rounded,
      title: l10n.unlinkAccount(providerName),
      message: l10n.unlinkAccountContent(providerName),
      confirmLabel: l10n.logoutAll,
      onConfirm: () => _cubit.unlinkAccount(provider),
    );
  }

  // Sheet xác nhận thao tác nguy hiểm (Huỷ · nút đỏ)
  void _confirmSheet({
    required IconData icon,
    required String title,
    required String message,
    required String confirmLabel,
    required VoidCallback onConfirm,
  }) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: AppIconBadge(
                  icon,
                  size: 56,
                  color: cs.onErrorContainer,
                  background: cs.errorContainer,
                ),
              ),
              AppSpacing.vGap16,
              Text(
                title,
                textAlign: TextAlign.center,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              AppSpacing.vGap8,
              Text(
                message,
                textAlign: TextAlign.center,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.cancel,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                  AppSpacing.hGap12,
                  Expanded(
                    child: AppButton(
                      label: confirmLabel,
                      variant: AppButtonVariant.danger,
                      onPressed: () {
                        Navigator.pop(ctx);
                        onConfirm();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _linkAccount(String provider) async {
    final l10n = AppLocalizations.of(context)!;
    final providerName = _getProviderName(provider);
    final baseUrl = Environment<AppConfig>.instance().config.url;

    // Check localhost (dev environment)
    if (baseUrl.contains('127.0.0.1') || baseUrl.contains('localhost')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.linkOnlyProduction(providerName))),
      );
      return;
    }

    try {
      if (baseUrl.isEmpty) {
        throw Exception(l10n.serverNotConfigured);
      }

      // OAuth link endpoint
      final oauthUrl = '$baseUrl/api/auth/oauth/$provider?mode=link';
      final uri = Uri.parse(oauthUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception(l10n.cannotOpenBrowser);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cannotLink(providerName)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
