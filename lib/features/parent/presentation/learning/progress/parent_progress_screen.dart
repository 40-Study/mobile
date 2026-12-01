import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/home/widgets/family_scope_selector.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/learning/progress/widgets/course_progress_card.dart';
import 'package:study/features/parent/presentation/learning/progress/widgets/progress_kpi_header.dart';
import 'package:study/features/parent/presentation/learning/progress/widgets/teacher_homeroom_note_card.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

/// Màn hình Tiến độ học tập của con dành cho phụ huynh
class ParentProgressScreen extends StatefulWidget {
  const ParentProgressScreen({super.key, this.initialChildId, this.repository});

  final String? initialChildId;
  final ParentLearningRepository? repository;

  @override
  State<ParentProgressScreen> createState() => _ParentProgressScreenState();
}

class _ParentProgressScreenState extends State<ParentProgressScreen> {
  late final ParentLearningRepository _repo;

  bool _isLoading = true;
  List<FamilyScopeChild> _children = [];
  String? _selectedChildId;
  ParentProgressScreenData? _progressData;
  // Lỗi API tách riêng, không hiển thị như tổng quan rỗng
  String? _errorMessage;
  int _loadSession = 0;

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
    _selectedChildId = widget.initialChildId;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final session = ++_loadSession;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final children = await _repo.getChildren();
      if (!_isCurrent(session)) return;

      // Hiện selector ngay để có thể đổi con khi tiến độ còn đang tải
      setState(() {
        _children = children;
        if (_selectedChildId == null && children.isNotEmpty) {
          _selectedChildId = children.first.id;
        }
      });

