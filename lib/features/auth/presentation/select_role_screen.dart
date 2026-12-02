import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/bloc/select_role/select_role_cubit.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/auth_form_card.dart';
import 'package:study/features/auth/presentation/widgets/auth_layout.dart';
import 'package:study/features/auth/presentation/widgets/role_option_tile.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/routes/router.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_button.dart';

class SelectRoleScreen extends StatefulWidget {
  const SelectRoleScreen({super.key});

  @override
  State<SelectRoleScreen> createState() => _SelectRoleScreenState();
}

class _SelectRoleScreenState extends State<SelectRoleScreen> {
  late final SelectRoleCubit _selectRoleCubit;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectRoleCubit = SelectRoleCubit(
      authRepository: context.read<AuthRepository>(),
    )..loadRoles();
  }

  @override
  void dispose() {
    _selectRoleCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider.value(
      value: _selectRoleCubit,
      child: Scaffold(
        backgroundColor: authBackdropColors(context).bg,
        body: AuthBody(
          // Không có AppBar nên chừa thêm khoảng trên
          header: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xl),
            child: AuthHeroTitle(
              title: l10n.selectRoleTitle,
              subtitle: l10n.authSelectRoleListSubtitle,
            ),
          ),
          sheet: AuthFormCard(
            child: BlocBuilder<SelectRoleCubit, SelectRoleState>(
              builder: (context, state) {
                return switch (state) {
                  SelectRoleInitial() || SelectRoleLoading() => const Padding(
                    padding: AppSpacing.paddingXxl,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  SelectRoleLoaded(:final roles) => _buildContent(
                    context,
                    roles,
                  ),
                  SelectRoleFailure(:final message, :final unexpected) =>
                    _buildError(
                      context,
                      unexpected ? l10n.errorGeneric(message) : message,
                    ),
                };
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<RoleModel> roles) {
    if (roles.isEmpty) return const SizedBox.shrink();
    // Roles reload có thể ngắn hơn index cũ
    final index = _currentIndex.clamp(0, roles.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < roles.length; i++) ...[
          if (i > 0) AppSpacing.vGap12,
          RoleOptionTile(
            role: roles[i],
            isSelected: i == index,
            onTap: () => setState(() => _currentIndex = i),
          ),
        ],
        AppSpacing.vGap24,
        _buildContinueButton(context, roles[index]),
        AppSpacing.vGap16,
        _buildLoginLink(context),
      ],
    );
  }

  Widget _buildContinueButton(BuildContext context, RoleModel currentRole) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = NavigationService.of(context);
    final label =
        currentRole.displayName ?? RoleUtils.labelOf(context, currentRole.name);

    return AppButton(
      key: const Key('select_role_continue'),
      label: l10n.continueWithRole(label),
      trailingIcon: Icons.arrow_forward_rounded,
      onPressed: () {
        navigator.navigateTo(Routes.registerForm, {'role': currentRole});
      },
    );
  }

  Widget _buildLoginLink(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${l10n.alreadyHaveAccount} ',
          style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.login,
            style: tt.labelLarge?.copyWith(color: cs.primary),
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 48, color: cs.error),
          AppSpacing.vGap16,
          Text(
            message,
            style: tt.bodyMedium?.copyWith(color: cs.error),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGap24,
          AppButton(
            label: l10n.tryAgainButton,
            icon: Icons.refresh,
            variant: AppButtonVariant.secondary,
            onPressed: _selectRoleCubit.loadRoles,
          ),
        ],
      ),
    );
  }
}
