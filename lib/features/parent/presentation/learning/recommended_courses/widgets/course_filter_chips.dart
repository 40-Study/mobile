import 'package:flutter/material.dart';
import 'package:study/l10n/app_localizations.dart';

/// Bộ lọc dạng chip ngang cho danh sách khóa học đề xuất
class CourseFilterChips extends StatelessWidget {
  const CourseFilterChips({
    super.key,
    required this.selectedFilter,
    required this.childName,
    required this.onSelected,
  });

  final String selectedFilter;
  final String childName;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final filters = [
      {'key': 'all', 'label': l10n.all},
      {
        'key': 'best_match',
        'label': l10n.parentRecommendedFilterBestMatch(childName),
      },
      {'key': 'toan', 'label': l10n.parentRecommendedFilterMath},
      {'key': 'tieng_anh', 'label': l10n.parentRecommendedFilterEnglish},
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = filters[index];
          final key = item['key']!;
          final label = item['label']!;
          final isSelected = selectedFilter == key;

          return GestureDetector(
            onTap: () => onSelected(key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    color: isSelected ? Colors.white : const Color(0xFF334155),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
