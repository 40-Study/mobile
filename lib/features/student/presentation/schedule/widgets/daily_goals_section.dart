import 'package:flutter/material.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'empty_goals.dart';
import 'goal_tile.dart';

class DailyGoalsSection extends StatefulWidget {
  const DailyGoalsSection({super.key, required this.date});

  final DateTime date;

  @override
  State<DailyGoalsSection> createState() => _DailyGoalsSectionState();
}

class _DailyGoalsSectionState extends State<DailyGoalsSection> {
  final _storage = DailyGoalsStorage.instance;
  final _controller = TextEditingController();
  final _customCategoryController = TextEditingController();
  bool _isAdding = false;
  String _selectedCategory = 'Học tập';

  static const _predefinedCategories = [
    ('Học tập', Icons.auto_stories_rounded),
    ('Bài tập', Icons.edit_note_rounded),
    ('Khóa học', Icons.school_rounded),
    ('Ôn tập', Icons.restart_alt_rounded),
    ('Khác', Icons.label_outline_rounded),
  ];

  List<DailyGoalItem> get _goals => _storage.getGoals(widget.date);

  @override
  void didUpdateWidget(covariant DailyGoalsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.date != oldWidget.date) {
      _isAdding = false;
      _controller.clear();
      _customCategoryController.clear();
      _selectedCategory = 'Học tập';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void _addGoal([String? customText]) {
    final text = customText ?? _controller.text.trim();
    if (text.isEmpty) return;

    final String effectiveCategory;
    if (_selectedCategory == 'Khác') {
      final customName = _customCategoryController.text.trim();
      effectiveCategory = customName.isNotEmpty ? customName : 'Khác';
    } else {
      effectiveCategory = _selectedCategory;
    }

    setState(() {
      _storage.addGoal(widget.date, text, category: effectiveCategory);
      _controller.clear();
      _customCategoryController.clear();
      _selectedCategory = 'Học tập';
      _isAdding = false;
    });
  }

  void _toggleGoal(String id) {
    setState(() {
      _storage.toggleGoal(widget.date, id);
    });
  }

  void _deleteGoal(String id) {
    setState(() {
      _storage.deleteGoal(widget.date, id);
    });
  }

  String _getMotivationalQuote(
    AppLocalizations l10n,
    double progress,
    int total,
  ) {
    if (total == 0) return l10n.studentGoalsQuoteEmpty;
    if (progress >= 1.0) return l10n.studentGoalsQuoteAllDone;
    if (progress >= 0.5) return l10n.studentGoalsQuoteHalf;
    if (progress > 0) return l10n.studentGoalsQuoteStarted;
    return l10n.studentGoalsQuoteNone;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tokens = context.tokens;
    final goals = _goals;
    final completedCount = goals.where((g) => g.isCompleted).length;
    final progress = goals.isEmpty ? 0.0 : completedCount / goals.length;
    final allDone = goals.isNotEmpty && completedCount == goals.length;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Tiêu đề mục + huy hiệu tiến độ
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  l10n.studentGoalsTodayTitle,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            AppSpacing.hGap8,
            // Flexible để huy hiệu co lại khi màn hẹp/chữ lớn
            Flexible(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: goals.isEmpty
                      ? cs.surfaceContainerHigh
                      : tokens.successContainer,
                  borderRadius: AppRadius.borderFull,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 2,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    goals.isEmpty
                        ? l10n.studentGoalsZeroBadge
                        : l10n.studentGoalsDoneBadge(
                            completedCount,
                            goals.length,
                          ),
                    style: tt.labelSmall?.copyWith(
                      color: goals.isEmpty
                          ? cs.onSurfaceVariant
                          : tokens.onSuccessContainer,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ],
        ),
        AppSpacing.vGap4,
        Text(
          _getMotivationalQuote(l10n, progress, goals.length),
          style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),

        // 2. Thanh tiến độ (chỉ khi đã có mục tiêu)
        if (goals.isNotEmpty) ...[
          AppSpacing.vGap8,
          ClipRRect(
            borderRadius: AppRadius.borderFull,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: AppMotion.of(context, AppMotion.medium),
              curve: AppMotion.standard,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: AppSpacing.sm,
                backgroundColor: cs.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation<Color>(
                  allDone ? tokens.success : cs.primary,
                ),
              ),
            ),
          ),
        ],
        AppSpacing.vGap8,

