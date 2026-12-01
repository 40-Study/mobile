import 'package:flutter/material.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/home/widgets/family_scope_selector.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/widgets/graded_homework_summary_card.dart';
import 'package:study/features/parent/presentation/learning/homework/widgets/homework_empty_all_clear_card.dart';
import 'package:study/features/parent/presentation/learning/homework/widgets/homework_filter_bar.dart';
import 'package:study/features/parent/presentation/learning/homework/widgets/homework_item_card.dart';
import 'package:study/features/parent/presentation/learning/homework/widgets/urgent_homework_banner.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

/// Màn hình Danh sách Bài tập về nhà dành cho phụ huynh (View-only)
class ParentHomeworkScreen extends StatefulWidget {
  const ParentHomeworkScreen({
    super.key,
    this.initialChildId,
    this.initialFilterKey = 'all',
    this.repository,
  });

  final String? initialChildId;
  final String initialFilterKey;
  final ParentLearningRepository? repository;

  @override
  State<ParentHomeworkScreen> createState() => _ParentHomeworkScreenState();
}

class _ParentHomeworkScreenState extends State<ParentHomeworkScreen> {
  late final ParentLearningRepository _repo;

  bool _isLoading = true;
  // Lỗi load -> hiện error state, không fallback bài mẫu
  bool _hasError = false;
  List<FamilyScopeChild> _children = [];
  String? _selectedChildId;

  String _currentFilterKey = 'all';
  List<ParentHomeworkItem> _allHomework = [];
  // List bị cắt trang => hiện "đang hiển thị x/total"
  bool _isListComplete = true;
  int _totalHomeworkCount = 0;
  ParentGradedSummaryModel? _gradedSummary;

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
    _currentFilterKey = widget.initialFilterKey;
    _selectedChildId = widget.initialChildId;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final children = await _repo.getChildren();
      if (!mounted) return;

      _children = children;
      if (_selectedChildId == null && children.isNotEmpty) {
        _selectedChildId = children.first.id;
      }

      await _fetchHomeworkData();
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchHomeworkData() async {
    final childId = _selectedChildId;
    if (childId == null || childId.isEmpty) {
      if (!mounted) return;
      setState(() {
        _allHomework = [];
        _isListComplete = true;
        _totalHomeworkCount = 0;
        _gradedSummary = null;
      });
      return;
    }
    try {
      final homework = await _repo.getHomeworkList(childId);
      final summary = await _repo.getGradedSummary(childId);

      if (!mounted || childId != _selectedChildId) return;
      setState(() {
        _hasError = false;
        _allHomework = homework.items;
        _isListComplete = homework.isComplete;
        _totalHomeworkCount = homework.totalCount;
        _gradedSummary = summary;
      });
    } catch (_) {
      if (!mounted || childId != _selectedChildId) return;
      setState(() {
        _hasError = true;
        _allHomework = [];
        _isListComplete = true;
        _totalHomeworkCount = 0;
        _gradedSummary = null;
      });
    }
  }

