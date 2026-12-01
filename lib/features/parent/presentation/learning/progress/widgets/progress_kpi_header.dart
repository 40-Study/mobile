import 'package:flutter/material.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/l10n/app_localizations.dart';

/// Khối hiển thị 2 thẻ KPI tổng quan tiến độ học tập trên cùng
class ProgressKpiHeader extends StatelessWidget {
  const ProgressKpiHeader({super.key, required this.overview});

  final ParentProgressOverviewModel overview;

  @override
  Widget build(BuildContext context) {
    // Thiếu trang => ghi rõ bộ đếm chỉ trên khóa đã tải
    final l10n = AppLocalizations.of(context)!;
    final countScope = overview.isPartial
        ? l10n.parentProgressLoadedScope(
            overview.loadedCourseCount ?? 0,
            overview.activeCourseCount,
          )
        : '';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Thẻ 1: tổng lượt ghi danh, gồm cả khóa đã hoàn thành
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.parentProgressEnrolledCourses,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${overview.activeCourseCount}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    countScope +
                        l10n.parentProgressStudyingCompleted(
                          overview.studyingCourseCount,
                          overview.completedCourseCount,
                        ),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Thẻ 2: Tiến độ trung bình
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TIẾN ĐỘ TRUNG BÌNH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF64748B),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatPercent(overview.averageProgressPercent),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        overview.averageProgressPercent == null
                            ? Icons.info_outline_rounded
                            : Icons.check_circle_rounded,
                        size: 13,
                        color: overview.averageProgressPercent == null
                            ? const Color(0xFF64748B)
                            : const Color(0xFF16A34A),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          overview.progressStatusText ??
                              _progressStatusText(l10n, overview),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: overview.averageProgressPercent == null
                                ? const Color(0xFF64748B)
                                : const Color(0xFF16A34A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// null = chưa có dữ liệu, khác 0% hợp lệ
String _formatPercent(double? value) {
  if (value == null) return '—';
  return '${(value * 100).round()}%';
}

// Mô tả tiến độ cho dữ liệu API (preview có text sẵn)
String _progressStatusText(
  AppLocalizations l10n,
  ParentProgressOverviewModel overview,
) {
  if (overview.averageProgressPercent == null) {
    return l10n.parentProgressNoData;
  }
  final loaded = overview.loadedCourseCount ?? overview.activeCourseCount;
  return overview.isPartial
      ? l10n.parentProgressAverageOfLoaded(loaded, overview.activeCourseCount)
      : l10n.parentProgressAverageOf(loaded);
}
