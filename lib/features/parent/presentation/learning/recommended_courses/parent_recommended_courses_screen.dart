import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/widgets/ai_advisor_banner.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/widgets/course_consultation_card.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/widgets/course_filter_chips.dart';
import 'package:study/features/parent/presentation/learning/recommended_courses/widgets/recommended_course_card.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn hình Gợi ý Khóa học (Recommended Courses) dành cho Phụ huynh.
///
/// Danh sách các chuyên đề và khóa học đề xuất cá nhân hoá dựa trên
/// phân tích sư phạm và lỗ hổng kiến thức thực tế của học sinh.
class ParentRecommendedCoursesScreen extends StatefulWidget {
  const ParentRecommendedCoursesScreen({
    super.key,
    required this.childId,
    required this.childName,
    this.className = '10A1',
    this.repository,
  });

  final String childId;
  final String childName;
  final String className;
  final ParentLearningRepository? repository;

  @override
  State<ParentRecommendedCoursesScreen> createState() =>
      _ParentRecommendedCoursesScreenState();
}

class _ParentRecommendedCoursesScreenState
    extends State<ParentRecommendedCoursesScreen> {
  late final ParentLearningRepository _repo;
  List<ParentRecommendedCourseItem> _courses = [];
  bool _isLoading = true;
  Object? _error;
  String _selectedFilter = 'all';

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
    _fetchCourses();
  }

  Future<void> _fetchCourses() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await _repo.getRecommendedCourses(widget.childId);
      if (mounted) {
        setState(() {
          _courses = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _isLoading = false;
        });
      }
    }
  }

  List<ParentRecommendedCourseItem> get _filteredCourses {
    if (_selectedFilter == 'all') return _courses;
    if (_selectedFilter == 'best_match') {
      return _courses.where((c) => (c.matchPercent ?? 0) >= 90).toList();
    }
    return _courses.where((c) => c.categoryFilter == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        backgroundColor: surfaceBg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: const Color(0xFF0F172A),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Tên con dài → cắt bằng ellipsis thay vì tràn khỏi AppBar
                Flexible(
                  child: Text(
                    l10n.parentRecommendedAppBarTitle(widget.childName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tt.titleMedium?.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    widget.className,
                    style: tt.labelSmall?.copyWith(
                      color: const Color(0xFF2563EB),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              _courses.isNotEmpty && _courses.every((c) => !c.isPreview)
                  ? AppLocalizations.of(context)!.parentRecommendedRuleSubtitle
                  : l10n.parentRecommendedSkillSubtitle,
              style: tt.bodySmall?.copyWith(color: cs.slate500),
            ),
          ],
        ),
        actions: [
          // Chưa có bộ lọc học phí / lịch học => disable thay vì báo giả
          IconButton(
            icon: const Icon(Icons.tune_rounded, size: 22),
            color: const Color(0xFF0F172A),
            tooltip: AppLocalizations.of(context)!.parentLabelUnavailable(
              AppLocalizations.of(context)!.parentAdvancedFilter,
            ),
            onPressed: null,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error case final error?) {
      return Center(
        child: Padding(
          padding: AppSpacing.paddingXl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Color(0xFFDC2626),
              ),
              const SizedBox(height: 12),
              Text(
                parentApiErrorMessage(AppLocalizations.of(context)!, error),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchCourses,
                child: Text(AppLocalizations.of(context)!.tryAgainButton),
              ),
            ],
          ),
        ),
      );
    }

    // API trả rỗng => empty state, không dựng banner AI/học kỳ mẫu
    if (_courses.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchCourses,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
          children: [_buildNoSourceState()],
        ),
      );
    }

    final courses = _filteredCourses;
    final isPreview = _courses.every((c) => c.isPreview);

    return RefreshIndicator(
      onRefresh: _fetchCourses,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPreview) ...[
              const ParentPreviewDataBanner(),
              const SizedBox(height: 12),
            ],
            // Banner AI + chip danh mục mẫu chỉ cho preview; API gợi ý theo luật
            if (isPreview) ...[
              // 1. Banner Cố vấn AI & Giáo viên
              AiAdvisorBanner(childName: widget.childName),
              const SizedBox(height: 16),

              // 2. Filter chips cuộn ngang
              CourseFilterChips(
                selectedFilter: _selectedFilter,
                childName: widget.childName,
                onSelected: (key) {
                  setState(() {
                    _selectedFilter = key;
                  });
                },
              ),
              const SizedBox(height: 20),
            ],

            // 3. Tiêu đề danh sách đề xuất
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.parentRecommendedListHeader(
                    widget.childName.toUpperCase(),
                    courses.length,
                  ),
                  style: tt.labelMedium?.copyWith(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
                if (isPreview)
                  Text(
                    'Học kỳ II · 2024',
                    style: tt.bodySmall?.copyWith(
                      color: const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // 4. Danh sách Course Cards
            if (courses.isEmpty)
              _buildEmptyState()
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: courses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final course = courses[index];
                  return RecommendedCourseCard(
                    course: course,
                    onTap: () => _openCourseDetail(context, course.id),
                  );
                },
              ),

            const SizedBox(height: 24),

            // 5. Khối tư vấn 1-1 + Gọi Hotline
            // Chưa có API đặt lịch tư vấn / hotline thật => không truyền callback
            if (isPreview) ...[
              CourseConsultationCard(childName: widget.childName),
              const SizedBox(height: 28),
            ],

            // 6. Footer thương hiệu
            Center(
              child: Text(
                l10n.parentRecommendedFooter,
                style: tt.bodySmall?.copyWith(
                  color: const Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSourceState() {
    final tt = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 40,
            color: Color(0xFF64748B),
          ),
          const SizedBox(height: 10),
          Text(
            AppLocalizations.of(
              context,
            )!.parentRecommendedEmptyTitle(widget.childName),
            textAlign: TextAlign.center,
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.parentRecommendedEmptyMessage,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 40,
            color: Color(0xFF16A34A),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.parentRecommendedOnTrack(widget.childName),
            textAlign: TextAlign.center,
            style: tt.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.parentRecommendedNoSupplementary,
            textAlign: TextAlign.center,
            style: tt.bodyMedium?.copyWith(color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  void _openCourseDetail(BuildContext context, String courseId) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ParentCourseDetailScreen(
          courseId: courseId,
          childName: widget.childName,
          childId: widget.childId,
        ),
      ),
    );
  }
}
