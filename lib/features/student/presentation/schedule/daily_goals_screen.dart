import 'package:flutter/material.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mục tiêu của một ngày, mở từ "Xem tất cả" ở Trang chủ.
/// Dùng chung [DailyGoalsStorage] với mục tiêu trong màn Lịch học.
class DailyGoalsScreen extends StatefulWidget {
  const DailyGoalsScreen({super.key, required this.date});

  final DateTime date;

  @override
  State<DailyGoalsScreen> createState() => _DailyGoalsScreenState();
}

class _DailyGoalsScreenState extends State<DailyGoalsScreen> {
  final _storage = DailyGoalsStorage.instance;
  final _controller = TextEditingController();

  List<DailyGoalItem> get _goals => _storage.getGoals(widget.date);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addGoal() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _storage.addGoal(widget.date, text);
      _controller.clear();
    });
  }

  void _toggleGoal(String id) {
    setState(() => _storage.toggleGoal(widget.date, id));
  }

  void _deleteGoal(String id) {
    setState(() => _storage.deleteGoal(widget.date, id));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final goals = _goals;
    final completedCount = goals.where((g) => g.isCompleted).length;

    return Scaffold(
      backgroundColor: context.surfaceBg,
      appBar: AppBar(
        title: Text(
          l10n.studentGoalsDayTitle(widget.date.day, widget.date.month),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProgressStrip(done: completedCount, total: goals.length),
            Divider(height: 1, thickness: 1, color: cs.outlineVariant),
            Expanded(
              child: goals.isEmpty
                  ? SingleChildScrollView(
                      child: AppStateView(
                        icon: Icons.flag_outlined,
                        title: l10n.studentGoalsEmptyTitle,
                        message: l10n.studentGoalsEmptySubtitle,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      itemCount: goals.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        thickness: 1,
                        indent: AppSpacing.lg + 40,
                        color: cs.outlineVariant,
                      ),
                      itemBuilder: (context, index) {
                        final goal = goals[index];
                        return _GoalRow(
                          goal: goal,
                          onToggle: () => _toggleGoal(goal.id),
                          onDelete: () => _deleteGoal(goal.id),
                        );
                      },
                    ),
            ),
            _AddBar(controller: _controller, onAdd: _addGoal),
          ],
        ),
      ),
    );
  }
}

/// Dải tiến độ phẳng: vòng % + đếm + thanh.
class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final value = total == 0 ? 0.0 : done / total;
    final allDone = total > 0 && done == total;
    return Container(
      color: cs.surface,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          ScoreRing(
            value: value,
            size: 56,
            stroke: 6,
            color: allDone ? context.tokens.success : cs.primary,
          ),
          AppSpacing.hGap16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.studentGoalsCompletedCount(done, total),
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                AppSpacing.vGap8,
                AppProgressBar(
                  value: value,
                  height: 6,
                  color: allDone ? context.tokens.success : cs.primary,
                  trackColor: cs.surfaceContainerHigh,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.goal,
    required this.onToggle,
    required this.onDelete,
  });

  final DailyGoalItem goal;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final done = goal.isCompleted;
    return Dismissible(
      key: Key(goal.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        color: cs.errorContainer,
        child: Icon(Icons.delete_outline_rounded, color: cs.onErrorContainer),
      ),
      child: InkWell(
        onTap: onToggle,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Semantics(
                checked: done,
                child: AnimatedContainer(
                  duration: AppMotion.reduced(context)
                      ? Duration.zero
                      : AppMotion.fast,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? cs.primary : Colors.transparent,
                    border: Border.all(
                      color: done ? cs.primary : cs.outline,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 16, color: cs.onPrimary)
                      : null,
                ),
              ),
              AppSpacing.hGap16,
              Expanded(
                child: Text(
                  goal.title,
                  style: tt.bodyLarge?.copyWith(
                    color: done ? cs.onSurfaceVariant : cs.onSurface,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                icon: Icon(Icons.close_rounded, color: cs.onSurfaceVariant),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ô thêm mục tiêu dính đáy.
class _AddBar extends StatelessWidget {
  const _AddBar({required this.controller, required this.onAdd});

  final TextEditingController controller;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.sm,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => onAdd(),
                decoration: InputDecoration(
                  hintText: l10n.studentGoalsAddHint,
                  filled: true,
                  fillColor: cs.surfaceContainerHigh,
                  isDense: true,
                  prefixIcon: const Icon(Icons.flag_outlined),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.borderXl,
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderXl,
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderXl,
                    borderSide: BorderSide(color: cs.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            AppSpacing.hGap8,
            IconButton.filled(
              onPressed: onAdd,
              tooltip: l10n.studentGoalsAddHint,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
