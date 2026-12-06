import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/students/teacher_alert_thresholds_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/presentation/students/teacher_insight_widgets.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Ngưỡng cảnh báo 3 cấp (của tôi / lớp / học viên trong lớp). Đổi là PUT ngay
/// (ghi thay cả dòng của cấp), lỗi thì trả lại giá trị cũ.
class TeacherAlertThresholdsScreen extends StatefulWidget {
  const TeacherAlertThresholdsScreen({
    super.key,
    this.api,
    this.classId,
    this.studentId,
  });
  final TeacherApi? api;
  final String? classId;
  final String? studentId;
  @override
  State<TeacherAlertThresholdsScreen> createState() =>
      _TeacherAlertThresholdsScreenState();
}

class _TeacherAlertThresholdsScreenState
    extends State<TeacherAlertThresholdsScreen> {
  late final TeacherAlertThresholdsCubit _cubit = TeacherAlertThresholdsCubit(
    insights: teacherRepo<TeacherInsightsRepository>(
      widget.api,
      TeacherInsightsRepositoryImpl.new,
    ),
    classId: widget.classId,
    studentId: widget.studentId,
  )..start();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _report(Failure? failure) {
    if (failure == null || !mounted) return;
    teacherInsightSnack(
      context,
      teacherInsightFailureText(failure, AppLocalizations.of(context)!),
    );
  }

  Future<void> _apply(Map<String, Object> changes) async =>
      _report(await _cubit.apply(changes));

  Future<void> _reset() async => _report(await _cubit.reset());

  Future<void> _pickStudent() async {
    final classId = _cubit.state.classId;
    if (classId == null) return;
    final l10n = AppLocalizations.of(context)!;
    final picked = await showModalBottomSheet<TeacherInsightRef>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: TeacherFetchView<List<TeacherStudentInsight>>(
            fetch: () => _cubit.students(classId),
            builder: (context, rows) => ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Text(
                    l10n.teacherThresholdPickStudent,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (rows.isEmpty)
                  AppStateView(
                    icon: Icons.school_outlined,
                    title: l10n.teacherStudentsEmpty,
                  ),
                for (final r in rows)
                  AppListRow(
                    title: r.student.name,
                    onTap: () => Navigator.pop(context, r.student),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    await _cubit.setStudent(picked.id, picked.name);
  }

  String _title(AppLocalizations l10n, String signal) => switch (signal) {
    'absent_streak' => l10n.teacherThresholdAbsent,
    'missed_assignments' => l10n.teacherThresholdMissed,
    'score_drop' => l10n.teacherThresholdScoreDrop,
    'inactive' => l10n.teacherThresholdInactive,
    'ai_needs_attention' => l10n.teacherThresholdAi,
    _ => l10n.teacherThresholdNoParent,
  };

  String _value(
    AppLocalizations l10n,
    TeacherAlertThresholds d,
    String signal,
  ) {
    int n(String f) => d.number(f) ?? 0;
    return switch (signal) {
      'absent_streak' => l10n.teacherThresholdAbsentValue(
        n('absent_consecutive'),
      ),
      'missed_assignments' => l10n.teacherThresholdMissedValue(
        n('missed_consecutive'),
      ),
      'score_drop' => l10n.teacherThresholdScoreDropValue(
        n('score_drop_percent'),
        n('score_window'),
      ),
      'inactive' => l10n.teacherThresholdInactiveValue(n('inactive_days')),
      'ai_needs_attention' => l10n.teacherThresholdAiHint,
      _ => l10n.teacherThresholdNoParentHint,
    };
  }

  String _fieldLabel(AppLocalizations l10n, String field) => switch (field) {
    'absent_consecutive' => l10n.teacherThresholdFieldAbsent,
    'missed_consecutive' => l10n.teacherThresholdFieldMissed,
    'score_drop_percent' => l10n.teacherThresholdFieldPercent,
    'score_window' => l10n.teacherThresholdFieldWindow,
    _ => l10n.teacherThresholdFieldDays,
  };

  /// Sheet nhập số trong khoảng min–max của BE.
  Future<void> _editValues(TeacherThresholdItem item) async {
    final data = _cubit.state.data;
    if (data == null || item.fields.isEmpty || _cubit.state.saving) return;
    final result = await showModalBottomSheet<Map<String, Object>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _ThresholdSheet(
        title: _title(AppLocalizations.of(context)!, item.signal),
        fields: item.fields,
        initial: {for (final f in item.fields) f.name: data.number(f.name)},
        label: (f) => _fieldLabel(AppLocalizations.of(context)!, f),
      ),
    );
    if (result == null || result.isEmpty || !mounted) return;
    await _apply(result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<
      TeacherAlertThresholdsCubit,
      TeacherAlertThresholdsState
    >(
      bloc: _cubit,
      builder: (context, state) => _scaffold(context, l10n, state),
    );
  }

  Widget _scaffold(
    BuildContext context,
    AppLocalizations l10n,
    TeacherAlertThresholdsState state,
  ) {
    final scope = state.scope;
    final classId = state.classId;
    final data = state.data;
    final failure = state.failure;
    final saving = state.saving;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherThresholdsTitle)),
      body: Builder(
        builder: (context) {
          final classes = state.classes ?? const <TeacherClassData>[];
          return ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            children: [
              if (state.loading || saving)
                const LinearProgressIndicator(minHeight: 2)
              else
                const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: SegmentedButton<TeacherThresholdScope>(
                  key: const Key('teacher_thresholds_scope'),
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: TeacherThresholdScope.teacher,
                      label: Text(l10n.teacherThresholdsMine),
                    ),
                    ButtonSegment(
                      value: TeacherThresholdScope.classScope,
                      label: Text(l10n.teacherThresholdsClass),
                    ),
                    ButtonSegment(
                      value: TeacherThresholdScope.student,
                      label: Text(l10n.teacherThresholdsStudent),
                    ),
                  ],
                  selected: {scope},
                  onSelectionChanged: (s) => _cubit.setScope(s.first),
                ),
              ),
              if (scope != TeacherThresholdScope.teacher) ...[
                if (classes.isEmpty && state.classes != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xl),
                    child: AppStateView(
                      icon: Icons.class_outlined,
                      title: l10n.teacherThresholdNoClasses,
                    ),
                  )
                else
                  TeacherFilterChips(
                    labels: [for (final c in classes) c.name],
                    selected: classes.indexWhere((c) => c.id == classId),
                    onSelected: (i) => _cubit.setClass(classes[i].id),
                  ),
                if (scope == TeacherThresholdScope.student && classId != null)
                  AppListRow(
                    key: const Key('teacher_thresholds_student'),
                    title: state.studentName.isNotEmpty
                        ? state.studentName
                        : state.studentId != null
                        ? l10n.teacherStudentFallbackName
                        : l10n.teacherThresholdPickStudent,
                    leading: const Icon(Icons.person_outline_rounded),
                    showChevron: true,
                    onTap: _pickStudent,
                  ),
              ],
              if (failure != null)
                TeacherErrorView(failure: failure, onRetry: _cubit.load)
              else if (data != null)
                ..._items(context, l10n, state, data),
            ],
          );
        },
      ),
      bottomNavigationBar:
          scope == TeacherThresholdScope.teacher || data == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: OutlinedButton(
                  key: const Key('teacher_thresholds_reset'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: saving ? null : _reset,
                  child: Text(l10n.teacherThresholdReset),
                ),
              ),
            ),
    );
  }

  List<Widget> _items(
    BuildContext context,
    AppLocalizations l10n,
    TeacherAlertThresholdsState state,
    TeacherAlertThresholds data,
  ) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final own = switch (state.scope) {
      TeacherThresholdScope.classScope => l10n.teacherThresholdOwnClass,
      TeacherThresholdScope.student => l10n.teacherThresholdOwnStudent,
      TeacherThresholdScope.teacher => null,
    };
    return [
      TeacherSection(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          0,
        ),
        children: [
          for (final item in teacherThresholdItems)
            InkWell(
              key: Key('teacher_threshold_${item.signal}'),
              onTap: item.fields.isEmpty ? null : () => _editValues(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title(l10n, item.signal),
                            style: tt.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              text: _value(l10n, data, item.signal),
                              children: [
                                // Nguồn: riêng cấp này / kế thừa cấp trên
                                if (own != null)
                                  TextSpan(
                                    text: data.overrides(item)
                                        ? ' · $own'
                                        : ' · ${l10n.teacherThresholdInherited}',
                                    style: TextStyle(
                                      color: data.overrides(item)
                                          ? cs.primary
                                          : null,
                                    ),
                                  ),
                              ],
                            ),
                            style: tt.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      key: Key('teacher_threshold_switch_${item.signal}'),
                      value: data.enabled(item.enabledField),
                      onChanged: state.saving
                          ? null
                          : (v) => _apply({item.enabledField: v}),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          0,
        ),
        child: Text(switch (state.scope) {
          TeacherThresholdScope.teacher => l10n.teacherThresholdHintTeacher,
          TeacherThresholdScope.classScope => l10n.teacherThresholdHintClass,
          TeacherThresholdScope.student => l10n.teacherThresholdHintStudent,
        }, style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
      ),
    ];
  }
}

