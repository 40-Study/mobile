import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn hình Chi tiết Khóa học Gợi ý (Course Detail) dành cho Phụ huynh.
///
/// Thể hiện đầy đủ lý do sư phạm gợi ý cho con, thông số lớp học,
/// đề cương 4 chuyên đề cốt lõi và chính sách hoàn phí bảo vệ phụ huynh.
class ParentCourseDetailScreen extends StatefulWidget {
  const ParentCourseDetailScreen({
    super.key,
    required this.courseId,
    required this.childName,
    this.childId,
    this.repository,
  });

  final String courseId;
  final String childName;
  final String? childId;
  final ParentLearningRepository? repository;

  @override
  State<ParentCourseDetailScreen> createState() =>
      _ParentCourseDetailScreenState();
}

class _ParentCourseDetailScreenState extends State<ParentCourseDetailScreen> {
  late final ParentLearningRepository _repo;
  ParentRecommendedCourseDetailModel? _course;
  bool _isLoading = true;
  String? _errorMessage;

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
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await _repo.getRecommendedCourseDetail(
        widget.courseId,
        childId: widget.childId,
      );
      if (mounted) {
        setState(() {
          _course = detail;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = parentApiErrorMessage(
            AppLocalizations.of(context)!,
            e,
            fallback: AppLocalizations.of(context)!.parentCourseLoadFailed,
          );
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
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
        title: Text(
          l10n.parentCourseDetailTitle,
          style: textTheme.titleLarge?.copyWith(
            color: const Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          // Chưa có link share/API wishlist cho parent → disable
          IconButton(
            icon: const Icon(Icons.share_outlined, size: 21),
            tooltip: AppLocalizations.of(context)!.parentLabelUnavailable(
              AppLocalizations.of(context)!.parentCourseShare,
            ),
            onPressed: null,
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded, size: 23),
            tooltip: AppLocalizations.of(context)!.parentLabelUnavailable(
              AppLocalizations.of(context)!.parentCourseSave,
            ),
            onPressed: null,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(context),
      bottomNavigationBar: _course != null
          ? _buildBottomStickyBar(context)
          : null,
    );
  }

  Widget _buildBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null || _course == null) {
      return Center(
        child: Padding(
          padding: AppSpacing.paddingXl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _errorMessage != null
                    ? Icons.error_outline_rounded
                    : Icons.info_outline_rounded,
                size: 48,
                color: _errorMessage != null
                    ? const Color(0xFFDC2626)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(height: 12),
              Text(
                // null = chưa có API gợi ý cho con thật
                _errorMessage ??
                    AppLocalizations.of(context)!.parentCourseNoRecommendation,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchDetail,
                child: Text(l10n.tryAgainButton),
              ),
            ],
          ),
        ),
      );
    }

    final course = _course!;

