import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/utils/role_utils.dart';
import 'package:study/features/auth/presentation/widgets/widgets.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

class AddProfileScreen extends StatefulWidget {
  const AddProfileScreen({super.key});

  @override
  State<AddProfileScreen> createState() => _AddProfileScreenState();
}

class _AddProfileScreenState extends State<AddProfileScreen> {
  List<RoleModel> _allRoles = [];
  List<ProfileModel> _existingProfiles = [];
  bool _isLoading = true;
  bool _isAdding = false;
  bool _loadFailed = false;
  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _authRepository = context.read<AuthRepository>();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });

    try {
      // Load system roles and user profiles in parallel
      final results = await Future.wait([
        _authRepository.getSystemRoles(),
        _authRepository.getProfiles(),
      ]);

      setState(() {
        _allRoles = results[0] as List<RoleModel>;
        _existingProfiles = results[1] as List<ProfileModel>;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _loadFailed = true;
        _isLoading = false;
      });
    }
  }

  List<RoleModel> get _availableRoles {
    final existingRoleNames = _existingProfiles
        .map((p) => p.roleName.toUpperCase())
        .toSet();

    return _allRoles
        .where((r) => !existingRoleNames.contains(r.name.toUpperCase()))
        .toList();
  }

  Future<void> _addRole(RoleModel role) async {
    setState(() => _isAdding = true);

    try {
      await _authRepository.createProfile(systemRoleId: role.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(
                context,
              )!.authRoleAdded(RoleUtils.labelOf(context, role.name)),
            ),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAdding = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.addRoleError),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: cs.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: cs.surfaceContainerLowest,
        title: Text(l10n.selectRoleTitle),
      ),
      body: _buildBody(cs, tt, l10n),
    );
  }

  Widget _buildBody(ColorScheme cs, TextTheme tt, AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_loadFailed) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: cs.error),
            AppSpacing.vGap16,
            Text(l10n.authAddProfileLoadFailed, style: tt.bodyLarge),
            AppSpacing.vGap16,
            FilledButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.tryAgainButton),
            ),
          ],
        ),
      );
    }

    if (_availableRoles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_outline,
                  size: 64,
                  color: cs.primary,
                ),
              ),
              AppSpacing.vGap24,
              Text(
                l10n.authAddProfileAllRolesTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.vGap8,
              Text(
                l10n.authAddProfileAllRolesMessage,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vGap24,
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.goBack),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        ListView(
          padding: AppSpacing.paddingLg,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppSpacing.xl - 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    cs.primaryContainer,
                    cs.primaryContainer.withValues(alpha: 0.5),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.borderLg,
              ),
              child: Column(
                children: [
                  Icon(Icons.person_add_outlined, size: 48, color: cs.primary),
                  AppSpacing.vGap12,
                  Text(
                    l10n.authAddProfileHeaderTitle,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: cs.onPrimaryContainer,
                    ),
                  ),
                  AppSpacing.vGap4,
                  Text(
                    l10n.authAddProfileHeaderSubtitle,
                    style: tt.bodySmall?.copyWith(
                      color: cs.onPrimaryContainer.withValues(alpha: 0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            AppSpacing.vGap24,

            // Available roles
            Text(
              l10n.authAddProfileAvailableSection,
              style: tt.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            AppSpacing.vGap12,

            ..._availableRoles.map(
              (role) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AddProfileRoleCard(
                  role: role,
                  onTap: _isAdding ? null : () => _addRole(role),
                ),
              ),
            ),

            AppSpacing.vGap16,

            // Already have section
            if (_existingProfiles.isNotEmpty) ...[
              Text(
                l10n.authAddProfileExistingSection,
                style: tt.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              AppSpacing.vGap12,
              ..._existingProfiles.map(
                (profile) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AddProfileExistingCard(profile: profile),
                ),
              ),
            ],
          ],
        ),

        // Loading overlay
        if (_isAdding)
          Container(
            color: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.3),
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