class _ThresholdSheet extends StatefulWidget {
  const _ThresholdSheet({
    required this.title,
    required this.fields,
    required this.initial,
    required this.label,
  });
  final String title;
  final List<TeacherThresholdField> fields;
  final Map<String, int?> initial;
  final String Function(String field) label;
  @override
  State<_ThresholdSheet> createState() => _ThresholdSheetState();
}

class _ThresholdSheetState extends State<_ThresholdSheet> {
  late final _controllers = {
    for (final f in widget.fields)
      f.name: TextEditingController(text: '${widget.initial[f.name] ?? ''}'),
  };
  final _errors = <String, String?>{};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final result = <String, Object>{};
    _errors.clear();
    for (final f in widget.fields) {
      final value = int.tryParse(_controllers[f.name]!.text.trim());
      if (value == null || value < f.min || value > f.max) {
        _errors[f.name] = l10n.teacherThresholdInvalid(f.min, f.max);
      } else if (value != widget.initial[f.name]) {
        result[f.name] = value;
      }
    }
    if (_errors.isNotEmpty) {
      setState(() {});
      return;
    }
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            for (final f in widget.fields) ...[
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: Key('teacher_threshold_field_${f.name}'),
                controller: _controllers[f.name],
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: widget.label(f.name),
                  helperText: l10n.teacherThresholdRange(f.min, f.max),
                  errorText: _errors[f.name],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              key: const Key('teacher_threshold_save'),
              onPressed: _save,
              child: Text(l10n.teacherThresholdSave),
            ),
          ],
        ),
      ),
    );
  }
}
