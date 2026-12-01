import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/account/presentation/shared_account_content.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/absence_requests/teacher_absence_requests_screen.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_messages_screen.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_earnings_screen.dart';
import 'package:study/features/teacher/presentation/leave/teacher_leave_list_screen.dart';
import 'package:study/features/teacher/presentation/profile/teacher_professional_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_students_screen.dart';
import 'package:study/features/teacher/presentation/courses/teacher_courses_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/theme/theme.dart';

/// Teacher hub menu - replaces simple profile tab
class TeacherHubScreen extends StatelessWidget {
  const TeacherHubScreen({
    super.key,
    required this.api,
    this.leaveApi,
    this.organizationId,
    required this.workplaceLabel,
    this.greetingName,
  });

  final TeacherApi api;
  final TeacherApi? leaveApi;
  final String? organizationId;
  final String workplaceLabel;
  final String? greetingName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: cs.surface,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        children: [
          // Header: Avatar + name + workplace
          _buildHeader(context, cs, tt),

          // QUẢN LÝ section
          const TeacherSectionTitle(title: 'Quản lý'),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                TeacherActionTile(
                  icon: Icons.mail_outline,
                  title: 'Tin nhắn',
                  subtitle: 'Trao đổi với học viên',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherMessagesScreen(api: api),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.event_busy_outlined,
                  title: 'Đơn xin vắng',
                  subtitle: 'Duyệt đơn của học viên',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherAbsenceRequestsScreen(api: api),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.people_outline,
                  title: 'Tra cứu học viên',
                  subtitle: 'Tìm kiếm thông tin học viên',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherStudentsScreen(api: api),
                  ),
                ),
              ],
            ),
          ),

          // TÀI CHÍNH section
          const TeacherSectionTitle(title: 'Tài chính'),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                TeacherActionTile(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Ví & thu nhập',
                  subtitle: 'Quản lý tài chính cá nhân',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherEarningsScreen(api: api),
                  ),
                ),
              ],
            ),
          ),

          // CÁ NHÂN section
          const TeacherSectionTitle(title: 'Cá nhân'),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                // Khóa học - chỉ hiện khi workplace = Cá nhân
                if (organizationId == null)
                  TeacherActionTile(
                    icon: Icons.auto_stories_outlined,
                    title: 'Khóa học của tôi',
                    subtitle: 'Xem giáo trình và trạng thái xét duyệt',
                    onTap: () => teacherPush<void>(
                      context,
                      TeacherCoursesScreen(api: api),
                    ),
                  ),
                TeacherActionTile(
                  icon: Icons.assignment_ind_outlined,
                  title: 'Hồ sơ chuyên môn',
                  subtitle: 'Thông tin giảng dạy và kinh nghiệm',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherProfessionalScreen(api: api),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.edit_calendar_outlined,
                  title: 'Đơn xin nghỉ (của tôi)',
                  subtitle: 'Quản lý đơn xin nghỉ phép',
                  onTap: () => teacherPush<void>(
                    context,
                    TeacherLeaveListScreen(
                      api: leaveApi ?? api,
                      organizationId: organizationId,
                      workplaceLabel: workplaceLabel,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Settings & Logout
          const TeacherSectionTitle(title: 'Khác'),
          TeacherSurface(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                TeacherActionTile(
                  icon: Icons.settings_outlined,
                  title: 'Cài đặt tài khoản',
                  subtitle: 'Bảo mật, thông báo, giao diện',
                  onTap: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const SharedAccountContent(),
                    ),
                  ),
                ),
                TeacherActionTile(
                  icon: Icons.logout_outlined,
                  title: 'Đăng xuất',
                  subtitle: 'Thoát khỏi tài khoản hiện tại',
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    ColorScheme cs,
    TextTheme tt,
  ) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final name = greetingName ?? user?.fullName ?? 'Giảng viên';
        final avatarUrl = user?.avatarUrl;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: cs.primaryContainer,
                backgroundImage:
                    avatarUrl != null ? NetworkImage(avatarUrl) : null,
                child: avatarUrl == null
                    ? Icon(
                        Icons.person,
                        size: 32,
                        color: cs.onPrimaryContainer,
                      )
                    : null,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.work_outline,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            workplaceLabel,
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<AuthBloc>().add(AuthLoggedOut());
    }
  }
}
