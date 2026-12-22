import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:study/bloc/locale/locale_cubit.dart';
import 'package:study/bloc/theme/app_theme.dart';
import 'package:study/bloc/theme/theme_cubit.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/account/presentation/privacy_settings_screen.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/presentation/children/open_manage_children.dart';
import 'package:study/features/parent/presentation/profile/widgets/settings_section.dart';
import 'package:study/features/student/bloc/notification_settings/notification_settings_cubit.dart';
import 'package:study/features/student/data/notification_settings/notification_settings_models.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/presentation/report/my_reports_screen.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/profile/teacher_reminders_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

// Chỉ giữ mục có tác dụng thật; autoplay/Wi-Fi chưa có nơi đọc giá trị nên ẩn.
// Thông báo: chỉ push_* (backend áp dụng khi gửi); email_* chưa gửi nên ẩn.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = _isTeacher(context);

    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: _FlatScope(
        flat: teacher,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            _SectionTitle(title: l10n.settingsAppearance),
            const _SettingsCard(
              children: [
                _ThemeTile(),
                _RowDivider(),
                _ThemeVariantTile(),
                _RowDivider(),
                _LanguageTile(),
              ],
            ),

            if (teacher) ...[
              _SectionTitle(title: l10n.settingsNotifications),
              _SettingsCard(
                children: [
                  _SettingsTile(
                    key: const Key('settings_teacher_notifications'),
                    icon: Icons.notifications_none_rounded,
                    title: l10n.settingsNotifications,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const NotificationSettingsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (diContainer.isRegistered<NotificationSettingsCubit>())
              BlocProvider(
                create: (_) => diContainer<NotificationSettingsCubit>()..load(),
                child: _NotificationSection(
                  teacher: teacher,
                  parent: _isParent(context),
                ),
              ),

            // Gia đình: học sinh liên kết phụ huynh, phụ huynh quản lý con
            if (!teacher) ...[
              _SectionTitle(title: l10n.settingsFamily),
              _SettingsCard(
                children: [
                  if (_isParent(context))
                    _SettingsTile(
                      key: const Key('settings_link_children'),
                      icon: Icons.family_restroom_rounded,
                      title: l10n.settingsLinkChildren,
                      onTap: () => openManageChildren(context),
                    )
                  else
                    _SettingsTile(
                      icon: Icons.family_restroom_rounded,
                      title: l10n.settingsFamilyLink,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FamilyLinkScreen(),
                        ),
                      ),
                    ),
                ],
              ),
            ],

            _SectionTitle(title: l10n.settingsOther),
            _SettingsCard(
              children: [
                // Quyền riêng tư: mọi vai trò (GET/PUT /preferences/privacy)
                _SettingsTile(
                  key: const Key('settings_privacy'),
                  icon: Icons.lock_outline_rounded,
                  title: l10n.privacySettings,
                  onTap: () => openPrivacySettings(context),
                ),
                const _RowDivider(),
                // Giáo viên: nhắc lịch dạy cấu hình ở màn riêng
                if (teacher) ...[
                  _SettingsTile(
                    key: const Key('settings_teacher_reminders'),
                    icon: Icons.alarm_rounded,
                    title: l10n.teacherRemindersTitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            TeacherRemindersScreen(api: TeacherApi()),
                      ),
                    ),
                  ),
                  const _RowDivider(),
                ],
                // Học viên: theo dõi báo cáo vi phạm đã gửi
                if (!teacher && !_isParent(context)) ...[
                  _SettingsTile(
                    key: const Key('settings_my_reports'),
                    icon: Icons.flag_outlined,
                    title: l10n.studentMyReportsTitle,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const MyReportsScreen(),
                      ),
                    ),
                  ),
                  const _RowDivider(),
                ],
                const _VersionTile(),
              ],
            ),
            AppSpacing.vGap24,
          ],
        ),
      ),
    );
  }
}