  void _onChildChanged(String? childId) {
    if (childId == null || childId == _selectedChildId) return;
    setState(() {
      _selectedChildId = childId;
      _isLoading = true;
    });
    _fetchHomeworkData().whenComplete(() {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  void _handleFilterChanged(String filterKey) {
    setState(() {
      _currentFilterKey = filterKey;
    });
  }

  // Truyền item thật sang detail vì backend chưa có route detail parent-scoped
  void _navigateToDetail(String homeworkId, {ParentHomeworkItem? item}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ParentHomeworkDetailScreen(
          homeworkId: homeworkId,
          childId: _selectedChildId,
          initialItem: item,
          repository: _repo,
        ),
      ),
    );
  }

  List<ParentHomeworkItem> get _filteredHomework {
    switch (_currentFilterKey) {
      case 'urgent':
        return _allHomework.where((item) => item.isUrgent).toList();
      case 'notStarted':
        return _allHomework
            .where((item) => item.status == ParentHomeworkStatus.notStarted)
            .toList();
      case 'inProgress':
        return _allHomework
            .where((item) => item.status == ParentHomeworkStatus.inProgress)
            .toList();
      case 'overdue':
        return _allHomework
            .where((item) => item.status == ParentHomeworkStatus.overdue)
            .toList();
      case 'graded':
        return _allHomework.where(_isDone).toList();
      case 'all':
      default:
        return _allHomework;
    }
  }

  static bool _isDone(ParentHomeworkItem item) =>
      item.status == ParentHomeworkStatus.completed ||
      item.status == ParentHomeworkStatus.graded;

  int? _countOrNull(bool Function(ParentHomeworkItem) test) {
    final count = _allHomework.where(test).length;
    return count > 0 ? count : null;
  }

  List<HomeworkFilterOption> _buildFilterOptions() {
    final urgentCount = _allHomework.where((i) => i.isUrgent).length;
    final inProgressCount = _allHomework
        .where((i) => i.status == ParentHomeworkStatus.inProgress)
        .length;
    final overdueCount = _allHomework
        .where((i) => i.status == ParentHomeworkStatus.overdue)
        .length;

    return [
      HomeworkFilterOption(
        key: 'all',
        label: AppLocalizations.of(context)!.parentHomeworkFilterAll,
        badgeCount: _allHomework.length,
      ),
      HomeworkFilterOption(
        key: 'urgent',
        label: AppLocalizations.of(context)!.parentHomeworkFilterUrgent,
        badgeCount: urgentCount > 0 ? urgentCount : null,
      ),
      HomeworkFilterOption(
        key: 'notStarted',
        label: AppLocalizations.of(context)!.parentHomeworkStatusNotSubmitted,
        badgeCount: _countOrNull(
          (i) => i.status == ParentHomeworkStatus.notStarted,
        ),
      ),
      // API in_progress = đã nộp nhưng chưa đạt/chờ chấm
      HomeworkFilterOption(
        key: 'inProgress',
        label: AppLocalizations.of(context)!.parentHomeworkFilterSubmitted,
        badgeCount: inProgressCount > 0 ? inProgressCount : null,
      ),
      HomeworkFilterOption(
        key: 'overdue',
        label: AppLocalizations.of(context)!.parentHomeworkFilterOverdue,
        badgeCount: overdueCount,
      ),
      HomeworkFilterOption(
        key: 'graded',
        label: AppLocalizations.of(context)!.parentHomeworkStatusCompleted,
        badgeCount: _countOrNull(_isDone),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Không bịa tên con khi chưa có danh sách con
    final childName =
        _children.where((c) => c.id == _selectedChildId).firstOrNull?.name ??
        AppLocalizations.of(context)!.parentChildDefaultName;

    // Tìm bài tập khẩn cấp đầu tiên nếu có
    final urgentItem = _allHomework.where((i) => i.isUrgent).firstOrNull;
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
          AppLocalizations.of(context)!.parentHomeworkTitle,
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
          : _hasError
          ? _HomeworkErrorView(onRetry: _loadInitialData)
          : RefreshIndicator(
              onRefresh: _fetchHomeworkData,
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                children: [
                  // Banner khẩn cấp nếu có và không ở filter quá hạn
                  if (urgentItem != null && _currentFilterKey != 'overdue')
                    UrgentHomeworkBanner(
                      urgentItem: urgentItem,
                      onTapDetail: () =>
                          _navigateToDetail(urgentItem.id, item: urgentItem),
                    ),

                  // Thanh chọn bộ lọc trạng thái
                  HomeworkFilterBar(
                    options: _buildFilterOptions(),
                    selectedKey: _currentFilterKey,
                    onSelectKey: _handleFilterChanged,
                  ),

                  if (!_isListComplete)
                    _HomeworkPartialNotice(
                      loadedCount: _allHomework.length,
                      totalCount: _totalHomeworkCount,
                    ),

                  // Nếu đang ở filter quá hạn và không có bài
                  // quá hạn (Ảnh 4 & 5)
                  // All-clear chỉ khi tải đủ, tránh bỏ sót bài chưa tải
                  if (_currentFilterKey == 'overdue' &&
                      _filteredHomework.isEmpty &&
                      _isListComplete) ...[
                    HomeworkEmptyAllClearCard(
                      childName: childName,
                      onTapViewAll: () => _handleFilterChanged('all'),
                    ),
                    if (_gradedSummary != null)
                      GradedHomeworkSummaryCard(
                        summary: _gradedSummary!,
                        onTapViewAllGraded: () =>
                            _handleFilterChanged('graded'),
                        onTapItem: (item) => _navigateToDetail(item.id),
                      ),
                  ] else if (_filteredHomework.isEmpty) ...[
                    // Empty state chung cho các tab khác nếu không có bài
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 40,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF1F5F9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.assignment_turned_in_outlined,
                              size: 32,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            switch (_currentFilterKey) {
                              'all' => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyAllTitle,
                              'overdue' => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyOverdueTitle,
                              _ => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyFilterTitle,
                            },
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            switch (_currentFilterKey) {
                              'all' => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyAllMessage(childName),
                              'overdue' => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyOverdueMessage,
                              _ => AppLocalizations.of(
                                context,
                              )!.parentHomeworkEmptyFilterMessage,
                            },
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Danh sách bài tập thông thường (Ảnh 0 & 1)
                    ..._filteredHomework.map((item) {
                      return HomeworkItemCard(
                        item: item,
                        onTapDetail: () =>
                            _navigateToDetail(item.id, item: item),
                      );
                    }),

                    // Hiển thị khối Kết quả tuần gần nhất ở phía dưới danh sách
                    if (_gradedSummary != null &&
                        _currentFilterKey != 'urgent') ...[
                      const SizedBox(height: 12),
                      GradedHomeworkSummaryCard(
                        summary: _gradedSummary!,
                        onTapViewAllGraded: () =>
                            _handleFilterChanged('graded'),
                        onTapItem: (item) => _navigateToDetail(item.id),
                      ),
                    ],
                  ],
                ],
              ),
            ),
    );
  }
}

// Báo list chưa tải đủ, tránh phụ huynh tưởng đã thấy hết bài
class _HomeworkPartialNotice extends StatelessWidget {
  const _HomeworkPartialNotice({
    required this.loadedCount,
    required this.totalCount,
  });

  final int loadedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;
    final scope = totalCount > loadedCount
        ? l10n.parentHomeworkShowingOf(loadedCount, totalCount)
        : l10n.parentHomeworkShowingFirst(loadedCount);
    return Container(
      key: const Key('homework-partial-notice'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        l10n.parentHomeworkPartialNotice(scope),
        style: textTheme.bodySmall?.copyWith(color: const Color(0xFF92400E)),
      ),
    );
  }
}

class _HomeworkErrorView extends StatelessWidget {
  const _HomeworkErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Color(0xFFDC2626),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.parentHomeworkListLoadFailed,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppLocalizations.of(context)!.parentHomeworkListLoadFailedMessage,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context)!.tryAgainButton),
            ),
          ],
        ),
      ),
    );
  }
}
