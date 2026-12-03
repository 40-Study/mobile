import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/login_failure_message.dart';
import 'package:study/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:study/features/auth/presentation/widgets/auth_layout.dart';
import 'package:study/features/auth/presentation/widgets/role_option_tile.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_button.dart';

class LoginRolePickerScreen extends StatefulWidget {
  const LoginRolePickerScreen({
    super.key,
    required this.sessionToken,
    required this.roles,
  });

  final String sessionToken;
  final List<RoleModel> roles;

  @override
  State<LoginRolePickerScreen> createState() => _LoginRolePickerScreenState();
}

class _LoginRolePickerScreenState extends State<LoginRolePickerScreen> {
  late final LoginBloc _loginBloc;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loginBloc = LoginBloc(
      authRepository: context.read<AuthRepository>(),
      deviceInfoHelper: DeviceInfoHelper(context.read<AuthStorage>()),
    );
  }

  @override
  void dispose() {
    _loginBloc.close();
    super.dispose();
  }

  void _onRoleSelected(RoleModel role) {
    _loginBloc.add(
      LoginRoleSelected(
        sessionToken: widget.sessionToken,
        roleId: role.id,
        roleType: role.type ?? 'system',
        organizationId: role.organizationId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigator = NavigationService.of(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _loginBloc,
      child: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            context.read<AuthBloc>().add(AuthLoggedIn(state.response));
            Future<void>.delayed(const Duration(milliseconds: 100), () {
              if (!mounted) return;
              navigator.pushAndRemoveAll(Routes.app);
            });
          } else if (state is LoginRoleUnsupported) {
            // Pending session đã bị server tiêu thụ → về login thay vì cho chọn lại
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.authOrgRoleUnsupported,
                ),
              ),
            );
            navigator.pushAndRemoveAll(Routes.login);
          } else if (state is LoginFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  loginFailureMessage(AppLocalizations.of(context)!, state),
                ),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              ),
            );
          }
        },
        child: Scaffold(
          backgroundColor: authBackdropColors(context).bg,
          body: AuthBody(
            // Không có AppBar nên chừa thêm khoảng trên
            header: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: AuthHeroTitle(
                title: l10n.chooseProfileTitle,
                subtitle: l10n.chooseProfileSubtitle,
              ),
            ),
            sheet: AuthFormCard(
              child: BlocBuilder<LoginBloc, LoginState>(
                builder: (context, state) {
                  final busy = state is LoginInProgress;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < widget.roles.length; i++) ...[
                        if (i > 0) AppSpacing.vGap12,
                        RoleOptionTile(
                          role: widget.roles[i],
                          isSelected: i == _currentIndex,
                          // Khoá đổi profile khi đang gửi request
                          onTap: busy
                              ? () {}
                              : () => setState(() => _currentIndex = i),
                        ),
                      ],
                      AppSpacing.vGap24,
                      _buildContinueButton(context, busy: busy),
                      AppSpacing.vGap8,
                      _buildSwitchAccountLink(context),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton(BuildContext context, {required bool busy}) {
    final l10n = AppLocalizations.of(context)!;
    final currentRole = widget.roles[_currentIndex];

    return AppButton(
      key: const Key('login_role_continue'),
      label: l10n.loginWithThisProfile,
      trailingIcon: Icons.arrow_forward_rounded,
      loading: busy,
      onPressed: () => _onRoleSelected(currentRole),
    );
  }

  Widget _buildSwitchAccountLink(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return TextButton(
      onPressed: () {
        context.read<AuthBloc>().add(AuthLoggedOut());
        Navigator.of(context).pop();
      },
      child: Text(
        '${l10n.logout} & ${l10n.switchProfile}',
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: cs.primary),
      ),
    );
  }
}