/// Cài đặt thông báo riêng (giáo viên): dòng phẳng + công tắc.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settingsNotifications),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: _FlatScope(
        flat: true,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            if (diContainer.isRegistered<NotificationSettingsCubit>())
              BlocProvider(
                create: (_) => diContainer<NotificationSettingsCubit>()..load(),
                child: _NotificationSection(
                  teacher: _isTeacher(context),
                  parent: _isParent(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Giáo viên: dòng phẳng, không khung card / ô icon (thiết kế GV).
class _FlatScope extends InheritedWidget {
  const _FlatScope({required this.flat, required super.child});
  final bool flat;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FlatScope>()?.flat ?? false;

  @override
  bool updateShouldNotify(_FlatScope old) => old.flat != flat;
}

bool _isTeacher(BuildContext context) {
  final state = context.read<AuthBloc?>()?.state;
  return state is AuthAuthenticated && state.isTeacher;
}

// FamilyLinkScreen là màn của học sinh; phụ huynh dùng Quản lý con
bool _isParent(BuildContext context) {
  final state = context.read<AuthBloc?>()?.state;
  return state is AuthAuthenticated && state.isParent;
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => SettingsGroupTitle(title);
}

/// Nhóm dòng trên bề mặt chung, viền mảnh.
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_FlatScope.of(context)) {
      return Material(
        type: MaterialType.transparency,
        child: Column(children: children),
      );
    }
    final radius = BorderRadius.circular(AppRadius.lg);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: cs.outlineVariant),
      ),
      // Material để ink splash của ListTile không bị nền che
      child: Material(
        color: cs.surfaceContainerLowest,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

/// Kẻ mảnh giữa các dòng, thụt theo icon.
class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: _FlatScope.of(context)
        ? AppSpacing.lg
        : AppSpacing.lg + 36 + AppSpacing.lg,
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

/// Icon dòng cài đặt trong ô nhạt trung tính.
class _LeadIcon extends StatelessWidget {
  const _LeadIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_FlatScope.of(context)) {
      return SizedBox(
        width: 24,
        child: Icon(icon, size: 22, color: cs.onSurfaceVariant),
      );
    }
    return AppIconBadge(
      icon,
      size: 36,
      color: cs.onSurfaceVariant,
      background: cs.surfaceContainerHighest,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListTile(
      minTileHeight: 56,
      leading: _LeadIcon(icon),
      title: Text(title, style: tt.titleSmall),
      // Giới hạn trailing để ListTile không assert khi text scale lớn
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Flexible(
                child: DefaultTextStyle.merge(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: trailing!,
                ),
              ),
            // Không có action thì không hiện chevron
            if (onTap != null) ...[
              AppSpacing.hGap8,
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant, size: 20),
            ],
          ],
        ),
      ),
      onTap: onTap,
    );
  }
}

// Công tắc push_* theo server; lỗi lưu → cubit đã hoàn tác, báo snackbar
class _NotificationSection extends StatelessWidget {
  const _NotificationSection({this.teacher = false, this.parent = false});

  // Giáo viên chỉ nhận loại course_update (kết quả duyệt khoá)
  final bool teacher;

  // Cảnh báo con mất tập trung chỉ phụ huynh có
  final bool parent;

  List<NotificationPushSetting> get _visible {
    if (teacher) return const [NotificationPushSetting.courseUpdates];
    return [
      for (final s in NotificationPushSetting.values)
        if (parent || s != NotificationPushSetting.childFocusAlerts) s,
    ];
  }

  static String _label(
    AppLocalizations l10n,
    NotificationPushSetting s,
  ) => switch (s) {
    NotificationPushSetting.courseUpdates => l10n.settingsNotifCourseUpdates,
    NotificationPushSetting.quizReminders => l10n.settingsNotifQuizReminders,
    NotificationPushSetting.promotions => l10n.settingsNotifPromotions,
    NotificationPushSetting.achievements => l10n.settingsNotifAchievements,
    NotificationPushSetting.streakReminders =>
      l10n.settingsNotifStreakReminders,
    NotificationPushSetting.childFocusAlerts =>
      l10n.settingsNotifChildFocusAlerts,
  };

