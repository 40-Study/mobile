import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/student_profile.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_surface.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_empty_state.dart';
import 'package:study/theme/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class TeacherStudentDetailScreen extends StatefulWidget {
  const TeacherStudentDetailScreen({
    super.key,
    required this.api,
    required this.studentId,
  });

  final TeacherApi api;
  final String studentId;

  @override
  State<TeacherStudentDetailScreen> createState() =>
      _TeacherStudentDetailScreenState();
}

class _TeacherStudentDetailScreenState
    extends State<TeacherStudentDetailScreen> {
  bool _busy = false;

  Future<StudentProfile?> _loadStudent() async {
    final rows = await teacherAllPages(
      widget.api,
      '/teachers/me/students',
      'students',
    );
    final students = groupStudents(rows);
    return students.where((s) => s.id == widget.studentId).firstOrNull;
  }

  Future<void> _openConversation(StudentProfile student) async {
    setState(() => _busy = true);
    try {
      final item = teacherMap(
        await widget.api.post(
          '/conversations/direct',
          data: {'user_id': student.id},
        ),
      );
      if (!mounted) return;
      await teacherPush<void>(
        context,
        TeacherConversationScreen(
          api: widget.api,
          conversationId: '${item['id']}',
          title: student.name,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _callPhone(String phone) async {
    final phoneNumber = phone.replaceAll(RegExp(r'\s+'), '');
    final uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể gọi điện')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ học viên')),
      body: TeacherAsyncView<StudentProfile?>(
        load: _loadStudent,
        builder: (context, student) {
          if (student == null) {
            return const TeacherEmptyState(
              icon: Icons.person_off_outlined,
              title: 'Không tìm thấy học viên',
              subtitle: 'Học viên không tồn tại hoặc bạn không có quyền xem',
            );
          }
          return _StudentDetailBody(
            student: student,
            busy: _busy,
            onMessage: () => _openConversation(student),
            onCallParent: student.parentPhone != null
                ? () => _callPhone(student.parentPhone!)
                : null,
          );
        },
      ),
    );
  }
}

class _StudentDetailBody extends StatelessWidget {
  const _StudentDetailBody({
    required this.student,
    required this.busy,
    required this.onMessage,
    this.onCallParent,
  });

  final StudentProfile student;
  final bool busy;
  final VoidCallback onMessage;
  final VoidCallback? onCallParent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return ListView(
      padding: AppSpacing.paddingLg,
      children: [
        // Header card
        TeacherSurface(
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: cs.primaryContainer,
                    child: Text(
                      student.initials,
                      style: tt.headlineSmall?.copyWith(
                        color: cs.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AppSpacing.hGap16,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: tt.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        AppSpacing.vGap4,
                        Text(
                          student.studentId != null
                              ? 'Mã: ${student.studentId}'
                              : 'Chưa có mã học viên',
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: student.status),
                ],
              ),
              AppSpacing.vGap16,
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: busy ? null : onMessage,
                      icon: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.message_outlined, size: 18),
                      label: const Text('Nhắn tin'),
                    ),
                  ),
                  if (onCallParent != null) ...[
                    AppSpacing.hGap12,
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCallParent,
                        icon: const Icon(Icons.phone_outlined, size: 18),
                        label: const Text('Gọi phụ huynh'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        AppSpacing.vGap16,

        // Thông tin phụ huynh
        TeacherSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.family_restroom_outlined,
                      size: 20, color: cs.primary),
                  AppSpacing.hGap8,
                  Text(
                    'Phụ huynh liên hệ',
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              AppSpacing.vGap12,
              _InfoRow(
                label: 'Tên',
                value: student.parentName ?? 'Chưa cập nhật',
              ),
              AppSpacing.vGap8,
              _InfoRow(
                label: 'Số điện thoại',
                value: student.parentPhone ?? 'Chưa cập nhật',
                isPhone: student.parentPhone != null,
                onTap: onCallParent,
              ),
            ],
          ),
        ),
        AppSpacing.vGap16,

        // Danh sách lớp học
        TeacherSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.school_outlined, size: 20, color: cs.primary),
                  AppSpacing.hGap8,
                  Text(
                    'Lớp học (${student.courses.length})',
                    style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              AppSpacing.vGap12,
              if (student.courses.isEmpty)
                Text(
                  'Chưa có lớp',
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                )
              else
                ...student.courses.map(
                  (course) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _CourseItem(course: course),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final StudentStatus status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (color, bgColor, label) = switch (status) {
      StudentStatus.active => (
          cs.primary,
          cs.primaryContainer,
          'Đang học',
        ),
      StudentStatus.graduated => (
          cs.tertiary,
          cs.tertiaryContainer,
          'Hoàn thành',
        ),
      StudentStatus.inactive => (
          cs.outline,
          cs.surfaceContainerHighest,
          'Ngừng học',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.borderSm,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isPhone = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool isPhone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
        Expanded(
          child: isPhone && onTap != null
              ? GestureDetector(
                  onTap: onTap,
                  child: Row(
                    children: [
                      Icon(Icons.phone, size: 14, color: cs.primary),
                      AppSpacing.hGap4,
                      Text(
                        value,
                        style: tt.bodyMedium?.copyWith(
                          color: cs.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : Text(
                  value,
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
        ),
      ],
    );
  }
}

class _CourseItem extends StatelessWidget {
  const _CourseItem({required this.course});
  final StudentCourse course;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Container(
      padding: AppSpacing.paddingMd,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: AppRadius.borderMd,
      ),
      child: Row(
        children: [
          Icon(Icons.class_outlined, size: 20, color: cs.onSurfaceVariant),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.className ?? course.courseName,
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                ),
                if (course.className != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    course.courseName,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          _CourseStatusChip(status: course.status),
        ],
      ),
    );
  }
}

class _CourseStatusChip extends StatelessWidget {
  const _CourseStatusChip({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (color, label) = switch (status) {
      'active' => (cs.primary, 'Đang học'),
      'graduated' => (cs.tertiary, 'Hoàn thành'),
      _ => (cs.outline, 'Ngừng'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: AppRadius.borderSm,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
            ),
      ),
    );
  }
}
