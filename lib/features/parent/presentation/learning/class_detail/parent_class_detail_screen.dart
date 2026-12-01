import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/learning/class_detail/widgets/class_lesson_timeline_widget.dart';
import 'package:study/features/parent/presentation/learning/class_detail/widgets/class_progress_result_card.dart';
import 'package:study/features/parent/presentation/learning/class_detail/widgets/class_teacher_card.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_screen.dart';
import 'package:study/features/parent/presentation/messages/open_parent_messages.dart';
import 'package:study/features/parent/presentation/widgets/parent_api_error_message.dart';
import 'package:study/features/parent/presentation/widgets/parent_preview_data_banner.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Màn hình Chi tiết Lớp học của con dành cho Phụ huynh (Locked Child Context).
///
/// Thể hiện:
/// - Tiêu đề môn học và con được khóa ngữ cảnh (không có child selector)
/// - Thông tin Giáo viên, lịch học cố định, hình thức học & nút nhắn tin
/// - 3 Chỉ số lớn: Tiến độ hoàn thành buổi, % chuyên cần, Điểm trung bình
/// - Timeline dọc các buổi học với trạng thái, điểm quiz và video xem lại
/// - Sticky CTA Button đáy chuyển sang xem danh sách bài tập của lớp
class ParentClassDetailScreen extends StatefulWidget {
  const ParentClassDetailScreen({
    super.key,
    this.classId = 'class-toan-10',
    this.childId,
    this.childName = 'Minh',
    this.repository,
  });

  // Rỗng = con chưa có lớp nào
  final String classId;
  final String? childId;
  final String childName;
  final ParentLearningRepository? repository;

  @override
  State<ParentClassDetailScreen> createState() =>
      _ParentClassDetailScreenState();
}

class _ParentClassDetailScreenState extends State<ParentClassDetailScreen> {
  ParentClassDetailModel? _classDetail;
  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadClassDetail();
  }

  Future<void> _loadClassDetail() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final repo =
          widget.repository ??
          (diContainer.isRegistered<ParentLearningRepository>()
              ? diContainer<ParentLearningRepository>()
              : ParentLearningRepositoryImpl(
                  apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                      ? diContainer<ParentHomeApiClient>()
                      : null,
                ));

      final detail = await repo.getClassDetail(
        widget.classId,
        childId: widget.childId,
      );

      if (mounted) {
        setState(() {
          _classDetail = detail;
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

  String get _childName {
    final name = _classDetail?.childName ?? '';
    return name.isNotEmpty ? name : widget.childName;
  }

  // Preview có semester; API thật dùng lịch tóm tắt (nếu có)
  String? get _subtitle {
    final detail = _classDetail;
    if (detail == null) return AppLocalizations.of(context)!.parentClassNoData;
    if (detail.semester.isNotEmpty) return detail.semester;
    return detail.scheduleFixed.isNotEmpty ? detail.scheduleFixed : null;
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
        scrolledUnderElevation: 1,
        leading: const BackButton(color: Color(0xFF0F172A)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _classDetail != null
                  ? '${_classDetail!.className} · $_childName'
                  : l10n.parentClassTitleFallback(widget.childName),
              style: textTheme.titleMedium?.copyWith(
                color: const Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
              ),
            ),
            if (_subtitle case final subtitle?) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_classDetail != null) ...[
            // Chưa có link chia sẻ / trang quy chế => disable, không báo giả
            IconButton(
              icon: const Icon(Icons.share_outlined, color: Color(0xFF64748B)),
              tooltip: AppLocalizations.of(context)!.parentLabelUnavailable(
                AppLocalizations.of(context)!.parentClassShare,
              ),
              onPressed: null,
            ),
            IconButton(
              icon: const Icon(
                Icons.info_outline_rounded,
                color: Color(0xFF64748B),
              ),
              tooltip: AppLocalizations.of(context)!.parentLabelUnavailable(
                AppLocalizations.of(context)!.parentClassRules,
              ),
              onPressed: null,
            ),
          ],
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _classDetail != null
          ? _buildBottomStickyButton(context)
          : null,
    );
  }

  Widget _buildBody() {
    final textTheme = Theme.of(context).textTheme;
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
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadClassDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(AppLocalizations.of(context)!.tryAgainButton),
              ),
            ],
          ),
        ),
      );
    }

    if (_classDetail == null) {
      final l10n = AppLocalizations.of(context)!;
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.school_outlined,
                  size: 36,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.classId.isEmpty
                    ? l10n.parentLearningNoClasses
                    : l10n.parentClassNotFound,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                // classId rỗng = con chưa có lớp; còn lại = 404
                widget.classId.isEmpty
                    ? l10n.parentClassNoClassesMessage(widget.childName)
                    : l10n.parentClassNotFoundMessage,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF64748B),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: Text(l10n.goBack),
              ),
            ],
          ),
        ),
      );
    }

    final detail = _classDetail!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (detail.isPreview) ...[
            const ParentPreviewDataBanner(),
            const SizedBox(height: 12),
          ],
          // 1. Khối Giáo viên & Lịch học
          // Preview / thiếu instructorId => disable nút nhắn tin
          ClassTeacherCard(
            classDetail: detail,
            onMessageTeacher:
                detail.isPreview || (detail.instructorId ?? '').trim().isEmpty
                ? null
                : () => openParentTeacherChat(context, detail.instructorId!),
          ),
          const SizedBox(height: 16),

          // 2. Khối Tiến độ & Kết quả học tập
          ClassProgressResultCard(classDetail: detail),
          const SizedBox(height: 16),

          // 3. Khối Lộ trình & Danh sách buổi học
          // Chưa có màn chi tiết buổi học theo lớp => không truyền onTapLesson
          ClassLessonTimelineWidget(lessons: detail.lessons),
        ],
      ),
    );
  }

  Widget _buildBottomStickyButton(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
              // Style ở ButtonStyle để giữ màu foreground của nút
              textStyle: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      ParentHomeworkScreen(initialChildId: widget.childId),
                ),
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(l10n.parentClassViewHomework),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