  static IconData _icon(NotificationPushSetting s) => switch (s) {
    NotificationPushSetting.courseUpdates => Icons.menu_book_outlined,
    NotificationPushSetting.quizReminders => Icons.quiz_outlined,
    NotificationPushSetting.promotions => Icons.local_offer_outlined,
    NotificationPushSetting.achievements => Icons.emoji_events_outlined,
    NotificationPushSetting.streakReminders =>
      Icons.local_fire_department_outlined,
    NotificationPushSetting.childFocusAlerts => Icons.visibility_off_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return BlocConsumer<NotificationSettingsCubit, NotificationSettingsState>(
      listenWhen: (a, b) => a.saveFailureCount != b.saveFailureCount,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.settingsNotifSaveFailed))),
      builder: (context, state) {
        final settings = state.settings;
        final Widget body;
        if (state.status == NotificationSettingsStatus.failure) {
          body = _SettingsCard(
            children: [
              ListTile(
                key: const Key('settings_notif_error'),
                leading: _FlatScope.of(context)
                    ? Icon(Icons.error_outline, color: cs.error)
                    : AppIconBadge(
                        Icons.error_outline,
                        size: 36,
                        color: cs.onErrorContainer,
                        background: cs.errorContainer,
                      ),
                title: Text(
                  l10n.settingsNotifLoadFailed(
                    _failureText(l10n, state.loadFailure),
                  ),
                  style: tt.bodyMedium,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                  ),
                  child: TextButton(
                    key: const Key('settings_notif_retry'),
                    onPressed: () =>
                        context.read<NotificationSettingsCubit>().load(),
                    child: Text(l10n.tryAgainButton),
                  ),
                ),
              ),
            ],
          );
        } else if (settings == null) {
          body = const _SettingsCard(
            children: [
              Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: CircularProgressIndicator(
                    key: Key('settings_notif_loading'),
                  ),
                ),
              ),
            ],
          );
        } else {
          final cubit = context.read<NotificationSettingsCubit>();
          body = _SettingsCard(
            children: [
              for (final (i, s) in _visible.indexed) ...[
                if (i > 0) const _RowDivider(),
                ListTile(
                  key: Key('settings_notif_${s.apiKey}'),
                  minTileHeight: 56,
                  leading: _LeadIcon(_icon(s)),
                  title: Text(
                    teacher
                        ? l10n.teacherSettingsCourseReview
                        : _label(l10n, s),
                    style: tt.titleSmall,
                  ),
                  subtitle: s == NotificationPushSetting.childFocusAlerts
                      ? Text(
                          l10n.settingsNotifChildFocusAlertsHint,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        )
                      : null,
                  trailing: Switch.adaptive(
                    value: settings[s],
                    onChanged: (v) => cubit.toggle(s, v),
                  ),
                  onTap: () => cubit.toggle(s, !settings[s]),
                ),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle(title: l10n.settingsNotifications),
            body,
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xs,
                AppSpacing.sm,
                AppSpacing.xs,
                0,
              ),
              child: Text(
                l10n.settingsNotifNote,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        );
      },
    );
  }

  static String _failureText(AppLocalizations l10n, Failure? failure) =>
      switch (failure) {
        final NetworkFailure f => networkFailureText(l10n, f),
        UnauthorizedFailure() => l10n.studentSessionExpired,
        _ => l10n.errorUnknown,
      };
}

// Version thật từ package_info (version + build number)
class _VersionTile extends StatefulWidget {
  const _VersionTile();

  @override
  State<_VersionTile> createState() => _VersionTileState();
}

class _VersionTileState extends State<_VersionTile> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return _SettingsTile(
          key: const Key('settings_version'),
          icon: Icons.info_outline,
          title: l10n.settingsVersion,
          trailing: info == null
              ? null
              : Text(
                  info.buildNumber.isEmpty
                      ? info.version
                      : l10n.studentW2AppVersion(
                          info.version,
                          info.buildNumber,
                        ),
                  style: tt.bodySmall,
                ),
        );
      },
    );
  }
}

// Chọn ngôn ngữ app: theo máy / Tiếng Việt / English
class _LanguageTile extends StatelessWidget {
  const _LanguageTile();

  static String label(AppLocalizations l10n, String? code) => switch (code) {
    'vi' => l10n.settingsLanguageVietnamese,
    'en' => l10n.settingsLanguageEnglish,
    _ => l10n.settingsLanguageSystem,
  };

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final code = context.watch<LocaleCubit>().state?.languageCode;

    return _SettingsTile(
      key: const Key('settings_language'),
      icon: Icons.language,
      title: l10n.settingsLanguage,
      trailing: Text(label(l10n, code), style: tt.bodySmall),
      onTap: () => _pick(context, code),
    );
  }

  Future<void> _pick(BuildContext context, String? current) async {
    final cubit = context.read<LocaleCubit>();
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        // '' = theo máy (showModalBottomSheet trả null khi đóng sheet)
        final options = ['', ...kSelectableLanguageCodes];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in options)
                ListTile(
                  key: Key(
                    'settings_language_${option.isEmpty ? 'system' : option}',
                  ),
                  title: Text(label(l10n, option.isEmpty ? null : option)),
                  trailing: (current ?? '') == option
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    await cubit.setLanguageCode(picked.isEmpty ? null : picked);
  }
}

// Chọn chủ đề theo mùa (cổ điển, đông, xuân, hè, thu), áp dụng ngay
class _ThemeVariantTile extends StatelessWidget {
  const _ThemeVariantTile();

  static String label(AppLocalizations l10n, AppThemeVariant variant) =>
      switch (variant) {
        AppThemeVariant.classic => l10n.themeVariantClassic,
        AppThemeVariant.winter => l10n.themeVariantWinter,
        AppThemeVariant.spring => l10n.themeVariantSpring,
        AppThemeVariant.summer => l10n.themeVariantSummer,
        AppThemeVariant.autumn => l10n.themeVariantAutumn,
      };

