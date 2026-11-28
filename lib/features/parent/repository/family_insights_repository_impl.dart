import 'dart:async';

import 'package:dio/dio.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/family_insights_repository.dart';

class FamilyInsightsRepositoryImpl implements FamilyInsightsRepository {
  FamilyInsightsRepositoryImpl({
    ParentHomeApiClient? apiClient,
    this.enablePreviewFallback = kPreviewDataEnabled,
  }) : _injectedApi = apiClient;

  final ParentHomeApiClient? _injectedApi;
  final bool enablePreviewFallback;

  // DI module tạo repo không truyền client => lấy từ container lúc gọi
  ParentHomeApiClient? get _api =>
      _injectedApi ??
      (diContainer.isRegistered<ParentHomeApiClient>()
          ? diContainer<ParentHomeApiClient>()
          : null);

  static const _timeout = Duration(seconds: 10);

  static const String studentMinhId = 'a055e1b3-bbfe-46b1-8e01-df7aac8c2732';
  static const String studentLanId = 'a0f88b81-94ca-4328-b46a-b61a1a53a9ad';

  final Set<String> _encouragedIds = {};
  bool _allRead = false;

  @override
  Future<List<FamilyInsightItem>> getInsights({String? childId}) async {
    final api = _api;
    if (api != null) {
      // Lỗi list con luôn rethrow, kể cả preview, để inbox không che lỗi tải
      final children = await _fetchChildren(api);
      if (children.isNotEmpty || !enablePreviewFallback) {
        final real = await _fetchRealInsights(api, children);
        return childId == null
            ? real
            : real.where((i) => i.childId == childId).toList();
      }
    }
    // Sample (isPreview) chỉ khi preview và không có con thật
    if (!enablePreviewFallback) return const [];

    // Giả lập độ trễ mạng nhẹ nhàng
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final items = _sampleInsights();
    final updatedItems = items.map((item) {
      return item.copyWith(
        hasEncouraged: _encouragedIds.contains(item.id),
        isRead: _allRead ? true : item.isRead,
      );
    }).toList();

    if (childId == null) {
      return updatedItems;
    }

    return updatedItems.where((item) => item.childId == childId).toList();
  }

  Future<List<FamilyScopeChild>> _fetchChildren(ParentHomeApiClient api) async {
    final res = await api.getChildren().timeout(_timeout);
    final data = res.data is Map<String, dynamic>
        ? (res.data as Map<String, dynamic>)['data'] ?? res.data
        : res.data;
    final List<dynamic> list = data is List
        ? data
        : data is Map<String, dynamic>
        ? (data['children'] ?? data['items']) as List<dynamic>? ?? const []
        : const <dynamic>[];
    return [
      for (var i = 0; i < list.length; i++)
        if (list[i] is Map<String, dynamic>)
          FamilyScopeChild.fromUserModel(
            UserModel.fromJson(list[i] as Map<String, dynamic>),
            index: i,
          ),
    ];
  }

  // 1 card/con từ /insights tuần; 403 (tắt quyền xem) => bỏ con đó, lỗi khác rethrow
  Future<List<FamilyInsightItem>> _fetchRealInsights(
    ParentHomeApiClient api,
    List<FamilyScopeChild> children,
  ) async {
    final results = await Future.wait(
      children.map((child) async {
        try {
          final res = await api
              .getInsights(child.id, period: 'week')
              .timeout(_timeout);
          final data = res.data is Map<String, dynamic>
              ? (res.data as Map<String, dynamic>)['data']
              : null;
          if (data is! Map<String, dynamic>) {
            throw const FormatException('Insights response không hợp lệ');
          }
          final model = ParentChildInsightsModel.fromJson(child.id, data);
          return model.hasData ? toInboxItem(child, model) : null;
        } on DioException catch (e) {
          if (e.response?.statusCode == 403) return null;
          rethrow;
        }
      }),
    );
    return results.whereType<FamilyInsightItem>().toList();
  }

  /// Map insight API sang card inbox; text do UI dựng theo locale.
  static FamilyInsightItem toInboxItem(
    FamilyScopeChild child,
    ParentChildInsightsModel model,
  ) {
    final avg = model.averageScore;
    final attendance = model.attendanceRate;
    final needsAttention =
        model.overdueCount > 0 ||
        model.submittedCount == 0 ||
        avg.trend == ParentInsightTrend.down ||
        (attendance.value != null && attendance.value! < 80);
    final improved =
        avg.trend == ParentInsightTrend.up ||
        attendance.trend == ParentInsightTrend.up;
    return FamilyInsightItem(
      id: 'insight-${child.id}-${model.period}',
      childId: child.id,
      childName: child.name,
      className: child.className ?? '',
      subjectOrSkill: '',
      category: needsAttention
          ? FamilyInsightCategory.attention
          : improved
          ? FamilyInsightCategory.breakthrough
          : FamilyInsightCategory.reward,
      timeAgoText: '',
      title: '',
      // notes là câu tiếng Việt backend sinh theo luật
      description: model.notes.join('\n'),
      metrics: [
        _metric(InsightMetricKind.averageScore, avg),
        _metric(InsightMetricKind.attendanceRate, attendance),
      ],
      period: model.period == 'month'
          ? FamilyInsightPeriod.month
          : FamilyInsightPeriod.week,
      rangeFrom: model.rangeFrom,
      rangeTo: model.rangeTo,
    );
  }