      await _fetchProgressData(session: session);
    } catch (e) {
      if (_isCurrent(session)) setState(() => _errorMessage = _formatError(e));
    } finally {
      if (_isCurrent(session)) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Chỉ phiên tải mới nhất được ghi state, chống response cũ khi đổi con
  bool _isCurrent(int session) => mounted && session == _loadSession;

  Future<void> _refreshProgress() => _fetchProgressData();

  Future<void> _fetchProgressData({int? session}) async {
    final current = session ?? ++_loadSession;
    final childId = _selectedChildId;
    // Chưa liên kết con => không gọi API với id rỗng
    if (childId == null || childId.isEmpty) {
      if (_isCurrent(current)) setState(() => _progressData = null);
      return;
    }
    try {
      final data = await _repo.getProgressOverview(childId);
      if (!_isCurrent(current)) return;
      setState(() {
        _progressData = data;
        _errorMessage = null;
      });
    } catch (e) {
      if (!_isCurrent(current)) return;
      setState(() {
        _progressData = null;
        _errorMessage = _formatError(e);
      });
    }
  }

  String _formatError(Object error) {
    final l10n = AppLocalizations.of(context)!;
    if (error is TimeoutException) {
      return l10n.parentProgressTimeout;
    }
    if (error is DioException) {
      final code = error.response?.statusCode;
      if (code == 403) {
        return l10n.parentProgressForbidden;
      }
      if (code == 404) return l10n.parentProgressChildNotFound;
    }
    return l10n.parentProgressLoadFailed;
  }

  String get _selectedChildName {
    for (final c in _children) {
      if (c.id == _selectedChildId) return c.name;
    }
    return AppLocalizations.of(context)!.parentChildDefaultName;
  }

  void _onChildChanged(String? childId) {
    if (childId == null || childId == _selectedChildId) return;
    final session = ++_loadSession;
    setState(() {
      _selectedChildId = childId;
      _isLoading = true;
      // Xóa data con cũ để không hiện dưới tên con mới
      _progressData = null;
      _errorMessage = null;
    });
    _fetchProgressData(session: session).whenComplete(() {
      if (_isCurrent(session)) {
        setState(() => _isLoading = false);
      }
    });
  }

  void _navigateToClassDetail(String classId) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ParentClassDetailScreen(
          classId: classId,
          childId: _selectedChildId,
          childName: _selectedChildName,
        ),
      ),
    );
  }

  void _navigateToHomeworkScreen() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ParentHomeworkScreen(
          initialChildId: _selectedChildId,
          initialFilterKey: 'all',
          repository: _repo,
        ),
      ),
    );
  }

  void _showCertificateBottomSheet(ParentCourseProgressItem course) {
    final textTheme = Theme.of(context).textTheme;
    final currentChild = _children.firstWhere(
      (c) => c.id == _selectedChildId,
      orElse: () => FamilyScopeChild.sample(
        id: 'sample',
        name: 'Minh',
        className: '10A1',
      ),
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEF3C7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.military_tech_rounded,
                  color: Color(0xFFD97706),
                  size: 40,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                AppLocalizations.of(context)!.parentCertificateTitle,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFB45309),
                  letterSpacing: 0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                course.courseName.isEmpty
                    ? AppLocalizations.of(context)!.parentCourseDefaultName
                    : course.courseName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(
                  context,
                )!.parentCertificateBody(currentChild.name),
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF475569),
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.parentCertificateRank,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.parentCertificateExcellent,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 1,
                      height: 24,
                      color: const Color(0xFFE2E8F0),
                    ),
                    Column(
                      children: [
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.parentCertificateIssueDate,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '28/09/2024',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(
                            context,
                          )!.parentCertificateDownloading,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(
                    AppLocalizations.of(context)!.parentCertificateDownload,
                  ),
                  style: ElevatedButton.styleFrom(
                    textStyle: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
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
        title: Text(
          l10n.parentProgressTitle,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        backgroundColor: surfaceBg,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            color: surfaceBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: FamilyScopeSelector(
              children: _children,
              selectedChildId: _selectedChildId,
              onSelected: _onChildChanged,
              showAllOption: false,
              compactEmpty: true,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _children.isEmpty
                  ? _loadInitialData
                  : _refreshProgress,
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                children: [
                  if (_errorMessage != null)
                    _ProgressMessageView(
                      icon: Icons.error_outline_rounded,
                      iconColor: const Color(0xFFDC2626),
                      title: AppLocalizations.of(
                        context,
                      )!.parentProgressLoadFailedTitle,
                      message: _errorMessage!,
                      onRetry: _children.isEmpty
                          ? _loadInitialData
                          : _refreshProgress,
                    )
                  else if (_children.isEmpty)
                    _ProgressMessageView(
                      icon: Icons.family_restroom_rounded,
                      title: AppLocalizations.of(
                        context,
                      )!.parentProgressNoChildTitle,
                      message: AppLocalizations.of(
                        context,
                      )!.parentProgressNoChildMessage,
                    )
                  else if (_progressData == null)
                    _ProgressMessageView(
                      icon: Icons.insights_outlined,
                      title: AppLocalizations.of(context)!.parentProgressNoData,
                      message: AppLocalizations.of(
                        context,
                      )!.parentProgressNoDataMessage,
                    ),
                  if (_errorMessage == null && _progressData != null) ...[
                    if (_progressData!.isPreview)
                      const ParentPreviewDataBanner(
                        margin: EdgeInsets.fromLTRB(16, 4, 16, 4),
                      ),
                    // Khối 2 KPI Cards
                    ProgressKpiHeader(overview: _progressData!.overview),
                    const SizedBox(height: 12),

                    // Tiêu đề danh sách khóa học
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text(
                        l10n.parentProgressTrackedCourses,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF64748B),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Danh sách các thẻ tiến độ khóa học
                    if (_progressData!.courses.isEmpty)
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF1F5F9),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.menu_book_outlined,
                                size: 28,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.parentProgressNoCourses,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.parentProgressNoCoursesBody(
                                _selectedChildName,
                              ),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._progressData!.courses.map((course) {
                        return CourseProgressCard(
                          item: course,
                          // Chưa có API chi tiết lớp cho khóa thật
                          onTapCard: _progressData!.isPreview
                              ? () => _navigateToClassDetail(course.courseId)
                              : null,
                          onTapWarningAction: _navigateToHomeworkScreen,
                          onTapViewCertificate: () =>
                              _showCertificateBottomSheet(course),
                        );
                      }),
                    const SizedBox(height: 12),

                    // Báo rõ khi danh sách bị cắt so với total
                    if ((_progressData!.totalCourseCount ?? 0) >
                        _progressData!.courses.length)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          AppLocalizations.of(
                            context,
                          )!.parentProgressShowingCourses(
                            _progressData!.courses.length,
                            _progressData!.totalCourseCount ?? 0,
                          ),
                          style: textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ),

                    // Khối ghi chú từ giáo viên chủ nhiệm nếu có
                    if (_progressData!.homeroomNote != null)
                      TeacherHomeroomNoteCard(
                        note: _progressData!.homeroomNote!,
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _ProgressMessageView extends StatelessWidget {
  const _ProgressMessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.iconColor = const Color(0xFF64748B),
    this.onRetry,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
      child: Column(
        children: [
          Icon(icon, size: 48, color: iconColor),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF64748B),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ],
      ),
    );
  }
}
