import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/students/teacher_alert_thresholds_screen.dart';
import 'package:study/features/teacher/presentation/students/teacher_insight_widgets.dart';
import 'package:study/features/teacher/presentation/students/teacher_student_insight_screen.dart';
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

/// Học viên (☰ › Học viên): tab "Cần chú ý" (cảnh báo đang mở, nhóm theo mức)
/// và "Tất cả" (chỉ số từng cặp học viên–lớp), lọc theo lớp; ⚙ mở ngưỡng.
class TeacherStudentsScreen extends StatefulWidget {
  const TeacherStudentsScreen({super.key, this.api});
  final TeacherApi? api;
  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _StudentsData {
  _StudentsData(this.classes, this.groups, this.insights);
  final List<TeacherClassData> classes;
  final List<TeacherAlertGroup> groups;
  final List<TeacherStudentInsight> insights;
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();
  final _search = TextEditingController();
  // Lớp quản lý được (bỏ lớp lưu trữ / chỉ dạy thay), tải một lần
  late final Future<List<TeacherClassData>> _classes =
      teacherAssignedClasses(_api).then(
        (all) => all
            .where((c) => !c.archived && !c.substitute && !c.locked)
            .toList(),
        onError: (_) => <TeacherClassData>[],
      );
  String? _classId;
  late Future<_StudentsData> _future = _load();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<_StudentsData> _load() async {
    final classId = _classId;
    final results = await Future.wait<Object>([
      _classes,
      teacherStudentAlerts(_api, classId: classId),
      teacherStudentInsights(_api, classId: classId),
    ]);
    return _StudentsData(
      results[0] as List<TeacherClassData>,
      teacherGroupAlerts((results[1] as TeacherAlertList).items),
      results[2] as List<TeacherStudentInsight>,
    );
  }

  /// Kéo xuống: đã chọn lớp thì tính lại cảnh báo trước (429 → chỉ tải lại).
  Future<void> _refresh({bool recompute = false}) async {
    final classId = _classId;
    if (recompute && classId != null) {
      try {
        await teacherRecomputeAlerts(_api, classId);
      } catch (error) {
        if (!teacherIsRateLimited(error) && mounted) {
          final l10n = AppLocalizations.of(context)!;
          teacherInsightSnack(context, teacherInsightError(error, l10n));
        }
      }
    }
    if (!mounted) return;
    final next = _load();
    setState(() {
      _future = next;
    });
    try {
      await next;
    } catch (_) {
      // Lỗi hiển thị qua FutureBuilder
    }
  }

  void _selectClass(String? classId) {
    if (classId == _classId) return;
    _classId = classId;
    _refresh();
  }

  void _openProfile(String studentId, String classId, String name) =>
      teacherPush<void>(
        context,
        TeacherStudentInsightScreen(
          api: _api,
          studentId: studentId,
          classId: classId.isEmpty ? null : classId,
          studentName: name,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherStudentsTitle),
          actions: [
            IconButton(
              key: const Key('teacher_students_thresholds'),
              tooltip: l10n.teacherThresholdsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => teacherPush<void>(
                context,
                TeacherAlertThresholdsScreen(api: _api, classId: _classId),
              ),
            ),
          ],
        ),
        body: FutureBuilder<_StudentsData>(
          future: _future,
          builder: (context, snapshot) {
            final data = snapshot.data;
            if (snapshot.hasError) {
              return TeacherErrorView(
                error: snapshot.error!,
                onRetry: _refresh,
              );
            }
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final loading = snapshot.connectionState != ConnectionState.done;
            return _body(context, l10n, data, loading);
          },
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    _StudentsData data,
    bool loading,
  ) {
    final cs = Theme.of(context).colorScheme;
    final selected = data.classes.indexWhere((c) => c.id == _classId);
    return Column(
      children: [
        if (loading) const LinearProgressIndicator(minHeight: 2),
        TabBar(
          dividerColor: cs.outlineVariant,
          tabs: [
            Tab(
              key: const Key('teacher_students_tab_attention'),
              text: l10n.teacherInsightTabAttention(data.groups.length),
            ),
            Tab(
              key: const Key('teacher_students_tab_all'),
              text: l10n.teacherInsightTabAll,
            ),
          ],
        ),
        if (data.classes.isNotEmpty)
          TeacherFilterChips(
            labels: [
              l10n.teacherInsightAllClasses,
              for (final c in data.classes) c.name,
            ],
            selected: selected + 1,
            onSelected: (i) =>
                _selectClass(i == 0 ? null : data.classes[i - 1].id),
          ),
        Expanded(
          child: TabBarView(
            children: [
              _attention(context, l10n, data.groups),
              _all(context, l10n, data.insights),
            ],
          ),
        ),
      ],
    );
  }

  Widget _attention(
    BuildContext context,
    AppLocalizations l10n,
    List<TeacherAlertGroup> groups,
  ) {
    final high = groups.where((g) => g.high).toList();
    final medium = groups.where((g) => !g.high).toList();
    return RefreshIndicator(
      onRefresh: () => _refresh(recompute: true),
      child: ListView(
        key: const Key('teacher_students_attention'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: AppStateView(
                icon: Icons.verified_outlined,
                title: l10n.teacherInsightNoAlerts,
              ),
            ),
          for (final (title, rows) in [
            (l10n.teacherInsightGroupHigh, high),
            (l10n.teacherInsightGroupMedium, medium),
          ])
            if (rows.isNotEmpty)
              TeacherSection(
                title: title,
                children: [
                  for (final g in rows)
                    _AlertGroupRow(
                      group: g,
                      onTap: () => _openProfile(
                        g.first.student.id,
                        g.first.classRef.id,
                        g.first.student.name,
                      ),
                    ),
                ],
              ),
        ],
      ),
    );
  }