    return RefreshIndicator(
      onRefresh: _fetchDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (course.isPreview)
              const ParentPreviewDataBanner(
                margin: EdgeInsets.only(bottom: 12),
              ),
            // 1. Tag trên cùng
            Row(
              children: [
                if (course.subjectTag case final subjectTag?) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      subjectTag,
                      style: textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 13,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.parentCourseSuggestedFor(widget.childName),
                        style: textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFD97706),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 2. Tên khóa học & mô tả phụ
            Text(
              course.courseName,
              style: textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            if (course.subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                course.subtitle,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF475569),
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 10),

            // 3. Đánh giá sao & số học viên (ẩn phần API không có)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (course.rating case final rating?) ...[
                  const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: Color(0xFFF59E0B),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    rating.toStringAsFixed(1),
                    style: textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (course.reviewCount case final reviews?)
                    Text(
                      ' (${AppLocalizations.of(context)!.parentCourseReviews(reviews)}) • ',
                      style: textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF64748B),
                      ),
                    ),
                ],
                if (course.studentCount case final students?) ...[
                  const Icon(
                    Icons.people_outline_rounded,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    AppLocalizations.of(
                      context,
                    )!.parentCourseStudents(students),
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // 4. Callout VÌ SAO GỢI Ý CHO CON? (Khối giá trị cốt lõi)
            _buildWhyRecommendedCallout(course),
            const SizedBox(height: 24),

            // 5. Khối Học phí & Hỗ trợ đóng phí
            if (course.tuitionFee != null) ...[
              _buildTuitionSection(course),
              const SizedBox(height: 28),
            ],

            // 6. Thông số chi tiết lớp học
            _buildSpecificationsSection(course),
            const SizedBox(height: 28),

            // 7. Đề cương: preview có module; API chỉ có objectives
            if (course.syllabusModules.isNotEmpty) ...[
              _buildSyllabusSection(course),
              const SizedBox(height: 24),
            ] else if (course.objectives.isNotEmpty) ...[
              _buildObjectivesSection(course),
              const SizedBox(height: 24),
            ],

            // 8. Cam kết 40Study (chỉ có ở dữ liệu mẫu)
            if (course.guaranteeNote != null) ...[
              _buildGuaranteeCard(course),
              const SizedBox(height: 24),
            ],
          ],
        ),
      ),
    );
  }

  /// Khối Callout: VÌ SAO GỢI Ý CHO MINH?
  Widget _buildWhyRecommendedCallout(
    ParentRecommendedCourseDetailModel course,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: const Color(0xFFBFDBFE), width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
                borderRadius: BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: Color(0xFF2563EB),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.parentCourseWhyRecommended(
                                widget.childName.toUpperCase(),
                              ),
                              style: textTheme.titleSmall?.copyWith(
                                color: const Color(0xFF1E3A8A),
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                        // Backend gợi ý theo luật => không gắn nhãn AI
                        if (course.isPreview)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFBFDBFE),
                              ),
                            ),
                            child: Text(
                              l10n.parentCourseAiPedagogy,
                              style: textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF2563EB),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!course.isPreview)
                      Text(
                        course.whyRecommendedReason,
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF334155),
                          height: 1.45,
                        ),
                      )
                    else
                      RichText(
                        text: TextSpan(
                          style: textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFF334155),
                            height: 1.45,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  'Khóa học này tập trung vào dạng bài mà '
                                  '${widget.childName} đang có tỷ lệ làm đúng ',
                            ),
                            const TextSpan(
                              text: '60%',
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const TextSpan(
                              text:
                                  ' ở 2 buổi học gần nhất. Giúp củng cố phương '
                                  'pháp giải và tăng tốc độ làm bài thi.',
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Khối hiển thị học phí, giảm giá và cam kết hoàn tiền
  Widget _buildTuitionSection(ParentRecommendedCourseDetailModel course) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.parentCourseTuitionPackage,
          style: textTheme.labelSmall?.copyWith(
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              course.isFree
                  ? AppLocalizations.of(context)!.parentRecommendedFree
                  : _formatCurrency(course.tuitionFee ?? 0),
              style: textTheme.headlineLarge?.copyWith(
                color: const Color(0xFF2563EB),
                fontWeight: FontWeight.w800,
              ),
            ),
            if (course.originalFee case final original?) ...[
              const SizedBox(width: 10),
              Text(
                _formatCurrency(original),
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF94A3B8),
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
            if (course.discountLabel case final discountLabel?) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  discountLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF15803D),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (course.feeSupportText case final feeSupportText?) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                size: 16,
                color: Color(0xFF16A34A),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  feeSupportText,
                  style: textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF475569),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Khối danh sách 6 thông số chi tiết lớp học
  Widget _buildSpecificationsSection(
    ParentRecommendedCourseDetailModel course,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final level = switch (course.level) {
      'beginner' => l10n.parentCourseLevelBeginner,
      'intermediate' => l10n.parentCourseLevelIntermediate,
      'advanced' => l10n.parentCourseLevelAdvanced,
      'all_levels' => l10n.parentCourseLevelAll,
      _ => null,
    };
    final specs = <Map<String, Object?>>[
      if (level != null)
        {
          'icon': Icons.signal_cellular_alt_rounded,
          'label': l10n.parentCourseSpecLevel,
          'value': level,
          'isHighlight': false,
        },
      if (course.totalLessons case final lessons? when lessons > 0)
        {
          'icon': Icons.play_lesson_outlined,
          'label': l10n.parentCourseSpecLessons,
          'value': l10n.parentRecommendedLessons(lessons),
          'isHighlight': false,
        },
      if (course.totalDurationMinutes case final minutes? when minutes > 0)
        {
          'icon': Icons.hourglass_empty_rounded,
          'label': l10n.parentCourseSpecDuration,
          'value': l10n.parentCourseDurationMinutes(minutes),
          'isHighlight': false,
        },
      {
        'icon': Icons.school_outlined,
        'label': l10n.parentCourseSpecAgeLevel,
        'value': course.targetGrade,
        'isHighlight': false,
      },
      {
        'icon': Icons.hourglass_empty_rounded,
        'label': l10n.parentCourseSpecDuration,
        'value': course.durationText,
        'isHighlight': false,
      },
      {
        'icon': Icons.calendar_today_outlined,
        'label': l10n.parentCourseSpecFixedSchedule,
        'value': course.scheduleFixed,
        'isHighlight': true,
      },
      {
        'icon': Icons.laptop_chromebook_rounded,
        'label': l10n.parentCourseSpecFormat,
        'value': course.formatText,
        'isHighlight': false,
      },
      {
        'icon': Icons.menu_book_rounded,
        'label': l10n.parentCourseSpecMaterials,
        'value': course.materialsText,
        'isHighlight': false,
      },
      {
        'icon': Icons.person_outline_rounded,
        'label': l10n.parentCourseSpecInstructor,
        'value': course.teacherName,
        'isHighlight': false,
        'isTeacher': course.isTeacherVerified,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.parentCourseSpecsHeader,
          style: textTheme.labelSmall?.copyWith(
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: AppRadius.borderLg,
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            // Bỏ thông số API không trả (value null)
            children: specs.where((item) => item['value'] != null).map((item) {
              final isHighlight = item['isHighlight'] as bool;
              final isTeacher = item['isTeacher'] as bool? ?? false;

              return Padding(
                padding: AppSpacing.paddingVerticalSm,
                child: Row(
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 18,
                      color: const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: Text(
                        item['label'] as String,
                        style: textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              item['value'] as String,
                              textAlign: TextAlign.end,
                              style: textTheme.titleSmall?.copyWith(
                                color: isHighlight
                                    ? const Color(0xFF1D4ED8)
                                    : const Color(0xFF0F172A),
                                fontWeight: isHighlight
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (isTeacher) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 15,
                              color: Color(0xFF2563EB),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Khối Đề cương học tập cốt lõi 4 chuyên đề
  Widget _buildSyllabusSection(ParentRecommendedCourseDetailModel course) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.parentCourseSyllabusHeader,
              style: textTheme.labelSmall?.copyWith(
                color: const Color(0xFF94A3B8),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              l10n.parentCourseSyllabusCount(course.syllabusModules.length),
              style: textTheme.labelMedium?.copyWith(
                color: const Color(0xFF2563EB),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: course.syllabusModules.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final mod = course.syllabusModules[index];
            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${mod.order}',
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                mod.title,
                                style: textTheme.titleSmall?.copyWith(
                                  color: const Color(0xFF0F172A),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              mod.sessionCountLabel,
                              style: textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          mod.description,
                          style: textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF64748B),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Mục tiêu khóa học (objectives của CourseResponseDTO)
  Widget _buildObjectivesSection(ParentRecommendedCourseDetailModel course) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.parentCourseObjectives,
          style: textTheme.labelSmall?.copyWith(
            color: const Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        for (final objective in course.objectives)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: Color(0xFF16A34A),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    objective,
                    style: textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF334155),
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Khối Cam kết bảo vệ quyền lợi phụ huynh của 40Study
  Widget _buildGuaranteeCard(ParentRecommendedCourseDetailModel course) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 20,
            color: Color(0xFF16A34A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF166534),
                  height: 1.45,
                ),
                children: [
                  TextSpan(
                    text: l10n.parentCourseGuaranteeLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: course.guaranteeNote ?? ''),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Khối Sticky Button ở đáy màn hình
  Widget _buildBottomStickyBar(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: const Color(0xFFE2E8F0).withValues(alpha: 0.8),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              // Backend chặn parent mua khóa (parentCannotPurchase) → disable
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  // Style ở ButtonStyle để giữ màu foreground/disabled của nút
                  textStyle: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.borderMd,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.parentLabelUnavailable(
                        AppLocalizations.of(context)!.parentCourseRegister,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Cam kết hoàn phí chỉ có ở dữ liệu mẫu, API không trả
                if (_course?.isPreview ?? false) ...[
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 14,
                    color: Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    AppLocalizations.of(context)!.parentCourseRefundGuarantee,
                    style: textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Text(
                    '  •  ',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                ],
                // Chưa có API yêu cầu tư vấn → chỉ hiện nhãn, không tap giả
                Text(
                  AppLocalizations.of(context)!.parentLabelUnavailable(
                    AppLocalizations.of(context)!.parentCourseConsultation,
                  ),
                  style: textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF94A3B8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _formatCurrency(int amount) {
    final buffer = StringBuffer();
    final str = amount.toString();
    var count = 0;
    for (var i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count % 3 == 0 && i > 0) {
        buffer.write('.');
      }
    }
    return '${buffer.toString().split('').reversed.join()}đ';
  }
}
