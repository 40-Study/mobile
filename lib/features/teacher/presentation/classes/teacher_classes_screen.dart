import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/classes/teacher_classes_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_editor.dart';
import 'package:study/features/teacher/presentation/classes/teacher_class_screen.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_class_repository.dart';
import 'package:study/features/teacher/repository/teacher_class_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

class TeacherClassesScreen extends StatelessWidget {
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
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeacherClassesCubit(
      classes: teacherRepo<TeacherClassRepository>(
        api,
        TeacherClassRepositoryImpl.new,
      ),
      requests: teacherRepo<TeacherRequestsRepository>(
        api,
        TeacherRequestsRepositoryImpl.new,
      ),
      organizationId: organizationId,
    )..load(),
    child: _TeacherClassesView(screen: this),
  );
}

class _TeacherClassesView extends StatefulWidget {
  const _TeacherClassesView({required this.screen});
  final TeacherClassesScreen screen;
  @override
  State<_TeacherClassesView> createState() => _TeacherClassesViewState();
}

class _TeacherClassesViewState extends State<_TeacherClassesView>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this)..addListener(_onTab);
  String _search = '';
  String _status = '';
  final _searchController = TextEditingController();

  TeacherClassesScreen get _screen => widget.screen;
  TeacherClassesCubit get _cubit => context.read<TeacherClassesCubit>();
  bool get _managed => _tabs.index == 1;

  void _onTab() {
    if (!_tabs.indexIsChanging) _cubit.showManaged(_managed);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _reload() => _cubit.refresh();

  Future<void> _create() async {
    await teacherPush<Object?>(context, TeacherClassEditor(api: _screen.api));
    if (mounted) await _reload();
  }

  void _lockedTap(TeacherClassData row) {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            l10n.teacherClassOpensAt(teacherVnClock(row.accessOpensAt!)),
          ),
        ),
      );
  }

  Future<void> _open(TeacherClassData row) async {
    await teacherPush<Object?>(
      context,
      TeacherClassScreen(
        api: _screen.api,
        classId: row.id,
        workplaceLabel: _screen.workplaceLabel,
      ),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    // Tạo lớp cá nhân chỉ ở phạm vi Cá nhân; membership org không mở quyền này
    final canCreate = _screen.organizationId == null;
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
          child:
              BlocBuilder<
                TeacherClassesCubit,
                TeacherLoadState<TeacherClassesData>
              >(
                builder: (context, state) =>
                    TeacherLoadView<TeacherClassesData>(
                      state: state,
                      onRetry: _cubit.load,
                      builder: (context, data) {
                        final filtering =
                            _search.isNotEmpty || _status.isNotEmpty;
                        final classes = data.classes
                            .where(
                              (c) =>
                                  c.name.toLowerCase().contains(
                                    _search.toLowerCase(),
                                  ) &&
                                  (_status.isEmpty ||
                                      c.json['status'] == _status),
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
                                    _screen.workplaceLabel,
                                  )
                                : l10n.teacherClassesEmptyAssigned(
                                    _screen.workplaceLabel,
                                  ),
                            actionLabel: canCreate
                                ? l10n.teacherClassCreatePersonal
                                : null,
                            onAction: canCreate ? _create : null,
                          );
                        }
                        return RefreshIndicator(
                          onRefresh: _reload,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.xl,
                            ),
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
                                  for (final row in classes.where(
                                    (c) => !c.substitute,
                                  ))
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
                              if (classes.any((c) => c.substitute))
                                TeacherSection(
                                  title: l10n.teacherClassSubstituteSection,
                                  children: [
                                    for (final row in classes.where(
                                      (c) => c.substitute,
                                    ))
                                      _ClassRow(
                                        key: Key('teacher_class_${row.id}'),
                                        row: row,
                                        pending: data.pending[row.id] ?? 0,
                                        onTap: () => row.locked
                                            ? _lockedTap(row)
                                            : _open(row),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        );
                      },
                    ),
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
    final opensAt = row.accessOpensAt;
    if (opensAt != null) return _lockedRow(context, l10n, opensAt);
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
      trailing: row.substitute
          ? _SubstituteChip(label: l10n.teacherClassSubstitute)
          : pending > 0
          ? TeacherStatus(
              l10n.teacherClassPendingRequests(pending),
              tone: TeacherTone.warning,
            )
          : null,
      onTap: onTap,
    );
  }

  // Dạy thay chưa tới giờ: dòng mờ, không chevron, bấm chỉ báo giờ mở
  Widget _lockedRow(
    BuildContext context,
    AppLocalizations l10n,
    DateTime opensAt,
  ) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final when = l10n.teacherClassOpensAt(teacherVnClock(opensAt));
    return Semantics(
      button: true,
      label: '${row.name}, ${l10n.teacherClassSubstitute}, $when',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.name,
                        style: tt.titleSmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              when,
                              style: tt.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _SubstituteChip(label: l10n.teacherClassSubstitute),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SubstituteChip extends StatelessWidget {
  const _SubstituteChip({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) =>
      TeacherStatus(label, tone: TeacherTone.warning);
}