  Widget _all(
    BuildContext context,
    AppLocalizations l10n,
    List<TeacherStudentInsight> all,
  ) {
    final q = _search.text.trim().toLowerCase();
    final rows = q.isEmpty
        ? all
        : all
              .where(
                (r) =>
                    r.student.name.toLowerCase().contains(q) ||
                    '${r.student.json['user_name'] ?? ''}'
                        .toLowerCase()
                        .contains(q),
              )
              .toList();
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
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
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxl),
              child: AppStateView(
                icon: all.isEmpty
                    ? Icons.school_outlined
                    : Icons.search_off_rounded,
                title: all.isEmpty
                    ? l10n.teacherStudentsEmpty
                    : l10n.teacherStudentsNoMatch,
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
                for (final r in rows)
                  AppListRow(
                    key: Key(
                      'teacher_student_${r.student.id}_${r.classRef.id}',
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    leading: TeacherClassAvatar(r.student.name),
                    title: r.student.name,
                    subtitle: [
                      r.classRef.name,
                      l10n.teacherInsightRowMetrics(
                        teacherPercent(r.metrics.attendanceRate),
                        teacherPercent(r.metrics.submissionRate),
                        teacherScore10(r.metrics.avgScore),
                      ),
                    ].where((e) => e.isNotEmpty).join(' · '),
                    trailing: TeacherStatus(
                      teacherLevelLabel(l10n, r.alertLevel),
                      tone: teacherLevelTone(r.alertLevel),
                    ),
                    onTap: () => _openProfile(
                      r.student.id,
                      r.classRef.id,
                      r.student.name,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Dòng "Cần chú ý": vạch trái theo mức (cao đỏ / vừa cam) + nhãn tín hiệu.
class _AlertGroupRow extends StatelessWidget {
  const _AlertGroupRow({required this.group, required this.onTap});
  final TeacherAlertGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final tone = group.high ? TeacherTone.danger : TeacherTone.warning;
    final first = group.first;
    return InkWell(
      key: Key('teacher_alert_${first.student.id}_${first.classRef.id}'),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: teacherToneColor(context, tone), width: 3),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(10, AppSpacing.md, 0, AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TeacherClassAvatar(first.student.name),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    first.student.name,
                    style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    [
                      first.classRef.name,
                      first.reason,
                    ].where((e) => e.isNotEmpty).join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final s in group.signals)
                        TeacherSignalTag(
                          teacherSignalLabel(l10n, s),
                          tone: s == 'no_parent'
                              ? TeacherTone.neutral
                              : s == 'inactive'
                              ? TeacherTone.warning
                              : tone,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
          ],
        ),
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
