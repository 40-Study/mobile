import 'package:flutter/material.dart';
import 'package:study/features/course/data/models/certificate_model.dart';
import 'package:study/features/student/presentation/achievement/certificate_detail_screen.dart';
import 'package:study/features/student/presentation/achievement/widgets/widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

enum CertificateCategory { all, design, programming, business, language }

/// UI wrapper quanh [CertificateModel]. API `/me/certificates` chỉ trả chứng chỉ
/// đã cấp → không có trạng thái "đang học"/tiến độ; field thiếu thì UI ẩn dòng.
class CertificateData {
  const CertificateData({
    required this.source,
    required this.category,
    required this.color,
  });

  final CertificateModel source;
  final CertificateCategory category;
  final Color color;

  String get id => source.id;
  String? get courseTitle => _nonEmpty(source.courseTitle);
  String? get instructorName => _nonEmpty(source.instructorName);
  String? get certificateNumber => _nonEmpty(source.certificateNumber);
  String? get certificateUrl => _nonEmpty(source.certificateUrl);
  DateTime? get issueDate => source.issueDate;
  bool get isValid => source.isValid;

  static String? _nonEmpty(String? v) {
    final t = v?.trim();
    return t == null || t.isEmpty ? null : t;
  }
}

class AllCertificatesScreen extends StatefulWidget {
  const AllCertificatesScreen({super.key, required this.certificates});

  final List<CertificateModel> certificates;

  @override
  State<AllCertificatesScreen> createState() => _AllCertificatesScreenState();
}

class _AllCertificatesScreenState extends State<AllCertificatesScreen> {
  static const _categories = [
    CertificateCategory.all,
    CertificateCategory.design,
    CertificateCategory.programming,
    CertificateCategory.business,
    CertificateCategory.language,
  ];

  late final List<CertificateData> _allCertificates = _mapCertificates(
    widget.certificates,
  );
  late final PageController _pageController;
  late final ScrollController _categoryScrollController;
  final List<GlobalKey> _chipKeys = List.generate(5, (_) => GlobalKey());

  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedCategoryIndex);
    _categoryScrollController = ScrollController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  int _countByCategory(CertificateCategory cat) {
    if (cat == CertificateCategory.all) return _allCertificates.length;
    return _allCertificates.where((c) => c.category == cat).length;
  }

  void _onCategoryTapped(int index) {
    if (_selectedCategoryIndex == index) return;
    setState(() => _selectedCategoryIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
    _scrollToSelectedChip(index);
  }

  void _onPageChanged(int index) {
    if (_selectedCategoryIndex == index) return;
    setState(() => _selectedCategoryIndex = index);
    _scrollToSelectedChip(index);
  }

  void _scrollToSelectedChip(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _chipKeys[index];
      if (key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          alignment: 0.5,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final issuedCount = _allCertificates.length;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar (Always visible)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  AchievementBackButton(onTap: () => Navigator.pop(context)),
                  const Spacer(),
                  FilterButton(onTap: () => _showFilterSheet(context)),
                ],
              ),
            ),

            // NestedScrollView: Hero Banner scrolls away,
            // Category Tabs stay pinned, PageView swipes horizontally
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) => [
                  // Academic Credentials Hero Banner (Flat Light, No Gradient)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.sm,
                        bottom: AppSpacing.md,
                      ),
                      child: CertificatesHeroBanner(issuedCount: issuedCount),
                    ),
                  ),

                  // Sticky Category Tabs
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: CategoryTabsHeaderDelegate(
                      height: 52,
                      child: _buildCategoryTabs(l10n),
                    ),
                  ),
                ],
                body: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    return _buildCategoryCertificateView(
                      _categories[index],
                      cs,
                      l10n,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryTabs(AppLocalizations l10n) {
    final categoryIcons = [
      Icons.grid_view_rounded,
      Icons.palette_rounded,
      Icons.code_rounded,
      Icons.business_center_rounded,
      Icons.translate_rounded,
    ];

    final categoryLabels = [
      l10n.all,
      l10n.design,
      l10n.programming,
      l10n.business,
      l10n.language,
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: _categories.length,
        separatorBuilder: (context, index) => AppSpacing.hGap8,
        itemBuilder: (context, i) {
          final cat = _categories[i];
          return CategoryChip(
            key: _chipKeys[i],
            icon: categoryIcons[i],
            label: categoryLabels[i],
            count: _countByCategory(cat),
            isSelected: _selectedCategoryIndex == i,
            onTap: () => _onCategoryTapped(i),
          );
        },
      ),
    );
  }

  Widget _buildCategoryCertificateView(
    CertificateCategory cat,
    ColorScheme cs,
    AppLocalizations l10n,
  ) {
    final certificates = cat == CertificateCategory.all
        ? _allCertificates
        : _allCertificates.where((c) => c.category == cat).toList();

    if (certificates.isEmpty) {
      return _buildEmptyState(cs, l10n);
    }

    return CustomScrollView(
      key: PageStorageKey<String>('certificates_page_${cat.name}'),
      slivers: [
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: l10n.studentCertificateSectionIssued,
            count: certificates.length,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => CertificateListCard(
                certificate: certificates[index],
                onTap: () =>
                    _showCertificateDetail(context, certificates[index]),
              ),
              childCount: certificates.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Widget _buildEmptyState(ColorScheme cs, AppLocalizations l10n) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          margin: const EdgeInsets.all(AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.xl),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.6),
              width: 0.8,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                size: 48,
                color: cs.slate400,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.studentCertificateEmptyCategory,
                style: const TextStyle(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) => const CertificateFilterSheet(),
    );
  }

  void _showCertificateDetail(BuildContext context, CertificateData cert) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        // Truyền model gốc để màn chi tiết có đủ field thật.
        builder: (_) => CertificateDetailScreen(certificate: cert.source),
      ),
    );
  }

  List<CertificateData> _mapCertificates(List<CertificateModel> certs) {
    final colors = [
      const Color(0xFF3D5FC4),
      AchievementColors.orange,
      AchievementColors.green,
      AchievementColors.purple,
    ];

    return certs.asMap().entries.map((entry) {
      final i = entry.key;
      final c = entry.value;
      return CertificateData(
        source: c,
        category: _mapCategory(c.courseTitle),
        color: colors[i % colors.length],
      );
    }).toList();
  }

  CertificateCategory _mapCategory(String? title) {
    if (title == null) return CertificateCategory.programming;
    final lower = title.toLowerCase();
    if (lower.contains('ui') ||
        lower.contains('ux') ||
        lower.contains('thiết kế')) {
      return CertificateCategory.design;
    }
    if (lower.contains('kinh doanh') || lower.contains('business')) {
      return CertificateCategory.business;
    }
    if (lower.contains('anh') ||
        lower.contains('tiếng') ||
        lower.contains('nhật')) {
      return CertificateCategory.language;
    }
    return CertificateCategory.programming;
  }
}
