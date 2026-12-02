import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/homework/homework_l10n.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/widgets/learning_rows.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_status_row.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Bộ lọc bài tập: tất cả / cần nộp / đã nộp / quá hạn.
enum ParentHomeworkFilter { all, toSubmit, submitted, overdue }

/// Bài tập về nhà của con đang chọn (chỉ xem). Mỗi bài là 1 dòng phẳng.
///
/// Con lấy từ [ParentChildScopeCubit] (đổi con → tải lại); không có cubit
/// thì dùng [initialChildId] hoặc con đầu tiên.
class ParentHomeworkScreen extends StatefulWidget {
  const ParentHomeworkScreen({
    super.key,
    this.initialChildId,
    this.initialFilter = ParentHomeworkFilter.all,
    this.repository,
  });

  final String? initialChildId;
  final ParentHomeworkFilter initialFilter;
  final ParentLearningRepository? repository;

  @override
  State<ParentHomeworkScreen> createState() => _ParentHomeworkScreenState();
}

class _ParentHomeworkScreenState extends State<ParentHomeworkScreen> {
  late final ParentLearningRepository _repo;
  ParentChildScopeCubit? _scope;

  bool _isLoading = true;
  // Lỗi load -> hiện error state, không fallback bài mẫu
  bool _hasError = false;
  List<FamilyScopeChild> _children = [];
  String? _childId;
  int _session = 0;

  late ParentHomeworkFilter _filter;
  List<ParentHomeworkItem> _items = [];
  // List bị cắt trang => hiện "đang hiển thị x/total"
  bool _isComplete = true;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _repo =
        widget.repository ??
        (diContainer.isRegistered<ParentLearningRepository>()
            ? diContainer<ParentLearningRepository>()
            : ParentLearningRepositoryImpl(
                apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                    ? diContainer<ParentHomeApiClient>()
                    : null,
              ));
    _filter = widget.initialFilter;
    _scope = context.read<ParentChildScopeCubit?>();
    _childId = _scope?.state.singleChildId ?? widget.initialChildId;
    _load();
  }

  bool _isCurrent(int session) => mounted && session == _session;

  Future<void> _load() async {
    final session = ++_session;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      // Không có scope → tự lấy list con để chọn con đầu
      if (_scope == null && _childId == null) {
        _children = await _repo.getChildren();
        if (!_isCurrent(session)) return;
        _childId = _children.firstOrNull?.id;
      }
      final childId = _childId;
      if (childId == null || childId.isEmpty) {
        setState(() {
          _items = [];
          _isComplete = true;
          _totalCount = 0;
          _isLoading = false;
        });
        return;
      }
      final data = await _repo.getHomeworkList(childId);
      if (!_isCurrent(session)) return;
      setState(() {
        _items = data.items;
        _isComplete = data.isComplete;
        _totalCount = data.totalCount;
        _isLoading = false;
      });
    } catch (_) {
      if (!_isCurrent(session)) return;
      setState(() {
        _hasError = true;
        _items = [];
        _isComplete = true;
        _totalCount = 0;
        _isLoading = false;
      });
    }
  }

  void _onScopeChanged(ParentChildScopeState scope) {
    final id = scope.singleChildId;
    if (id == null || id == _childId) return;
    _childId = id;
    _load();
  }

  String get _childName {
    final scoped = _scope?.state.childById(_childId)?.name;
    if (scoped != null) return scoped;
    for (final c in _children) {
      if (c.id == _childId) return c.name;
    }
    return AppLocalizations.of(context)!.parentChildDefaultName;
  }

  static bool _matches(ParentHomeworkFilter f, ParentHomeworkItem item) =>
      switch (f) {
        ParentHomeworkFilter.all => true,
        ParentHomeworkFilter.toSubmit =>
          item.status == ParentHomeworkStatus.notStarted ||
              item.status == ParentHomeworkStatus.urgent,
        ParentHomeworkFilter.submitted =>
          item.status == ParentHomeworkStatus.inProgress ||
              item.status == ParentHomeworkStatus.submitted ||
              item.status == ParentHomeworkStatus.completed ||
              item.status == ParentHomeworkStatus.graded,
        ParentHomeworkFilter.overdue =>
          item.status == ParentHomeworkStatus.overdue,
      };

  void _openDetail(ParentHomeworkItem item) {
    Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ParentHomeworkDetailScreen(
          homeworkId: item.id,
          childId: _childId,
          initialItem: item,
          repository: _repo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentHomeworkTitle),
        bottom: _scope == null ? null : const ParentChildBar(),
      ),
      body: _buildBody(context, l10n),
    );
    final scope = _scope;
    if (scope == null) return scaffold;
    return BlocListener<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: scope,
      listenWhen: (a, b) => a.singleChildId != b.singleChildId,
      listener: (_, s) => _onScopeChanged(s),
      child: scaffold,
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_hasError) {
      return AppStateView(
        icon: Icons.cloud_off_rounded,
        isError: true,
        title: l10n.parentHomeworkListLoadFailed,
        message: l10n.parentHomeworkListLoadFailedMessage,
        actionLabel: l10n.tryAgainButton,
        onAction: _load,
      );
    }
    if (_items.isEmpty && _isComplete) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppStateView(
              icon: Icons.assignment_turned_in_outlined,
              title: l10n.parentHomeworkEmptyAllTitle,
              message: l10n.parentHomeworkEmptyAllMessage(_childName),
            ),
          ],
        ),
      );
    }
    final items = _items.where((i) => _matches(_filter, i)).toList();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          _summary(l10n),
          LearningFilterChips<ParentHomeworkFilter>(
            values: ParentHomeworkFilter.values,
            selected: _filter,
            labelOf: (f) => switch (f) {
              ParentHomeworkFilter.all => l10n.parentHomeworkFilterAll,
              ParentHomeworkFilter.toSubmit => l10n.parentLearnFilterToSubmit,
              ParentHomeworkFilter.submitted =>
                l10n.parentHomeworkFilterSubmitted,
              ParentHomeworkFilter.overdue => l10n.parentHomeworkFilterOverdue,
            },
            onSelected: (f) => setState(() => _filter = f),
          ),
          if (!_isComplete)
            LearningMutedLine(
              key: const Key('homework-partial-notice'),
              l10n.parentHomeworkPartialNotice(
                _totalCount > _items.length
                    ? l10n.parentHomeworkShowingOf(_items.length, _totalCount)
                    : l10n.parentHomeworkShowingFirst(_items.length),
              ),
            ),
          if (items.isEmpty)
            _emptyFilter(l10n)
          else
            ParentStatusRows(
              children: [
                for (final item in items)
                  ParentHomeworkRow(item: item, onTap: () => _openDetail(item)),
              ],
            ),
        ],
      ),
    );
  }

  /// Khối tóm tắt: cần nộp · quá hạn · đã nộp (trên phần đã tải); chạm số
  /// → lọc theo nhóm đó.
  Widget _summary(AppLocalizations l10n) {
    int count(ParentHomeworkFilter f) =>
        _items.where((i) => _matches(f, i)).length;
    final overdue = count(ParentHomeworkFilter.overdue);
    final toSubmit = count(ParentHomeworkFilter.toSubmit);
    ParentSummaryStat stat(
      ParentHomeworkFilter f,
      int value,
      String label, [
      ParentTone tone = ParentTone.neutral,
    ]) => ParentSummaryStat(
      key: Key('parent_homework_summary_${f.name}'),
      value: '$value',
      label: label,
      tone: tone,
      onTap: () => setState(() => _filter = f),
    );
    return ParentSummaryBlock(
      title: _childName,
      stats: [
        stat(
          ParentHomeworkFilter.toSubmit,
          toSubmit,
          l10n.parentLearnFilterToSubmit,
          toSubmit > 0 ? ParentTone.warning : ParentTone.neutral,
        ),
        stat(
          ParentHomeworkFilter.overdue,
          overdue,
          l10n.parentHomeworkFilterOverdue,
          overdue > 0 ? ParentTone.danger : ParentTone.neutral,
        ),
        stat(
          ParentHomeworkFilter.submitted,
          count(ParentHomeworkFilter.submitted),
          l10n.parentHomeworkFilterSubmitted,
        ),
      ],
    );
  }

  Widget _emptyFilter(AppLocalizations l10n) {
    if (_filter == ParentHomeworkFilter.overdue) {
      // All-clear chỉ khi tải đủ, tránh bỏ sót bài chưa tải
      return _isComplete
          ? AppStateView(
              icon: Icons.check_circle_outline_rounded,
              title: l10n.parentHomeworkNoOverdue,
              message: l10n.parentHomeworkAllClearBody(_childName),
            )
          : AppStateView(
              icon: Icons.assignment_outlined,
              title: l10n.parentHomeworkEmptyOverdueTitle,
              message: l10n.parentHomeworkEmptyOverdueMessage,
            );
    }
    return AppStateView(
      icon: Icons.assignment_outlined,
      title: l10n.parentHomeworkEmptyFilterTitle,
    );
  }
}