  static InsightMetric _metric(
    InsightMetricKind kind,
    ParentInsightTrendMetric metric,
  ) {
    final value = metric.value;
    final previous = metric.previous;
    final diff = value != null && previous != null ? value - previous : null;
    return InsightMetric(
      kind: kind,
      label: '',
      value: value == null ? '—' : '${_fmt(value)}%',
      delta: diff == null || metric.trend == ParentInsightTrend.flat
          ? null
          : '${diff > 0 ? '+' : ''}${_fmt(diff)}',
      isPositive: (diff ?? 0) >= 0,
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  @override
  Future<void> sendEncouragement(String insightId) async {
    if (!enablePreviewFallback) {
      throw UnsupportedError('Tính năng chưa khả dụng');
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _encouragedIds.add(insightId);
  }

  @override
  Future<void> markAllAsRead() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _allRead = true;
  }

  List<FamilyInsightItem> _sampleInsights() {
    return [
      // Card 1: Minh - Tiến bộ vượt bậc
      const FamilyInsightItem(
        isPreview: true,
        id: 'insight-1',
        childId: studentMinhId,
        childName: 'Minh',
        className: '10A1',
        subjectOrSkill: 'Đọc hiểu Tiếng Anh & Ngữ liệu',
        category: FamilyInsightCategory.breakthrough,
        timeAgoText: '2 giờ trước',
        title: 'Tiến bộ vượt bậc',
        description:
            'Cải thiện rõ rệt ở dạng bài Đọc hiểu so với 3 buổi trước. '
            'Em hoàn thành nhanh hơn 20% thời lượng và suy luận chính xác '
            '9/10 câu mức độ vận dụng cao.',
        highlightText: 'Đọc hiểu',
        metrics: [
          InsightMetric(
            label: 'TỶ LỆ CHÍNH XÁC',
            value: '90%',
            delta: '+15%',
            isPositive: true,
          ),
          InsightMetric(
            label: 'THỜI GIAN ĐỌC',
            value: '14 phút',
            delta: '-3.5m',
            isPositive: true,
          ),
        ],
        actionLabel: 'Xem chi tiết bài thi & gợi ý luyện tập →',
      ),

      // Card 2: Lan - Cần chú ý
      const FamilyInsightItem(
        isPreview: true,
        id: 'insight-2',
        childId: studentLanId,
        childName: 'Lan',
        className: '7B',
        subjectOrSkill: 'Viết luận / Ngữ văn chuyên sâu',
        category: FamilyInsightCategory.attention,
        timeAgoText: 'Hôm qua',
        title: 'Cần chú ý',
        description:
            'Kết quả dạng viết luận nghị luận xã hội đang thấp hơn mức kỳ '
            'vọng. Lan cần củng cố lại phương pháp phân tách luận điểm và liên '
            'kết các đoạn mở - kết để tránh lan man.',
        highlightText: 'viết luận nghị luận xã hội',
        teacherQuote:
            'GV bộ môn đã gửi dàn ý mẫu cho Lan ôn tập cuối tuần. '
            'Gia đình nên nhắc bé dành 20 phút viết thử 1 đoạn văn.',
        actionLabel: 'Xem lộ trình bổ trợ kỹ năng viết →',
      ),

      // Card 3: Minh - Khen thưởng & Thói quen tự học
      const FamilyInsightItem(
        isPreview: true,
        id: 'insight-3',
        childId: studentMinhId,
        childName: 'Minh',
        className: '10A1',
        subjectOrSkill: 'Kỷ luật & Thói quen tự học',
        category: FamilyInsightCategory.reward,
        timeAgoText: '3 ngày trước',
        title: 'Khen thưởng',
        description:
            'Minh đã duy trì xuất sắc chuỗi chuyên cần 5 ngày liên tiếp '
            'trên ứng dụng 40Study. Hoàn thành 100% nhiệm vụ bài tập về nhà '
            'đúng hạn.',
        highlightText: 'chuyên cần 5 ngày liên tiếp',
        streakInfo: InsightStreakInfo(
          currentDays: 5,
          activeDayLabels: ['T2', 'T3', 'T4', 'T5', 'T6'],
        ),
      ),
    ];
  }
}
