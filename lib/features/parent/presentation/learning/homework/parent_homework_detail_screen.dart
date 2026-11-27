import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/homework/homework_l10n.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

/// Màn hình Chi tiết bài tập về nhà dành cho phụ huynh (View-only)
/// Phụ huynh chỉ theo dõi, không làm bài hay nộp thay con.
class ParentHomeworkDetailScreen extends StatefulWidget {
  const ParentHomeworkDetailScreen({
    super.key,
    required this.homeworkId,
    this.childId,
    this.initialItem,
    this.repository,
  });

  final String homeworkId;
  final String? childId;
  // Item từ list, dùng làm nguồn dữ liệu thật cho detail
  final ParentHomeworkItem? initialItem;
  final ParentLearningRepository? repository;

  @override
  State<ParentHomeworkDetailScreen> createState() =>
      _ParentHomeworkDetailScreenState();
}

class _ParentHomeworkDetailScreenState
    extends State<ParentHomeworkDetailScreen> {
  late final ParentLearningRepository _repo;
  bool _isLoading = true;
  bool _hasError = false;
  ParentHomeworkDetailModel? _detail;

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
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final item = widget.initialItem;
    // Item thật: chỉ hiện field có trong list, không gọi /assignments/:id
    if (item != null && item.id == widget.homeworkId && !item.isPreview) {
      setState(() {
        _detail = ParentHomeworkMapper.detailFromItem(item);
        _hasError = false;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final detail = await _repo.getHomeworkDetail(
        widget.homeworkId,
        childId: widget.childId,
      );
      if (!mounted) return;
      setState(() {
        _detail =
            detail ??
            (item != null && item.id == widget.homeworkId
                ? ParentHomeworkMapper.detailFromItem(item)
                : null);
      });
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final surfaceBg = Color.alphaBlend(
      cs.primary.withValues(
        alpha: Theme.of(context).brightness == Brightness.light ? 0.045 : 0.065,
      ),
      cs.surfaceContainer,
    );

    if (_isLoading) {
      return Scaffold(
        backgroundColor: surfaceBg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasError) {
      return Scaffold(
        backgroundColor: surfaceBg,
        appBar: AppBar(
          backgroundColor: surfaceBg,
          title: Text(l10n.parentHomeworkDetailTitle),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.parentHomeworkDetailLoadFailed),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _loadDetail,
                child: Text(l10n.tryAgainButton),
              ),
            ],
          ),
        ),
      );
    }

    final detail = _detail;
    if (detail == null) {
      return Scaffold(
        backgroundColor: surfaceBg,
        appBar: AppBar(
          backgroundColor: surfaceBg,
          title: Text(l10n.parentHomeworkDetailTitle),
        ),
        body: Center(child: Text(l10n.parentHomeworkDetailNotFound)),
      );
    }

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        title: Text(
          l10n.parentHomeworkDetailTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
        backgroundColor: surfaceBg,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (detail.isPreview) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.parentHomeworkDemoBanner,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFB45309),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          // Thẻ tổng quan bài tập
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusBgColor(detail.status),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        l10n.parentHomeworkDetailStatus(detail),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _getStatusTextColor(detail.status),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule,
                          size: 14,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.parentHomeworkDetailTime(detail),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.parentHomeworkTitleOf(detail.title),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                    height: 1.3,
                  ),
                ),
                // Chỉ hiện lớp/GV khi API có trả
                if (_subjectLine(l10n, detail) != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _subjectLine(l10n, detail)!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF64748B),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.parentHomeworkDueDateLabel(
                          l10n.parentHomeworkDetailDueDate(detail),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Khối điểm số và nhận xét của giáo viên (nếu đã chấm điểm)
          if (detail.status == ParentHomeworkStatus.graded &&
              detail.score != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.stars_rounded,
                            color: Color(0xFF16A34A),
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.parentHomeworkGradedResult,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF15803D),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${detail.score!.toStringAsFixed(1)} / ${detail.maxScore.toInt()}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  if (detail.teacherFeedback != null) ...[
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: Color(0xFFDCFCE7)),
                    const SizedBox(height: 10),
                    Text(
                      l10n.parentHomeworkTeacherFeedback,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF166534),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail.teacherFeedback!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF166534),
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Mô tả đề bài
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.parentHomeworkRequirements,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  detail.description ?? l10n.parentHomeworkNoRequirements,
                  style: TextStyle(
                    fontSize: 14,
                    color: detail.description != null
                        ? const Color(0xFF334155)
                        : const Color(0xFF94A3B8),
                    height: 1.5,
                  ),
                ),
                if (detail.attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    l10n.parentHomeworkTeacherAttachments,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...detail.attachments.map((file) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_outlined,
                            size: 20,
                            color: Color(0xFFDC2626),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              file,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(
                            Icons.download_rounded,
                            size: 18,
                            color: Color(0xFF64748B),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Thông tin nộp bài thật từ API list
          if (detail.submissionCount != null) ...[
            _SubmissionInfoCard(detail: detail),
            const SizedBox(height: 16),
          ],

          // Bài nộp của con (nếu có)
          if (detail.submittedFiles.isNotEmpty ||
              detail.studentSubmissionNote != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.parentHomeworkChildSubmission,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (l10n.parentHomeworkDetailSubmittedAt(detail)
                          case final submittedAt?)
                        Text(
                          submittedAt,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                    ],
                  ),
                  if (detail.studentSubmissionNote != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      detail.studentSubmissionNote!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF334155),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  if (detail.submittedFiles.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ...detail.submittedFiles.map((file) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.task_rounded,
                              size: 20,
                              color: Color(0xFF2563EB),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                file,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.visibility_outlined,
                              size: 18,
                              color: Color(0xFF2563EB),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  String? _subjectLine(
    AppLocalizations l10n,
    ParentHomeworkDetailModel detail,
  ) {
    final parts = [
      if (detail.subjectName != null)
        l10n.parentHomeworkClassLabel(detail.subjectName!),
      if (detail.teacherName != null)
        l10n.parentHomeworkTeacherShort(detail.teacherName!),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Color _getStatusBgColor(ParentHomeworkStatus status) {
    switch (status) {
      case ParentHomeworkStatus.notStarted:
        return const Color(0xFFF1F5F9);
      case ParentHomeworkStatus.completed:
        return const Color(0xFFDCFCE7);
      case ParentHomeworkStatus.urgent:
        return const Color(0xFFFEE2E2);
      case ParentHomeworkStatus.inProgress:
        return const Color(0xFFFEF3C7);
      case ParentHomeworkStatus.graded:
        return const Color(0xFFDCFCE7);
      case ParentHomeworkStatus.submitted:
        return const Color(0xFFEFF6FF);
      case ParentHomeworkStatus.overdue:
        return const Color(0xFFFEE2E2);
    }
  }

  Color _getStatusTextColor(ParentHomeworkStatus status) {
    switch (status) {
      case ParentHomeworkStatus.notStarted:
        return const Color(0xFF475569);
      case ParentHomeworkStatus.completed:
        return const Color(0xFF15803D);
      case ParentHomeworkStatus.urgent:
        return const Color(0xFFDC2626);
      case ParentHomeworkStatus.inProgress:
        return const Color(0xFFD97706);
      case ParentHomeworkStatus.graded:
        return const Color(0xFF15803D);
      case ParentHomeworkStatus.submitted:
        return const Color(0xFF2563EB);
      case ParentHomeworkStatus.overdue:
        return const Color(0xFFDC2626);
    }
  }
}

class _SubmissionInfoCard extends StatelessWidget {
  const _SubmissionInfoCard({required this.detail});

  final ParentHomeworkDetailModel detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final submittedAt = l10n.parentHomeworkDetailSubmittedAt(detail);
    final testCases = l10n.parentHomeworkDetailTestCases(detail);
    final rows = <String>[
      l10n.parentHomeworkSubmissionCount(detail.submissionCount ?? 0),
      if (submittedAt != null) submittedAt,
      if (testCases != null) testCases,
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.parentHomeworkSubmissionStatus,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          ...rows.map(
            (row) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                row,
                style: const TextStyle(fontSize: 13, color: Color(0xFF334155)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
