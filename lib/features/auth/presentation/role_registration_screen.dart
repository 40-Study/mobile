import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/role_registration/role_registration_cubit.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';
import 'package:study/utils/network_failure_text.dart';

/// Màn chọn vai trò đầu tiên sau login (tài khoản chưa có role).
class RoleRegistrationScreen extends StatefulWidget {
  const RoleRegistrationScreen({super.key, required this.sessionToken});

  final String sessionToken;

  @override
  State<RoleRegistrationScreen> createState() => _RoleRegistrationScreenState();
}

class _RoleRegistrationScreenState extends State<RoleRegistrationScreen> {
  late final RoleRegistrationCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = RoleRegistrationCubit(
      authRepository: context.read<AuthRepository>(),
      sessionToken: widget.sessionToken,
    )..loadRoles();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  // Chỉ ưu tiên message thật từ server; lỗi client map sang l10n
  String _errorText(AppLocalizations l10n, RoleRegistrationState state) {
    final failure = state.failure;
    if (failure case ServerFailure(:final message?) when message.isNotEmpty) {
      return message;
    }
    if (failure is NetworkFailure) return networkFailureText(l10n, failure);
    return switch (state.error) {
      RoleRegistrationError.loadFailed => l10n.authRoleLoadFailed,
      RoleRegistrationError.loginIncomplete => l10n.authLoginIncomplete,
      RoleRegistrationError.submitFailed => l10n.authRoleSelectFailed,
      null =>
        state.status == RoleRegistrationStatus.loadFailure
            ? l10n.authRoleLoadFailed
            : l10n.authRoleSelectFailed,
    };
  }

  void _onStateChanged(BuildContext context, RoleRegistrationState state) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = NavigationService.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (state.status) {
      case RoleRegistrationStatus.success:
        // Session đã lưu ở repository → AuthBloc đọc lại từ storage
        context.read<AuthBloc>().add(AuthStarted());
        navigator.pushAndRemoveAll(Routes.app);
      case RoleRegistrationStatus.sessionExpired:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.authRoleSessionExpired)),
        );
        navigator.pushAndRemoveAll(Routes.login);
      case RoleRegistrationStatus.submitFailure:
        messenger.showSnackBar(
          SnackBar(content: Text(_errorText(l10n, state))),
        );
      case RoleRegistrationStatus.initial:
      case RoleRegistrationStatus.loading:
      case RoleRegistrationStatus.loadFailure:
      case RoleRegistrationStatus.ready:
      case RoleRegistrationStatus.submitting:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<RoleRegistrationCubit, RoleRegistrationState>(
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: _onStateChanged,
        child: BlocSelector<RoleRegistrationCubit, RoleRegistrationState, bool>(
          selector: (state) => state.isLocked,
          builder: (context, locked) => PopScope(
            // Chặn rời màn khi đang submit, tránh request cũ ghi session mồ côi
            canPop: !locked,
            child: Scaffold(
              backgroundColor: cs.surface,
              body: SafeArea(
                child: Padding(
                  padding: AppSpacing.paddingHorizontalXl,
                  child: Column(
                    children: [
                      AppSpacing.vGap24,
                      Text(
                        l10n.authRoleRegistrationTitle,
                        style: tt.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.vGap4,
                      Text(
                        l10n.authRoleRegistrationSubtitle,
                        style: tt.bodySmall?.copyWith(color: cs.slate500),
                        textAlign: TextAlign.center,
                      ),
                      AppSpacing.vGap16,
                      Expanded(
                        child:
                            BlocBuilder<
                              RoleRegistrationCubit,
                              RoleRegistrationState
                            >(builder: _buildBody),
                      ),
                      AppSpacing.vGap12,
                      _buildSubmitButton(),
                      TextButton(
                        key: const Key('role-registration-switch-account'),
                        onPressed: locked
                            ? null
                            : () => NavigationService.of(
                                context,
                              ).pushAndRemoveAll(Routes.login),
                        child: Text(l10n.authSignInWithAnotherAccount),
                      ),
                      AppSpacing.vGap8,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RoleRegistrationState state) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    switch (state.status) {
      case RoleRegistrationStatus.initial:
      case RoleRegistrationStatus.loading:
        return Center(child: CircularProgressIndicator(color: cs.brandBlue));
      case RoleRegistrationStatus.loadFailure:
        return _Message(
          message: _errorText(l10n, state),
          actionLabel: l10n.tryAgainButton,
          onAction: _cubit.loadRoles,
        );
      case RoleRegistrationStatus.ready:
      case RoleRegistrationStatus.submitting:
      case RoleRegistrationStatus.submitFailure:
      case RoleRegistrationStatus.sessionExpired:
      case RoleRegistrationStatus.success:
        if (state.roles.isEmpty) {
          return _Message(
            message: l10n.authRoleRegistrationEmpty,
            actionLabel: l10n.tryAgainButton,
            onAction: _cubit.loadRoles,
          );
        }
        return ListView.separated(
          itemCount: state.roles.length,
          separatorBuilder: (_, _) => AppSpacing.vGap12,
          itemBuilder: (context, index) {
            final role = state.roles[index];
            return _RoleOption(
              role: role,
              selected: role.id == state.selectedRoleId,
              enabled: state.canEdit,
              onTap: () => _cubit.roleSelected(role.id),
            );
          },
        );
    }
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<RoleRegistrationCubit, RoleRegistrationState>(
      builder: (context, state) {
        final cs = Theme.of(context).colorScheme;
        final submitting =
            state.status == RoleRegistrationStatus.submitting ||
            state.status == RoleRegistrationStatus.success;
        final enabled = state.canEdit && state.selectedRoleId != null;
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            key: const Key('role-registration-submit'),
            onPressed: enabled ? _cubit.submitted : null,
            style: FilledButton.styleFrom(
              backgroundColor: cs.brandBlue,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
            ),
            child: submitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(AppLocalizations.of(context)!.authContinue),
          ),
        );
      },
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.role,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final RoleModel role;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final description = RoleUtils.descriptionOf(context, role.name);

    return Material(
      color: selected ? cs.blue50 : cs.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.borderMd,
        side: BorderSide(
          color: selected ? cs.brandBlue : cs.slate200,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        key: Key('role-option-${role.name}'),
        borderRadius: AppRadius.borderMd,
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Icon(RoleUtils.getIcon(role.name), color: cs.brandBlue),
              AppSpacing.hGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      RoleUtils.labelOf(context, role.name),
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      AppSpacing.vGap4,
                      Text(
                        description,
                        style: tt.bodySmall?.copyWith(color: cs.slate500),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? cs.brandBlue : cs.slate200,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          AppSpacing.vGap12,
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