        // 3. Danh sách mục tiêu (dòng phẳng) hoặc trạng thái trống
        if (goals.isEmpty && !_isAdding)
          EmptyGoals(onAdd: () => setState(() => _isAdding = true))
        else ...[
          for (var index = 0; index < goals.length; index++) ...[
            if (index > 0)
              Divider(height: 1, thickness: 1, color: cs.outlineVariant),
            GoalTile(
              goal: goals[index],
              onToggle: () => _toggleGoal(goals[index].id),
              onDelete: () => _deleteGoal(goals[index].id),
            ),
          ],

          // 4. Thêm mục tiêu
          AppSpacing.vGap8,
          if (_isAdding)
            _buildAddInput(cs, tt)
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: l10n.studentGoalsAddForToday,
                icon: Icons.add_rounded,
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: () => setState(() => _isAdding = true),
              ),
            ),
        ],
      ],
    );
  }

  Color _categoryColor(String name) {
    final cs = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    return switch (name) {
      'Học tập' => tokens.success,
      'Bài tập' => tokens.streak,
      'Khóa học' => cs.primary,
      'Ôn tập' => cs.tertiary,
      _ => cs.secondary,
    };
  }

  Widget _buildAddInput(ColorScheme cs, TextTheme tt) {
    final isCustomCategory = _selectedCategory == 'Khác';
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: AppRadius.borderLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.studentGoalsAddForToday,
            style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          AppSpacing.vGap8,
          TextField(
            controller: _controller,
            autofocus: true,
            style: tt.bodyMedium,
            maxLines: 2,
            minLines: 1,
            decoration: InputDecoration(
              hintText: l10n.studentGoalsNewHint,
              isDense: true,
              filled: true,
              fillColor: cs.surfaceContainerLowest,
            ),
            onSubmitted: (_) => _addGoal(),
          ),
          AppSpacing.vGap12,

          // Phân loại
          Text(
            l10n.studentGoalsCategoryPrompt,
            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap4,
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs + 2,
            children: _predefinedCategories.map((cat) {
              final name = cat.$1;
              final color = _categoryColor(name);
              final isSelected = _selectedCategory == name;
              return ChoiceChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: Icon(cat.$2, size: AppIconSize.sm, color: color),
                label: Text(goalCategoryLabel(l10n, name)),
                labelStyle: tt.labelMedium?.copyWith(
                  color: isSelected ? color : cs.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                selectedColor: color.withValues(alpha: 0.14),
                backgroundColor: cs.surfaceContainerLowest,
                side: BorderSide(color: isSelected ? color : cs.outlineVariant),
                shape: const StadiumBorder(),
                onSelected: (_) => setState(() => _selectedCategory = name),
              );
            }).toList(),
          ),

          // Tên phân loại riêng (khi chọn 'Khác')
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.medium),
            curve: AppMotion.standard,
            child: isCustomCategory
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: TextField(
                      controller: _customCategoryController,
                      maxLength: 20,
                      style: tt.bodyMedium,
                      decoration: InputDecoration(
                        hintText: l10n.studentGoalsCustomCategoryHint,
                        counterText: '',
                        isDense: true,
                        filled: true,
                        fillColor: cs.surfaceContainerLowest,
                        prefixIcon: const Icon(
                          Icons.edit_outlined,
                          size: AppIconSize.sm,
                        ),
                      ),
                      onSubmitted: (_) => _addGoal(),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          AppSpacing.vGap12,

          // Gợi ý nhanh
          Text(
            l10n.studentGoalsSuggestionPrompt,
            style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
          AppSpacing.vGap4,
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs + 2,
            children: [
              _buildQuickChip(l10n.studentGoalsSuggestLesson, 'Khóa học'),
              _buildQuickChip(l10n.studentGoalsSuggestQuiz, 'Bài tập'),
              _buildQuickChip(l10n.studentGoalsSuggestReview, 'Ôn tập'),
            ],
          ),
          AppSpacing.vGap12,

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.cancel,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => setState(() {
                    _isAdding = false;
                    _controller.clear();
                    _customCategoryController.clear();
                    _selectedCategory = 'Học tập';
                  }),
                ),
              ),
              AppSpacing.hGap8,
              Expanded(
                child: AppButton(
                  label: l10n.studentGoalsAddButton,
                  icon: Icons.add_rounded,
                  onPressed: _addGoal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickChip(String label, [String? suggestedCategory]) {
    final cs = Theme.of(context).colorScheme;
    return ActionChip(
      label: Text(label),
      labelStyle: Theme.of(
        context,
      ).textTheme.labelMedium?.copyWith(color: cs.primary),
      backgroundColor: cs.surfaceContainerLowest,
      side: BorderSide(color: cs.outlineVariant),
      shape: const StadiumBorder(),
      onPressed: () {
        final text = label.substring(label.indexOf(' ') + 1); // strip emoji
        _controller.text = text;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
        if (suggestedCategory != null) {
          setState(() {
            _selectedCategory = suggestedCategory;
          });
        }
      },
    );
  }
}
