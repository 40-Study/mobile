import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class TeacherClassesScreen extends StatefulWidget {
  const TeacherClassesScreen({
    super.key,
    required this.api,
    required this.organizationId,
    required this.workplaceLabel,
  });
  final TeacherApi api;
  final String? organizationId;
  final String workplaceLabel;
  @override
  State<TeacherClassesScreen> createState() => _TeacherClassesScreenState();
}

class _ClassesData {
  _ClassesData(this.classes, this.pending);
  final List<TeacherClassData> classes;

  /// classId → số đơn xin vắng chờ duyệt.
  final Map<String, int> pending;
}

class _TeacherClassesScreenState extends State<TeacherClassesScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)..addListener(_onTab);
  int _revision = 0;
  String _search = '';
  String _status = '';
  final _searchController = TextEditingController();

  bool get _managed => _tabs.index == 1;

  void _onTab() {
    if (!_tabs.indexIsChanging) setState(() => _revision++);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<_ClassesData> _load() async {
    final managed = _managed;
    final classes = managed
        ? (await teacherAllPages(
            widget.api,
            '/classes',
            'classes',
          )).map(TeacherClassData.new).toList()
        : await teacherAssignedClasses(widget.api);
    // Đơn chờ duyệt chỉ để gắn chấm cam; lỗi thì bỏ qua
    final pending = <String, int>{};
    try {
      for (final r in await teacherAbsenceRequests(
        widget.api,
        status: 'pending',
      )) {
        pending.update(r.classId, (n) => n + 1, ifAbsent: () => 1);
      }
    } catch (_) {}
    return _ClassesData(
      classes.where((c) => c.inScope(widget.organizationId)).toList(),
      pending,
    );
  }

  void _reload() => setState(() => _revision++);

  Future<void> _create() async {
    await teacherPush<Object?>(context, TeacherClassEditor(api: widget.api));
    if (mounted) _reload();
  }

  Future<void> _open(TeacherClassData row) async {
    await teacherPush<Object?>(
      context,
      TeacherClassScreen(
        api: widget.api,
        classId: row.id,
        workplaceLabel: widget.workplaceLabel,
      ),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    // Tạo lớp cá nhân chỉ ở phạm vi Cá nhân; membership org không mở quyền này
    final canCreate = widget.organizationId == null;
    final statuses = {
      '': l10n.all,
      'active': l10n.teacherClassesFilterActive,
      'draft': l10n.teacherClassesFilterDraft,
      'archived': l10n.teacherClassesFilterArchived,
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            0,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _search = value),
            decoration: InputDecoration(
              hintText: l10n.teacherClassesSearch,
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
            ),
          ),
        ),
        TabBar(
          controller: _tabs,
          dividerColor: cs.outlineVariant,
          tabs: [
            Tab(text: l10n.teacherClassesAssigned),
            Tab(text: l10n.teacherClassesAccessible),
          ],
        ),
        TeacherFilterChips(
          labels: statuses.values.toList(),
          selected: statuses.keys.toList().indexOf(_status),
          onSelected: (i) =>
              setState(() => _status = statuses.keys.elementAt(i)),
        ),
        Expanded(
          child: TeacherAsyncView<_ClassesData>(
            refreshToken: _revision,
            load: _load,
            builder: (context, data) {
              final filtering = _search.isNotEmpty || _status.isNotEmpty;
              final classes = data.classes
                  .where(
                    (c) =>
                        c.name.toLowerCase().contains(_search.toLowerCase()) &&
                        (_status.isEmpty || c.json['status'] == _status),
                  )
                  .toList();
              if (data.classes.isEmpty) {
                return AppStateView(
                  icon: Icons.groups_outlined,
                  title: canCreate
                      ? l10n.teacherClassesEmptyNewTitle
                      : l10n.teacherClassesEmptyAssignedTitle,
                  message: canCreate
                      ? l10n.teacherClassesEmptyNewText
                      : _managed
                      ? l10n.teacherClassesEmptyAccessible(
                          widget.workplaceLabel,
                        )
                      : l10n.teacherClassesEmptyAssigned(widget.workplaceLabel),
                  actionLabel: canCreate
                      ? l10n.teacherClassCreatePersonal
                      : null,
                  onAction: canCreate ? _create : null,
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  children: [
                    if (classes.isEmpty && filtering)
                      AppStateView(
                        icon: Icons.search_rounded,
                        title: l10n.teacherClassesNotFoundTitle,
                        actionLabel: l10n.teacherClassesClearFilters,
                        onAction: () => setState(() {
                          _search = '';
                          _status = '';
                          _searchController.clear();
                        }),
                      ),
                    TeacherSection(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        0,
                      ),
                      children: [
                        for (final row in classes)
                          _ClassRow(
                            key: Key('teacher_class_${row.id}'),
                            row: row,
                            pending: data.pending[row.id] ?? 0,
                            onTap: () => _open(row),
                          ),
                        if (canCreate)
                          TeacherAddRow(
                            label: l10n.teacherClassCreatePersonal,
                            onTap: _create,
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ClassRow extends StatelessWidget {
  const _ClassRow({
    super.key,
    required this.row,
    required this.pending,
    required this.onTap,
  });
  final TeacherClassData row;
  final int pending;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = '${row.json['status'] ?? ''}';
    final count = int.tryParse('${row.json['student_count']}');
    return AppListRow(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      title: row.name,
      subtitle: [
        if (count != null) l10n.teacherClassStudentsCount(count),
        if (status.isNotEmpty && status != 'active')
          teacherStatus(status, l10n: l10n)
        else if ('${row.json['course_name'] ?? ''}'.isNotEmpty)
          '${row.json['course_name']}',
      ].join(' · '),
      showChevron: true,
      trailing: pending > 0
          ? TeacherStatus(
              l10n.teacherClassPendingRequests(pending),
              tone: TeacherTone.warning,
            )
          : null,
      onTap: onTap,
    );
  }
}
