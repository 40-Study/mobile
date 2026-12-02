import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/constants/durations.dart';
import 'package:study/features/auth/bloc/auth_animation_cubit.dart';
import 'package:study/features/auth/bloc/register/register_bloc.dart';
import 'package:study/features/auth/presentation/utils/otp_countdown_mixin.dart';
import 'package:study/features/auth/presentation/widgets/auth_animated_submit_button.dart';
import 'package:study/features/auth/presentation/widgets/auth_animations.dart';
import 'package:study/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:study/features/auth/presentation/widgets/auth_layout.dart';
import 'package:study/features/auth/presentation/widgets/otp_boxes.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';

class RegisterOtpScreen extends StatefulWidget {
  const RegisterOtpScreen({super.key});

  @override
  State<RegisterOtpScreen> createState() => _RegisterOtpScreenState();
}

class _RegisterOtpScreenState extends State<RegisterOtpScreen>
    with OtpCountdownMixin {
  final _otpKey = GlobalKey<OtpBoxesState>();
  late final RegisterBloc _registerBloc;
  final _animCubit = AuthAnimationCubit();
  String _otp = '';

  @override
  void initState() {
    super.initState();
    _registerBloc = RegisterBloc(
      authRepository: context.read<AuthRepository>(),
    );
    _animCubit.startEntrance();
    startCountdown();
  }

  @override
  void dispose() {
    _registerBloc.close();
    _animCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigator = NavigationService.of(context);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is! Map<String, dynamic>) {
      return Scaffold(body: Center(child: Text(l10n.errorUnknown)));
    }

    final email = args['email'] as String;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _registerBloc),
        BlocProvider.value(value: _animCubit),
      ],
      child: Scaffold(
        backgroundColor: authBackdropColors(context).bg,
        appBar: AuthAppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: BlocListener<RegisterBloc, RegisterState>(
          listener: (context, state) {
            final anim = context.read<AuthAnimationCubit>();
            switch (state) {
              case RegisterInProgress():
                anim.submit();
              case RegisterSuccess():
                anim.succeed();
                Future<void>.delayed(AppDurations.authRegisterSuccess, () {
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l10n.registerButton)));
                  navigator.pushAndRemoveAll(Routes.login);
                });
              case RegisterOTPSent():
                anim.entranceComplete();
                startCountdown();
                _otpKey.currentState?.clear();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l10n.resendOtp)));
              case RegisterFailure(:final message):
                anim.fail();
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
              case RegisterInitial():
                break;
            }
          },
          child: AuthBody(
            safeTop: false,
            header: AuthHeroTitle(
              title: l10n.otpTitle,
              subtitle: l10n.otpSubtitle(email),
            ),
            sheet: AuthFormCard(
              child: StaggeredColumn(
                animate: _animCubit.state.shouldAnimate,
                spacing: 20,
                onComplete: _animCubit.entranceComplete,
                children: [
                  OtpBoxes(key: _otpKey, onCompleted: (otp) => _otp = otp),
                  // Pill hết hạn + gửi lại cùng hàng, xuống dòng khi hẹp
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: isCountdownActive
                              ? cs.primaryContainer
                              : cs.errorContainer,
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 16,
                              color: isCountdownActive
                                  ? cs.onPrimaryContainer
                                  : cs.onErrorContainer,
                            ),
                            const SizedBox(width: AppSpacing.xs + 2),
                            Text(
                              l10n.authOtpExpiresIn(countdownText),
                              style: tt.labelLarge?.copyWith(
                                color: isCountdownActive
                                    ? cs.onPrimaryContainer
                                    : cs.onErrorContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: isCountdownActive
                            ? null
                            : () {
                                context.read<RegisterBloc>().add(
                                  RegisterOTPResent(
                                    email: email,
                                    password: args['password'] as String,
                                    confirmPassword:
                                        args['confirmPassword'] as String,
                                    userName: args['userName'] as String,
                                    fullName: args['fullName'] as String?,
                                  ),
                                );
                              },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Align(
                            widthFactor: 1,
                            child: Text(
                              isCountdownActive
                                  ? l10n.resendOtpIn(countdownText)
                                  : l10n.resendOtp,
                              style: tt.labelLarge?.copyWith(
                                color: isCountdownActive
                                    ? cs.onSurfaceVariant
                                    : cs.primary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.vGap8,
                  AuthAnimatedSubmitButton<RegisterBloc, RegisterState>(
                    key: const Key('register_otp_submit'),
                    label: l10n.verifyButton,
                    isLoading: (state) => state is RegisterInProgress,
                    onPressed: () {
                      context.read<RegisterBloc>().add(
                        RegisterOTPSubmitted(email: email, otp: _otp),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