  static String hint(AppLocalizations l10n, AppThemeVariant variant) =>
      switch (variant) {
        AppThemeVariant.classic => l10n.themeVariantClassicHint,
        AppThemeVariant.winter => l10n.themeVariantWinterHint,
        AppThemeVariant.spring => l10n.themeVariantSpringHint,
        AppThemeVariant.summer => l10n.themeVariantSummerHint,
        AppThemeVariant.autumn => l10n.themeVariantAutumnHint,
      };

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final variant = context.watch<ThemeCubit>().state.variant;

    return _SettingsTile(
      key: const Key('settings_theme_variant'),
      icon: Icons.palette_outlined,
      title: l10n.settingsThemeVariant,
      trailing: Text(label(l10n, variant), style: tt.bodySmall),
      onTap: () => _pick(context, variant),
    );
  }

  Future<void> _pick(BuildContext context, AppThemeVariant current) async {
    final cubit = context.read<ThemeCubit>();
    final picked = await showModalBottomSheet<AppThemeVariant>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        final tt = Theme.of(sheetContext).textTheme;
        final cs = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.settingsThemeVariant, style: tt.titleLarge),
                AppSpacing.vGap4,
                Text(
                  l10n.settingsThemeVariantHint,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
                AppSpacing.vGap16,
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = AppSpacing.md;
                    final width = (constraints.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final option in AppThemeVariant.values)
                          SizedBox(
                            width: width,
                            child: _ThemeVariantCard(
                              key: Key('settings_theme_variant_${option.name}'),
                              variant: option,
                              title: label(l10n, option),
                              hint: hint(l10n, option),
                              selected: option == current,
                              onTap: () => Navigator.pop(sheetContext, option),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || picked == current) return;
    await cubit.setVariant(picked);
  }
}

/// Thẻ xem trước một chủ đề: dải trời + 3 chấm màu + tên.
class _ThemeVariantCard extends StatelessWidget {
  const _ThemeVariantCard({
    super.key,
    required this.variant,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final AppThemeVariant variant;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final base = cs.brightness == Brightness.dark
        ? MaterialTheme.darkScheme()
        : MaterialTheme.lightScheme();
    final preview = SeasonalPalettes.apply(variant, base);
    final decor = SeasonDecor.of(variant, cs.brightness);
    final dots = [
      preview.primary,
      preview.secondary,
      decor?.particle ?? preview.tertiary,
    ];

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: cs.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderLg,
          side: BorderSide(
            color: selected ? preview.primary : cs.outline,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: decor == null ? preview.primaryContainer : null,
                  gradient: decor?.skyGradient,
                ),
                child: SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final color in dots) ...[
                          Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: cs.surfaceContainerLowest,
                                width: 2,
                              ),
                            ),
                          ),
                          AppSpacing.hGap4,
                        ],
                        const Spacer(),
                        if (selected)
                          Icon(
                            Icons.check_circle_rounded,
                            color: preview.primary,
                            size: AppIconSize.md,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: tt.titleSmall),
                    Text(
                      hint,
                      style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Chọn giao diện: theo hệ thống / sáng / tối
class _ThemeTile extends StatelessWidget {
  const _ThemeTile();

  static String label(AppLocalizations l10n, AppThemeMode mode) =>
      switch (mode) {
        AppThemeMode.system => l10n.settingsThemeSystem,
        AppThemeMode.light => l10n.settingsThemeLight,
        AppThemeMode.dark => l10n.settingsThemeDark,
      };

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final mode = context.watch<ThemeCubit>().state.mode;

    return _SettingsTile(
      key: const Key('settings_theme'),
      icon: Theme.of(context).brightness == Brightness.dark
          ? Icons.dark_mode
          : Icons.light_mode,
      title: l10n.settingsTheme,
      trailing: Text(label(l10n, mode), style: tt.bodySmall),
      onTap: () => _pick(context, mode),
    );
  }

  Future<void> _pick(BuildContext context, AppThemeMode current) async {
    final cubit = context.read<ThemeCubit>();
    final picked = await showModalBottomSheet<AppThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext)!;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in const [
                AppThemeMode.system,
                AppThemeMode.light,
                AppThemeMode.dark,
              ])
                ListTile(
                  key: Key('settings_theme_${option.name}'),
                  title: Text(label(l10n, option)),
                  trailing: current == option
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, option),
                ),
            ],
          ),
        );
      },
    );
    if (picked == null || picked == current) return;
    await cubit.setThemeMode(picked);
  }
}
