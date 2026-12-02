import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:study/constants/durations.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/auth_animation_cubit.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/device_info_helper.dart';
import 'package:study/features/auth/presentation/utils/login_failure_message.dart';
import 'package:study/features/auth/presentation/utils/validators.dart';
import 'package:study/features/auth/presentation/widgets/auth_animated_submit_button.dart';
import 'package:study/features/auth/presentation/widgets/auth_animations.dart';
import 'package:study/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:study/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:study/features/auth/presentation/widgets/login_bear.dart';
import 'package:study/features/auth/presentation/widgets/oauth_button.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  late final LoginBloc _loginBloc;
  final _animCubit = AuthAnimationCubit();
  final _bearKey = GlobalKey<AuthBearState>();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _loginBloc = LoginBloc(
      authRepository: context.read<AuthRepository>(),
      deviceInfoHelper: DeviceInfoHelper(context.read<AuthStorage>()),
    );
    _animCubit.startEntrance();
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _loginBloc.close();
    _animCubit.close();
    super.dispose();
  }

  void _onSubmit() {
    if (!_formKey.currentState!.validate()) return;
    _loginBloc.add(
      LoginSubmitted(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navigator = NavigationService.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _loginBloc),
        BlocProvider.value(value: _animCubit),
      ],
      child: Scaffold(
        backgroundColor: cs.surface,
        body: BlocListener<LoginBloc, LoginState>(
          listener: (context, state) {
            final anim = context.read<AuthAnimationCubit>();
            switch (state) {
              case LoginInProgress():
                anim.submit();
              case LoginSuccess(:final response):
                anim.succeed();
                _bearKey.currentState?.triggerSuccess();
                Future<void>.delayed(AppDurations.authSuccess, () {
                  if (!mounted) return;
                  context.read<AuthBloc>().add(AuthLoggedIn(response));
                  // Small delay to let AuthBloc process the event
                  Future<void>.delayed(AppDurations.authSuccessNavigate, () {
                    if (!mounted) return;
                    navigator.pushAndRemoveAll(Routes.app);
                  });
                });
              case LoginNeedsRoleSelection(:final sessionToken, :final roles):
                anim.succeed();
                _bearKey.currentState?.triggerSuccess();
                Future<void>.delayed(AppDurations.authRolePickerDelay, () {
                  if (!mounted) return;
                  navigator.navigateTo(Routes.loginRolePicker, {
                    'sessionToken': sessionToken,
                    'roles': roles,
                  });
                });
              case LoginNeedsRoleRegistration(:final sessionToken):
                anim.succeed();
                _bearKey.currentState?.triggerSuccess();
                Future<void>.delayed(AppDurations.authRolePickerDelay, () {
                  if (!mounted) return;
                  navigator.navigateTo(Routes.roleRegistration, {
                    'sessionToken': sessionToken,
                  });
                });
              case LoginRoleUnsupported():
                anim.fail();
                _bearKey.currentState?.triggerFail();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.authOrgRoleUnsupported)),
                );
              case LoginFailure():
                anim.fail();
                _bearKey.currentState?.triggerFail();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loginFailureMessage(l10n, state))),
                );
              case LoginInitial():
                break;
            }
          },
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Transform.translate(
                      offset: const Offset(0, 40),
                      child: AuthBear(
                        key: _bearKey,
                        emailFocus: _emailFocus,
                        passwordFocusNodes: [_passwordFocus],
                        emailController: _emailCtrl,
                      ),
                    ),
                    AuthFormCard(
                      child: Form(
                        key: _formKey,
                        child: StaggeredColumn(
                          animate: false,
                          spacing: 12,
                          children: [
                            Column(
                              children: [
                                Text(
                                  l10n.loginTitle,
                                  style: tt.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                AppSpacing.vGap4,
                                Text(
                                  l10n.loginSubtitle,
                                  style: tt.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                            AuthTextField(
                              key: const Key('login_email'),
                              controller: _emailCtrl,
                              focusNode: _emailFocus,
                              label: l10n.emailLabel,
                              hint: l10n.emailHint,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              validator: (v) => AuthValidators.email(l10n, v),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                AuthTextField(
                                  key: const Key('login_password'),
                                  controller: _passwordCtrl,
                                  focusNode: _passwordFocus,
                                  label: l10n.passwordLabel,
                                  hint: l10n.passwordHint,
                                  textInputAction: TextInputAction.done,
                                  isObscured: _obscure,
                                  onToggleObscure: () {
                                    setState(() => _obscure = !_obscure);
                                  },
                                  validator: (v) =>
                                      AuthValidators.password(l10n, v),
                                ),
                                TextButton(
                                  key: const Key('login_forgot_password'),
                                  onPressed: () => navigator.navigateTo(
                                    Routes.forgotPassword,
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    l10n.forgotPassword,
                                    style: tt.bodyMedium?.copyWith(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AuthAnimatedSubmitButton<LoginBloc, LoginState>(
                              key: const Key('login_submit'),
                              label: l10n.loginButton,
                              isLoading: (state) => state is LoginInProgress,
                              onPressed: _onSubmit,
                            ),
                            // Wrap để xuống dòng khi màn hẹp / text scale lớn
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  '${l10n.dontHaveAccount} ',
                                  style: tt.bodyMedium?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                GestureDetector(
                                  key: const Key('login_register'),
                                  onTap: () =>
                                      navigator.navigateTo(Routes.selectRole),
                                  child: Text(
                                    l10n.register,
                                    style: tt.labelLarge?.copyWith(
                                      color: cs.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.vGap8,
                            // OAuth divider
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(color: cs.outlineVariant),
                                ),
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    child: Text(
                                      l10n.orContinueWith,
                                      textAlign: TextAlign.center,
                                      style: tt.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: cs.outlineVariant),
                                ),
                              ],
                            ),
                            AppSpacing.vGap4,
                            // OAuth buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                OAuthButton(
                                  provider: 'google',
                                  onTap: () => _loginWithOAuth('google'),
                                ),
                                AppSpacing.hGap12,
                                OAuthButton(
                                  provider: 'facebook',
                                  onTap: () => _loginWithOAuth('facebook'),
                                ),
                                AppSpacing.hGap12,
                                OAuthButton(
                                  provider: 'github',
                                  onTap: () => _loginWithOAuth('github'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _loginWithOAuth(String provider) async {
    final providerName = _getProviderName(provider);
    final l10n = AppLocalizations.of(context)!;
    final baseUrl = dotenv.get('BASE_URL', fallback: '');

    // Check if running on localhost (dev environment)
    if (baseUrl.contains('127.0.0.1') || baseUrl.contains('localhost')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authOAuthProductionOnly(providerName))),
      );
      return;
    }

    try {
      if (baseUrl.isEmpty) {
        throw Exception('Server chưa được cấu hình');
      }

      // OAuth endpoint: GET /api/auth/oauth/:provider
      final oauthUrl = '$baseUrl/api/auth/oauth/$provider';
      final uri = Uri.parse(oauthUrl);

      // Open URL in browser - backend will redirect to OAuth provider
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Không thể mở trình duyệt');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.authOAuthFailed(providerName)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  String _getProviderName(String provider) {
    return switch (provider.toLowerCase()) {
      'google' => 'Google',
      'facebook' => 'Facebook',
      'github' => 'GitHub',
      _ => provider,
    };
  }
}
