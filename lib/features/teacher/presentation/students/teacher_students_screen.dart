import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// "Toán 9A +1": lớp đầu + số lớp còn lại, không xuống dòng.
String teacherGroupSummary(List<String> names) => names.isEmpty
    ? ''
    : names.length == 1
    ? names.first
    : '${names.first} +${names.length - 1}';

/// Quản lý học viên (☰ › Học viên). API chỉ phân trang → tìm/lọc phía client.
class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  final _search = TextEditingController();
  int _filter = 0;
  int _revision = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _match(TeacherStudent s) {
    final q = _search.text.trim().toLowerCase();
    final byStatus = switch (_filter) {
      1 => s.active,
      2 => !s.active,
      _ => true,
    };
    if (!byStatus) return false;
    if (q.isEmpty) return true;
    return s.name.toLowerCase().contains(q) ||
        s.code.toLowerCase().contains(q) ||
        (s.parentName ?? '').toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherStudentsTitle)),
      body: TeacherAsyncView<List<TeacherStudent>>(
        refreshToken: _revision,
        load: () => teacherMyStudents(_api),
        builder: (context, all) {
          if (all.isEmpty) {
            return AppStateView(
              icon: Icons.school_outlined,
              title: l10n.teacherStudentsEmpty,
            );
          }
          final rows = all.where(_match).toList();
          return RefreshIndicator(
            onRefresh: () async => setState(() => _revision++),
            child: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    0,
                  ),
                  child: TextField(
                    key: const Key('teacher_students_search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l10n.teacherStudentsSearch,
                    ),
                  ),
                ),
                TeacherFilterChips(
                  labels: [
                    l10n.teacherFilterAll,
                    l10n.teacherStudentActive,
                    l10n.teacherStudentGraduated,
                  ],
                  selected: _filter,
                  onSelected: (i) => setState(() => _filter = i),
                ),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxl),
                    child: AppStateView(
                      icon: Icons.search_off_rounded,
                      title: l10n.teacherStudentsNoMatch,
                    ),
                  )
                else
                  TeacherSection(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      0,
                    ),
                    children: [
                      for (final s in rows)
                        AppListRow(
                          key: Key('teacher_student_${s.id}'),
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          title: s.name,
                          subtitle: [
                            s.code,
                            teacherGroupSummary(s.groupNames),
                          ].where((e) => e.isNotEmpty).join(' · '),
                          trailing: s.active
                              ? null
                              : TeacherStatus(l10n.teacherStudentGraduated),
                          showChevron: true,
                          onTap: () => teacherPush<void>(
                            context,
                            TeacherStudentDetailScreen(api: _api, student: s),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Chi tiết học viên: chỉ dữ liệu có trong danh sách (không gọi N lớp).
class TeacherStudentDetailScreen extends StatefulWidget {
  const TeacherStudentDetailScreen({
    super.key,
    this.api,
    required this.student,
  });
  final TeacherApi? api;
  final TeacherStudent student;
  @override
  State<TeacherStudentDetailScreen> createState() =>
      _TeacherStudentDetailScreenState();
}

class _TeacherStudentDetailScreenState
    extends State<TeacherStudentDetailScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  bool _busy = false;

  Future<void> _message() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final item = teacherMap(
        await _api.post(
          '/conversations/direct',
          data: {'user_id': widget.student.id},
        ),
      );
      if (!mounted) return;
      await teacherPush<void>(
        context,
        TeacherConversationScreen(
          api: _api,
          conversationId: '${item['id']}',
          title: widget.student.name,
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(error, l10n: l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Che giữa số điện thoại: 0912 *** 456.
  String _maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\s'), '');
    if (digits.length < 7) return '•••';
    return '${digits.substring(0, 4)} *** ${digits.substring(digits.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = widget.student;
    final phone = s.json['parent_phone']?.toString() ?? '';
    // Chỉ hiện số liệu màn trước đã có sẵn (không gọi thêm API)
    final average = num.tryParse('${s.json['grade_average']}');
    final joined = DateTime.tryParse('${s.json['enrolled_at']}')?.toLocal();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherStudentDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              0,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Transform.scale(
                scale: 1.6,
                alignment: Alignment.centerLeft,
                child: TeacherClassAvatar(
                  s.name.isEmpty ? l10n.teacherStudentFallbackName : s.name,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TeacherDetailHeader(
            title: s.name,
            status: Row(
              children: [
                if (s.code.isNotEmpty) ...[Text(s.code), const Text(' · ')],
                TeacherStatus(
                  s.active
                      ? l10n.teacherStudentActive
                      : l10n.teacherStudentGraduated,
                  tone: s.active ? TeacherTone.success : TeacherTone.neutral,
                ),
              ],
            ),
          ),
          if (average != null || joined != null)
            TeacherSection(
              children: [
                if (average != null)
                  TeacherKeyValue(
                    l10n.teacherStudentGradeAverage,
                    teacherScore(average),
                  ),
                if (joined != null)
                  TeacherKeyValue(
                    l10n.teacherStudentJoinedClass,
                    DateFormat('dd/MM/yyyy').format(joined),
                  ),
              ],
            ),
          if (s.groupNames.isNotEmpty)
            TeacherSection(
              title: l10n.teacherStudentClasses,
              children: [
                for (final name in s.groupNames)
                  AppListRow(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    title: name,
                  ),
              ],
            ),
          if ((s.parentName ?? '').isNotEmpty)
            TeacherSection(
              title: l10n.teacherStudentParent,
              children: [
                AppListRow(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  title: s.parentName!,
                  subtitle: phone.isEmpty ? null : _maskPhone(phone),
                ),
              ],
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: FilledButton.icon(
            key: const Key('teacher_student_message'),
            onPressed: _busy ? null : _message,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            label: Text(l10n.teacherStudentMessage),
          ),
        ),
      ),
    );
  }
}