/// Dòng bài tập: tên, lớp · trạng thái nộp, hạn/điểm tô màu bên phải.
class ParentHomeworkRow extends StatelessWidget {
  const ParentHomeworkRow({super.key, required this.item, required this.onTap});

  final ParentHomeworkItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = l10n.parentHomeworkItemStatus(item);
    final subtitle = [
      if ((item.subjectName ?? '').isNotEmpty) item.subjectName!,
      if (status != null && status.isNotEmpty) status,
    ].join(' · ');
    final (label, tone) = _trail(l10n);
    return ParentStatusRow(
      title: l10n.parentHomeworkTitleOf(item.title),
      subtitle: subtitle.isEmpty ? null : subtitle,
      tone: tone,
      trailingLabel: label.isEmpty ? null : label,
      onTap: onTap,
    );
  }

  // Quá hạn đỏ, sắp hạn cam, xong xanh (kèm điểm nếu có), còn lại mờ
  (String, ParentTone) _trail(AppLocalizations l10n) {
    final time = l10n.parentHomeworkItemTime(item);
    return switch (item.status) {
      ParentHomeworkStatus.overdue => (time, ParentTone.danger),
      ParentHomeworkStatus.completed || ParentHomeworkStatus.graded => (
        item.scoreText ?? l10n.parentHomeworkStatusCompleted,
        ParentTone.success,
      ),
      ParentHomeworkStatus.inProgress ||
      ParentHomeworkStatus.submitted => (time, ParentTone.info),
      _ when item.isUrgent => (time, ParentTone.warning),
      _ => (time, ParentTone.neutral),
    };
  }
}
