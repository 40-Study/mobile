import 'package:flutter/material.dart';
import 'package:study/theme/app_spacing.dart';

import '../../../data/teacher_api.dart';
import '../../../data/teacher_preview_api.dart';
import '../../widgets/teacher_widgets.dart';
import 'assignment_format.dart';
import 'teacher_assignment_detail.dart';
import 'tool_form.dart';

class TeacherAssignmentScreen extends StatefulWidget {
  const TeacherAssignmentScreen({
    super.key,
    required this.api,
    required this.classId,
    required this.canWrite,
    this.embedded = false,
  });
  final TeacherApi api;
  final String classId;
  final bool canWrite;
  final bool embedded;
  @override
  State<TeacherAssignmentScreen> createState() =>
      _TeacherAssignmentScreenState();
}

class _TeacherAssignmentScreenState extends State<TeacherAssignmentScreen> {
  int revision = 0;
  bool get canWrite => widget.canWrite && widget.api is! TeacherPreviewApi;

  Future<void> create() async {
    final saved = await teacherToolForm(
      context,
      title: 'Bài tập lập trình mới',
      sectionTitles: const {
        'Tiêu đề': 'Nội dung đề',
        'Code mẫu': 'Mã khởi đầu',
        'Loại bài tập': 'Thiết lập bài',
        'Bắt đầu': 'Thời gian nộp',
        'Cho nộp muộn': 'Nộp muộn',
      },
      showField: (field, values) =>
          !_lateSettings.contains(field) || values['Cho nộp muộn'] == 'true',
      choices: const {
        'Độ khó': {'easy': 'Dễ', 'medium': 'Trung bình', 'hard': 'Khó'},
        'Loại bài tập': {'homework': 'Bài tập về nhà', 'project': 'Dự án'},
        'Cho nộp muộn': {'true': 'Cho phép', 'false': 'Không cho phép'},
      },
      rawFields: const {'Code mẫu'},
      dateFields: const {'Bắt đầu', 'Hạn nộp'},
      fields: {
        'Tiêu đề': '',
        'Nội dung đề': '',
        'Code mẫu': '',
        'Loại bài tập': 'homework',
        'Ngôn ngữ (phân cách dấu phẩy)': 'python',
        'Độ khó': 'easy',
        'Bắt đầu': '',
        'Hạn nộp': '',
        'Cho nộp muộn': 'false',
        'Trừ điểm muộn (%)': '0',
        'Số ngày nộp muộn tối đa': '0',
        'Thời gian ân hạn (phút)': '0',
      },
      validate: (v) {
        if (v['Tiêu đề']!.length < 3 || v['Nội dung đề']!.isEmpty) {
          return 'Nhập tiêu đề ít nhất 3 ký tự và nội dung đề.';
        }
        if (!['easy', 'medium', 'hard'].contains(v['Độ khó'])) {
          return 'Độ khó không hợp lệ.';
        }
        if (v['Ngôn ngữ (phân cách dấu phẩy)']!
            .split(',')
            .every((s) => s.trim().isEmpty)) {
          return 'Chọn ít nhất một ngôn ngữ.';
        }
        final dateError = teacherAssignmentDateError(
          v['Bắt đầu']!,
          v['Hạn nộp']!,
        );
        if (dateError != null || v['Cho nộp muộn'] != 'true') return dateError;
        for (final key in _lateSettings) {
          final n = int.tryParse(v[key]!);
          if (n == null || n < 0 || (key.contains('%') && n > 100)) {
            return '$key không hợp lệ.';
          }
        }
        return null;
      },
      save: (v) async {
        await widget.api.post(
          '/assignments',
          data: {
            'class_id': widget.classId,
            'type': v['Loại bài tập'],
            'title': v['Tiêu đề'],
            'description': v['Nội dung đề'],
            'difficulty': v['Độ khó'],
            'language': v['Ngôn ngữ (phân cách dấu phẩy)']!
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList(),
            'starter_code': v['Code mẫu'],
            'time_limit': 2,
            'memory_limit': 256,
            if (v['Bắt đầu']!.isNotEmpty)
              'start_time': DateTime.parse(
                v['Bắt đầu']!,
              ).toUtc().toIso8601String(),
            if (v['Hạn nộp']!.isNotEmpty)
              'end_time': DateTime.parse(
                v['Hạn nộp']!,
              ).toUtc().toIso8601String(),
            'allow_late_submission': v['Cho nộp muộn'] == 'true',
            if (v['Cho nộp muộn'] == 'true') ...{
              'late_penalty_percent': int.parse(v['Trừ điểm muộn (%)']!),
              'max_late_days': int.parse(v['Số ngày nộp muộn tối đa']!),
              'grace_period_minutes': int.parse(v['Thời gian ân hạn (phút)']!),
            },
          },
        );
      },
    );
    if (saved && mounted) setState(() => revision++);
  }

  static const _lateSettings = {
    'Trừ điểm muộn (%)',
    'Số ngày nộp muộn tối đa',
    'Thời gian ân hạn (phút)',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.embedded
        ? null
        : AppBar(
            title: const Text('Bài tập lập trình'),
            actions: [
              if (canWrite)
                IconButton(
                  onPressed: create,
                  tooltip: 'Tạo bài tập',
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
    body: Column(
      children: [
        if (!canWrite)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              widget.api is TeacherPreviewApi
                  ? 'Dữ liệu mẫu · Chỉ xem'
                  : 'Chỉ xem',
            ),
          ),
        if (widget.embedded && canWrite)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.sm,
              ),
              child: TextButton.icon(
                onPressed: create,
                icon: const Icon(Icons.add),
                label: const Text('Tạo bài tập'),
              ),
            ),
          ),
        Expanded(
          child: TeacherAsyncView<List<Map<String, dynamic>>>(
            key: ValueKey(revision),
            load: () => toolPages(
              widget.api,
              '/classes/${widget.classId}/assignments',
              keys: const ['assignments'],
            ),
            builder: (context, rows) => rows.isEmpty
                ? const Center(child: Text('Chưa có bài tập lập trình.'))
                : ListView.separated(
                    padding: AppSpacing.paddingLg,
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => AppSpacing.vGap8,
                    itemBuilder: (context, i) {
                      final row = rows[i];
                      final published = row['is_published'] == true;
                      final scheme = Theme.of(context).colorScheme;
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          leading: const Icon(Icons.assignment_outlined),
                          contentPadding: AppSpacing.paddingHorizontalMd,
                          title: Text(
                            '${row['title'] ?? 'Bài tập'}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                published ? 'Đã công bố' : 'Bản nháp',
                                style: TextStyle(
                                  color: published
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              Text(teacherAssignmentDeadline(row['end_time'])),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            final changed = await teacherPush<bool>(
                              context,
                              TeacherAssignmentDetail(
                                api: widget.api,
                                id: '${row['id']}',
                                canWrite: canWrite,
                              ),
                            );
                            if (changed == true && mounted) {
                              setState(() => revision++);
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    ),
  );
}
