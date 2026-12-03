import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/search/search_bloc.dart';
import 'package:study/features/student/bloc/search/search_event.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Tab gạch chân: Tất cả, Khóa học, Bài học, Trắc nghiệm.
class FilterTabs extends StatelessWidget {
  const FilterTabs({super.key, required this.currentFilter});

  final SearchFilter currentFilter;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final duration = AppMotion.of(context, AppMotion.fast);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          children: [
            for (final filter in SearchFilter.values)
              Semantics(
                selected: currentFilter == filter,
                button: true,
                child: InkWell(
                  key: ValueKey('search-filter-${filter.name}'),
                  onTap: () => context.read<SearchBloc>().add(
                    SearchFilterChanged(filter),
                  ),
                  child: AnimatedContainer(
                    duration: duration,
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 3,
                          color: currentFilter == filter
                              ? cs.primary
                              : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      _label(AppLocalizations.of(context)!, filter),
                      style: tt.labelLarge?.copyWith(
                        color: currentFilter == filter
                            ? cs.primary
                            : cs.onSurfaceVariant,
                        fontWeight: currentFilter == filter
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _label(AppLocalizations l10n, SearchFilter filter) => switch (filter) {
    SearchFilter.all => l10n.studentSearchAll,
    SearchFilter.course => l10n.studentSearchCourse,
    SearchFilter.lesson => l10n.studentSearchLesson,
    SearchFilter.quiz => l10n.studentSearchQuiz,
  };
}
