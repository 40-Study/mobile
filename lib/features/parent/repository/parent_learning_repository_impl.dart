import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_child_api_mapper.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/data/models/parent_learning_insights_model.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class ParentLearningRepositoryImpl implements ParentLearningRepository {
  ParentLearningRepositoryImpl({
    ParentHomeApiClient? apiClient,
    this.enablePreviewFallback = kPreviewDataEnabled,
  }) : _apiClient = apiClient;

  final ParentHomeApiClient? _apiClient;
  final bool enablePreviewFallback;

  static const String studentTungId = '31843f49-fd61-47aa-af78-d1badbdcce52';
  static const String studentMinhId = 'a055e1b3-bbfe-46b1-8e01-df7aac8c2732';
  static const String studentLanId = 'a0f88b81-94ca-4328-b46a-b61a1a53a9ad';

  bool _isMockChild(String? childId) =>
      childId == studentMinhId || childId == studentLanId;

  // Mock chỉ dùng khi bật preview và là con mẫu
  bool _isPreviewChild(String? childId) =>
      enablePreviewFallback && _isMockChild(childId);

  // Cache gợi ý theo con để mở detail không cần route riêng
  final Map<String, List<Map<String, dynamic>>> _recommendedCache = {};

  ParentHomeApiClient _requireApi() {
    final api = _apiClient;
    if (api == null) {
      throw StateError('ParentHomeApiClient chưa được khởi tạo');
    }
    return api;
  }

  static const _timeout = Duration(seconds: 10);

  @override
  Future<List<FamilyScopeChild>> getChildren() async {
    // 1. Tải danh sách con thật từ backend API
    var realChildren = <FamilyScopeChild>[];
    try {
      realChildren = await _fetchRealChildren();
    } catch (e, stackTrace) {
      if (!enablePreviewFallback) {
        rethrow;
      }
      AppLogger.w(
        'ParentLearning: fetch real children failed, fallback to mock',
        e,
      );
      AppLogger.d('ParentLearning children stackTrace', stackTrace);
    }

    // 2. Nếu bật fallback, gộp với con mẫu Minh & Lan
    // giống như trang Home và Lịch
    if (enablePreviewFallback) {
      return _mergeWithMockChildren(realChildren);
    }
    return realChildren;
  }

  Future<List<FamilyScopeChild>> _fetchRealChildren() async {
    final api = _apiClient;
    if (api == null) return [];
    try {
      final response = await api.getChildren().timeout(
        const Duration(seconds: 10),
      );
      final data = _extractData(response.data);
      final list = _extractList(data, keys: ['children', 'items']);
      return list
          .asMap()
          .entries
          .map(
            (e) => FamilyScopeChild.fromUserModel(
              UserModel.fromJson(e.value as Map<String, dynamic>),
              index: e.key,
            ),
          )
          .toList();
    } catch (e, stackTrace) {
      AppLogger.w('ParentLearning: fetch real children failed', e);
      AppLogger.d('ParentLearning children stackTrace', stackTrace);
      rethrow;
    }
  }

  List<FamilyScopeChild> _mergeWithMockChildren(List<FamilyScopeChild> real) {
    // Nếu có con thật, dùng danh sách thật - không thêm mock
    if (real.isNotEmpty) {
      return real;
    }

    // Không có con thật: trả về mock children để demo UI
    return [
      FamilyScopeChild.sample(
        id: studentTungId,
        name: 'Mai Hoàng Tùng',
        className: '12A',
      ),
      const FamilyScopeChild(
        id: studentMinhId,
        name: 'Minh',
        className: '10A1',
        initialLetter: 'M',
        badgeColor: Color(0xFFDBEAFE),
      ),
      const FamilyScopeChild(
        id: studentLanId,
        name: 'Lan',
        className: '7B',
        initialLetter: 'L',
        badgeColor: Color(0xFFFCE7F3),
      ),
    ];
  }

  dynamic _extractData(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        responseData.containsKey('data')) {
      return responseData['data'];
    }
    return responseData;
  }

  List<dynamic> _extractList(dynamic data, {List<String> keys = const []}) {
    if (data == null) return [];
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      for (final key in keys) {
        if (data[key] is List) return data[key] as List<dynamic>;
      }
      if (data['items'] is List) return data['items'] as List<dynamic>;
    }
    return [];
  }

  @override
  Future<ParentLearningHubData?> getLearningHubData(String childId) async {
    final allData = await getAllLearningHubData();
    return allData[childId];
  }

  @override
  Future<Map<String, ParentLearningHubData>> getAllLearningHubData() async {
    final children = await getChildren();
    final sampleMap = _getSampleHubDataMap();
    final result = <String, ParentLearningHubData>{};

    for (final child in children) {
      // Sample chỉ cho con mẫu khi bật preview, không gộp vào con thật
      final sample = _isPreviewChild(child.id) ? sampleMap[child.id] : null;
      result[child.id] = sample ?? await _fetchHubDataFor(child);
    }
    return result;
  }

  Future<ParentLearningHubData> _fetchHubDataFor(FamilyScopeChild child) async {
    try {
      return await _fetchRealHubData(child);
    } catch (e) {
      // Tùng: con demo của list fallback -> hub rỗng; con thật rethrow
      if (enablePreviewFallback && child.id == studentTungId) {
        AppLogger.d('ParentLearning: demo child hub fetch failed: $e');
        return ParentLearningHubData(
          childId: child.id,
          childName: child.name,
          className: child.className,
        );
      }
      rethrow;
    }
  }

  // Hub data thật từ /courses + stats /assignments; lỗi rethrow để UI hiện retry
  Future<ParentLearningHubData> _fetchRealHubData(
    FamilyScopeChild child,
  ) async {
    final api = _apiClient;
    if (api == null) {
      throw StateError('ParentHomeApiClient chưa được khởi tạo');
    }

    final results = await Future.wait([
      _fetchAllCourses(api, child.id),
      // Stats backend đếm trên toàn bộ bài tập, chỉ cần trang đầu
      api
          .getAssignments(child.id, page: 1, pageSize: 1)
          .timeout(const Duration(seconds: 10)),
      _fetchAllPages(
        listKey: 'items',
        label: 'Classes',
        fetchPage: (page, pageSize) =>
            api.getClasses(child.id, page: page, pageSize: pageSize),
      ),
    ]);
    final coursePage = results[0] as _PagedItems;
    final hwRes = results[1] as HttpResponse<dynamic>;
    final classPage = results[2] as _PagedItems;
    final classes = classPage.items
        .map(ParentChildClassSummary.fromJson)
        .where((c) => c.id.isNotEmpty)
        .toList();
    _classCache[child.id] = classes;

    final hwData = _extractData(hwRes.data);
    if (hwData is! Map<String, dynamic>) {
      throw const FormatException('Assignments response không hợp lệ');
    }
    final stats = hwData['stats'] is Map<String, dynamic>
        ? hwData['stats'] as Map<String, dynamic>
        : const <String, dynamic>{};
    int stat(String key) => (stats[key] as num?)?.toInt() ?? 0;

    return ParentLearningHubData(
      childId: child.id,
      childName: child.name,
      className: child.className,
      // Số lớp thật từ /classes, không dùng số khóa
      activeClassCount: classPage.total,
      activeClassNames: [
        for (final c in classes)
          if (c.name.isNotEmpty) c.name,
      ],
      classes: classes,
      // Chưa nộp = not_started + overdue; in_progress = chờ chấm/chưa đạt
      pendingHomeworkCount: stat('not_started') + stat('overdue'),
      overdueHomeworkCount: stat('overdue'),
      awaitingReviewHomeworkCount: stat('in_progress'),
      courses: [for (final c in coursePage.items) ?_hubCourse(c)],
      // Thiếu trang => không hiện TB như chỉ số tổng
      courseProgressPercent: coursePage.isComplete
          ? _averageProgress(coursePage.items)
          : null,
    );
  }

  @override
  Future<ParentClassDetailModel?> getClassDetail(
    String classId, {
    String? childId,
  }) async {
    // Mock chỉ cho con mẫu khi bật preview; con thật gọi /classes/:classId
    if (!_isPreviewChild(childId)) {
      return _fetchRealClassDetail(classId, childId);
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return const ParentClassDetailModel(
      isPreview: true,
      classId: 'class-toan-10',
      className: 'Toán nâng cao 10',
      childName: 'Minh',
      childId: studentMinhId,
      semester: 'Lớp 10A1 — Học kỳ I (2024–2025)',
      teacherName: 'Cô Lan',
      teacherTitle: 'ThS. Toán học - THPT Hà Nội Amsterdam',
      teacherInitials: 'CL',
      scheduleFixed: 'T2 · T4 · T6 (09:00 - 10:00)',
      roomOrPlatform: 'Google Meet / Phòng 302',
      completedSessions: 8,
      totalSessions: 12,
      attendanceRatePercent: 100,
      averageGrade: 8.6,
      lessons: [
        ClassLessonItem(
          sessionNumber: 8,
          title: 'Buổi 8: Phân số cơ bản & Rút gọn',
          timeSubtitle: 'Hôm nay, 09:00',
          quizScoreText: '3/5',
          status: ClassLessonStatus.completedToday,
          statusLabel: 'Vừa hoàn thành',
          canViewLesson: true,
        ),
        ClassLessonItem(
          sessionNumber: 7,
          title: 'Buổi 7: Số thập phân & Định lý Vi-ét',
          timeSubtitle: 'Hôm qua',
          quizScoreText: '5/5',
          hasVideoRecording: true,
          status: ClassLessonStatus.completed,
          statusLabel: 'Đã học',
          canViewLesson: true,
        ),
        ClassLessonItem(
          sessionNumber: 6,
          title: 'Buổi 6: Phương trình bậc hai',
          timeSubtitle: 'Tuần trước',
          noteText: 'Hoàn thành bài tập về nhà',
          status: ClassLessonStatus.completed,
          statusLabel: 'Đã học',
          canViewLesson: true,
        ),
        ClassLessonItem(
          sessionNumber: 9,
          title: 'Buổi 9: Hệ phương trình bậc nhất hai ẩn',
          timeSubtitle: 'Thứ 2 tuần tới, 09:00',
          status: ClassLessonStatus.upcoming,
          statusLabel: 'Sắp diễn ra',
          canViewLesson: false,
        ),
      ],
    );
  }

  // null = con chưa có lớp hoặc 404 (lớp không thuộc con); lỗi khác rethrow
  Future<ParentClassDetailModel?> _fetchRealClassDetail(
    String classId,
    String? childId,
  ) async {
    if (childId == null || childId.isEmpty || classId.isEmpty) return null;
    final api = _requireApi();
    try {
      final res = await api.getClassDetail(childId, classId).timeout(_timeout);
      final data = _extractData(res.data);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Class detail response không hợp lệ');
      }
      final summary = _cachedClassSummary(childId, classId);
      return ParentChildApiMapper.classDetail(
        data,
        childId: childId,
        childName: '',
        scheduleSummary: summary?.scheduleSummary,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  // Detail không trả schedule_summary => lấy từ list hub đã tải (nếu có)
  final Map<String, List<ParentChildClassSummary>> _classCache = {};

  ParentChildClassSummary? _cachedClassSummary(String childId, String classId) {
    for (final c in _classCache[childId] ?? const <ParentChildClassSummary>[]) {
      if (c.id == classId) return c;
    }
    return null;
  }

  @override
  Future<ParentChildInsightsModel> getChildInsights(
    String childId, {
    String period = 'week',
  }) async {
    final api = _requireApi();
    final res = await api
        .getInsights(childId, period: period)
        .timeout(_timeout);
    final data = _extractData(res.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Insights response không hợp lệ');
    }
    return ParentChildInsightsModel.fromJson(childId, data);
  }

  @override
  Future<ParentLearningInsightsModel?> getLearningInsights(
    String childId,
  ) async {
    // Insight mẫu chỉ cho con demo; con thật dùng getChildInsights
    if (!_isPreviewChild(childId)) return null;
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final map = _getSampleInsightsMap();
    return map[childId];
  }

  Map<String, ParentLearningInsightsModel> _getSampleInsightsMap() {
    return {
      studentMinhId: const ParentLearningInsightsModel(
        isPreview: true,
        childId: studentMinhId,
        childName: 'Nguyễn Nhật Minh',
        childInitials: 'M',
        className: '10A1',
        semester: 'Lớp 10A1 · Học kỳ I 2024–2025',
        updateStatus: 'Đang cập nhật tuần 12',
        overviewTitle: 'Tổng quan kỳ I (12 tuần)',
        weekBadge: 'Tuần 12',
        attendanceRatePercent: 92,
        attendanceDeltaText: '+4% (23/25 buổi)',
        homeworkCompletionPercent: 85,
        homeworkDeltaText: 'Đúng hạn (17/20)',
        averageGrade: 8.6,
        gradeDeltaText: '+0.8 với đầu kỳ',
        focusAndInteractionPercent: 88,
        focusAndInteractionStatus: 'Rất tích cực',
        focusTrendAverageDelta: '+12% trung bình',
        focusTrendPoints: [
          FocusTrendDataPoint(week: 1, score: 72, label: 'T1'),
          FocusTrendDataPoint(week: 2, score: 76, label: 'T2'),
          FocusTrendDataPoint(week: 3, score: 74, label: 'T3'),
          FocusTrendDataPoint(week: 4, score: 80, label: 'T4'),
          FocusTrendDataPoint(week: 5, score: 83, label: 'T5'),
          FocusTrendDataPoint(week: 6, score: 81, label: 'T6'),
          FocusTrendDataPoint(week: 7, score: 86, label: 'T7'),
          FocusTrendDataPoint(week: 8, score: 84, label: 'T8'),
          FocusTrendDataPoint(week: 9, score: 89, label: 'T9'),
          FocusTrendDataPoint(week: 10, score: 87, label: 'T10'),
          FocusTrendDataPoint(week: 11, score: 92, label: 'T11'),
          FocusTrendDataPoint(week: 12, score: 88, label: 'T12'),
        ],
        focusTrendNote:
            'Minh duy trì độ tập trung trên 85% vào các buổi cuối tuần '
            '(T6–CN), tương tác đều đặn trong các phần thảo luận và bài tập '
            'nhóm.',
        improvementFocusBadge: '1 trọng tâm',
        observationContent:
            'Minh hoàn thành 3/5 bài dạng phân số & rút gọn biểu thức trong 2 '
            'buổi gần nhất (tỷ lệ đúng 60%).',
        interpretationContent:
            'Thấp hơn mức trung bình đại số của Minh (85%+). Em thường vấp lỗi '
            'nhầm dấu khi quy đồng đa thức phức tạp.',
        actionContent:
            'Nhắc Minh xem lại bài giảng Buổi 8; kết nối trực tiếp với Cô Lan '
            '(GV Toán) để nhận 3 bài tập củng cố cá nhân hoá.',
        evidenceActionText: 'Xem bài tập và bài kiểm tra chi tiết (Evidence) →',
        strengthBadge: 'Phát huy tốt',
        strengthTitle: 'Tư duy không gian & Ứng dụng thực tế',
        strengthContent:
            'Phản xạ xuất sắc ở đồ thị hàm số và bài toán liên môn (đạt 95% '
            'điểm tuyệt đối trong đợt kiểm tra 15 phút vừa qua).',
        teacherName: 'Cô Lan',
        teacherSubject: 'GV Toán',
      ),
      studentLanId: const ParentLearningInsightsModel(
        isPreview: true,
        childId: studentLanId,
        childName: 'Nguyễn Mai Lan',
        childInitials: 'L',
        className: '7B',
        semester: 'Lớp 7B · Học kỳ I 2024–2025',
        updateStatus: 'Đang cập nhật tuần 12',
        overviewTitle: 'Tổng quan kỳ I (12 tuần)',
        weekBadge: 'Tuần 12',
        attendanceRatePercent: 96,
        attendanceDeltaText: '+2% (24/25 buổi)',
        homeworkCompletionPercent: 90,
        homeworkDeltaText: 'Đúng hạn (19/20)',
        averageGrade: 8.9,
        gradeDeltaText: '+0.5 với đầu kỳ',
        focusAndInteractionPercent: 92,
        focusAndInteractionStatus: 'Xuất sắc',
        focusTrendAverageDelta: '+8% trung bình',
        focusTrendPoints: [
          FocusTrendDataPoint(week: 1, score: 80, label: 'T1'),
          FocusTrendDataPoint(week: 2, score: 82, label: 'T2'),
          FocusTrendDataPoint(week: 3, score: 85, label: 'T3'),
          FocusTrendDataPoint(week: 4, score: 87, label: 'T4'),
          FocusTrendDataPoint(week: 5, score: 86, label: 'T5'),
          FocusTrendDataPoint(week: 6, score: 89, label: 'T6'),
          FocusTrendDataPoint(week: 7, score: 91, label: 'T7'),
          FocusTrendDataPoint(week: 8, score: 90, label: 'T8'),
          FocusTrendDataPoint(week: 9, score: 93, label: 'T9'),
          FocusTrendDataPoint(week: 10, score: 92, label: 'T10'),
          FocusTrendDataPoint(week: 11, score: 95, label: 'T11'),
          FocusTrendDataPoint(week: 12, score: 92, label: 'T12'),
        ],
        focusTrendNote:
            'Lan duy trì độ tập trung ổn định và phát biểu đóng góp tích cực '
            'trong giờ Ngữ văn và Tiếng Anh.',
        improvementFocusBadge: '1 trọng tâm',
        observationContent:
            'Lan cần chú ý thêm ở phần lập luận phản biện trong bài viết luận '
            'văn học kỳ này.',
        interpretationContent:
            'Em diễn đạt lưu loát nhưng đôi lúc thiếu dẫn chứng định lượng để '
            'bảo vệ luận điểm.',
        actionContent:
            'Khuyến khích Lan đọc thêm tài liệu mở rộng và thảo luận cùng giáo '
            'viên hướng dẫn.',
        evidenceActionText: 'Xem bài tập và bài kiểm tra chi tiết (Evidence) →',
        strengthBadge: 'Phát huy tốt',
        strengthTitle: 'Cảm thụ ngôn ngữ & Diễn đạt',
        strengthContent:
            'Khả năng hành văn mượt mà, giàu cảm xúc, đạt 9.5 điểm bài kiểm '
            'tra định kỳ.',
        teacherName: 'Thầy Hưng',
        teacherSubject: 'GV Ngữ văn',
      ),
    };
  }

  @override
  Future<List<ParentRecommendedCourseItem>> getRecommendedCourses(
    String childId,
  ) async {
    if (!_isPreviewChild(childId)) return _fetchRealRecommended(childId);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return const [
      ParentRecommendedCourseItem(
        isPreview: true,
        id: 'course-algebra-10',
        title: 'Algebra & Hàm số cơ bản đến nâng cao',
        reasonDescription:
            'Phù hợp vì Minh đã hoàn thành Đại số căn bản và cần bổ trợ tư '
            'duy phương trình bậc hai & định lý Vi-ét nâng cao.',
        tagLabel: '★ Gợi ý cho Minh · Bổ trợ phương trình',
        tagTextColor: Color(0xFF2563EB),
        tagBgColor: Color(0xFFEFF6FF),
        matchPercent: 98,
        sessionInfo: '8 buổi · T3 & T5 (15:00)',
        teacherName: 'ThS. Hoàng Minh Tuấn',
        tuitionFee: 1600000,
        originalFee: 2200000,
        categoryFilter: 'toan',
        isPersonalized: true,
      ),
      ParentRecommendedCourseItem(
        isPreview: true,
        id: 'course-ielts-junior',
        title: 'Tiếng Anh giao tiếp & IELTS Junior Foundation',
        reasonDescription:
            'Được nhiều phụ huynh và học sinh lựa chọn chuẩn bị nền tảng IELTS '
            'và tăng cường phản xạ thuyết trình tự tin.',
        tagLabel: '🔥 Phổ biến cho học sinh Lớp 10',
        tagTextColor: Color(0xFFEA580C),
        tagBgColor: Color(0xFFFFF7ED),
        matchPercent: 92,
        sessionInfo: '10 buổi · T4 & T7 (18:00)',
        teacherName: 'Thầy David Nam (IELTS 8.5)',
        tuitionFee: 2200000,
        originalFee: 2800000,
        categoryFilter: 'tieng_anh',
        isPersonalized: false,
      ),
      ParentRecommendedCourseItem(
        isPreview: true,
        id: 'course-hinh-hoc-10',
        title: 'Hình học không gian & Ứng dụng thực tế',
        reasonDescription:
            'Phát huy điểm mạnh tư duy trực quan không gian của Minh đã thể '
            'hiện rất xuất sắc trong kỳ kiểm tra giữa kỳ (9.5/10).',
        tagLabel: '⚡ Bổ trợ thế mạnh tư duy không gian',
        tagTextColor: Color(0xFF0D9488),
        tagBgColor: Color(0xFFF0FDFA),
        matchPercent: 88,
        sessionInfo: '6 buổi · Thứ 7 (09:00 – 11:00)',
        teacherName: 'Cô Nguyễn Phương Thảo',
        tuitionFee: 1200000,
        originalFee: 1500000,
        categoryFilter: 'toan',
        isPersonalized: true,
      ),
    ];
  }

  Future<List<ParentRecommendedCourseItem>> _fetchRealRecommended(
    String childId,
  ) async {
    final items = await _fetchRecommendedJson(childId);
    final now = DateTime.now();
    return items
        .map((j) => ParentChildApiMapper.recommendedItem(j, now: now))
        .where((c) => c.id.isNotEmpty)
        .toList();
  }

  Future<List<Map<String, dynamic>>> _fetchRecommendedJson(
    String childId,
  ) async {
    final api = _requireApi();
    final res = await api.getRecommendedCourses(childId).timeout(_timeout);
    final data = _extractData(res.data);
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Recommended courses response không hợp lệ');
    }
    final items = ParentJson.list(data['items']);
    _recommendedCache[childId] = items;
    return items;
  }

  @override
  Future<ParentRecommendedCourseDetailModel?> getRecommendedCourseDetail(
    String courseId, {
    String? childId,
  }) async {
    if (!_isPreviewChild(childId)) {
      // Không có route detail riêng: dựng từ item gợi ý (CourseResponseDTO)
      if (childId == null || childId.isEmpty) return null;
      Map<String, dynamic>? find(List<Map<String, dynamic>>? items) {
        for (final j in items ?? const <Map<String, dynamic>>[]) {
          if (j['id']?.toString() == courseId) return j;
        }
        return null;
      }

      final json =
          find(_recommendedCache[childId]) ??
          find(await _fetchRecommendedJson(childId));
      return json == null
          ? null
          : ParentChildApiMapper.recommendedDetail(json, childName: '');
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));

    return const ParentRecommendedCourseDetailModel(
      isPreview: true,
      courseId: 'course-algebra-10',
      courseName: 'Algebra & Đại số nâng cao',
      subtitle: 'Chuyên đề Vi-ét, Biến đổi đa thức & Phân số thức mở rộng',
      childName: 'Minh',
      subjectTag: 'TOÁN HỌC NÂNG CAO',
      personalizedTag: 'Gợi ý riêng cho Minh',
      rating: 4.9,
      reviewCount: 128,
      studentCount: 340,
      whyRecommendedReason:
          'Khóa học này tập trung vào dạng bài mà Minh đang có tỷ lệ làm '
          'đúng 60% ở 2 buổi học gần nhất. Giúp củng cố phương pháp giải và '
          'tăng tốc độ làm bài thi.',
      tuitionFee: 1600000,
      originalFee: 2200000,
      discountLabel: 'Tiết kiệm 27%',
      feeSupportText:
          'Hỗ trợ chia kỳ đóng phí linh hoạt · Hoàn 100% nếu không hài lòng',
      targetGrade: 'Lớp 10 (Nâng cao & Chuyên Toán)',
      durationText: '8 buổi (90 phút/buổi)',
      scheduleFixed: 'Thứ 3 & Thứ 5 · 15:00 - 16:30',
      formatText: 'Online trực tiếp tương tác (Sĩ số ≤ 12 HS)',
      materialsText: 'Tập sách bản cứng + Trợ giảng 1-1',
      teacherName: 'ThS. Hoàng Minh Tuấn',
      isTeacherVerified: true,
      syllabusModules: [
        CourseSyllabusModule(
          order: 1,
          title: 'Ôn tập & Rút gọn mẫu thức phân số phức hợp',
          description:
              'Phân tích đa thức thành nhân tử, quy đồng và khử căn bậc 2 '
              'phức tạp.',
          sessionCountLabel: '2 buổi',
        ),
        CourseSyllabusModule(
          order: 2,
          title: 'Ứng dụng định lý Vi-ét cho phương trình bậc cao',
          description:
              'Kỹ thuật giải hệ đối xứng loại 1, loại 2 và phân tích nghiệm '
              'nguyên.',
          sessionCountLabel: '2 buổi',
        ),
        CourseSyllabusModule(
          order: 3,
          title: 'Bất đẳng thức Cauchy & Schwarz ứng dụng',
          description:
              'Kỹ thuật chọn điểm rơi, dồn biến và cân bằng hệ số trong đề '
              'thi HSG.',
          sessionCountLabel: '2 buổi',
        ),
        CourseSyllabusModule(
          order: 4,
          title: 'Kiểm tra sát hạch & Báo cáo phân tích năng lực',
          description:
              'Làm bài thi thử chuẩn cấu trúc và gửi hồ sơ đánh giá chi tiết '
              'cho phụ huynh.',
          sessionCountLabel: '2 buổi',
        ),
      ],
      guaranteeNote:
          'Đảm bảo quyền lợi hoàn 100% học phí nếu phụ huynh và con cảm thấy '
          'không phù hợp sau 2 buổi đầu.',
    );
  }

  Map<String, ParentLearningHubData> _getSampleHubDataMap() {
    return {
      // Dữ liệu cho Minh (Đúng chuẩn theo Ảnh 1)
      studentMinhId: const ParentLearningHubData(
        childId: studentMinhId,
        childName: 'Minh',
        className: '10A1',
        newInsightsCount: 2,
        activeClassCount: 3,
        activeClassNames: ['Toán nâng cao', 'Tiếng Anh', 'Vật Lý'],
        pendingHomeworkCount: 2,
        overdueHomeworkCount: 1,
        awaitingReviewHomeworkCount: 1,
        courseProgressPercent: 0.68,
        courses: [
          ParentLearningHubCourse(
            id: 'course-math-10',
            name: 'Luyện thi vào 10 – Toán',
            progress: 0.5,
          ),
          ParentLearningHubCourse(
            id: 'course-ielts',
            name: 'IELTS Foundation',
            progress: 0.86,
          ),
        ],
        recommendedTopic: 'Chuyên đề bổ trợ hình học không gian',
      ),

      // Dữ liệu cho Lan
      studentLanId: const ParentLearningHubData(
        childId: studentLanId,
        childName: 'Lan',
        className: '7B',
        newInsightsCount: 1,
        activeClassCount: 2,
        activeClassNames: ['Ngữ văn chuyên sâu', 'Tiếng Anh cơ bản'],
        pendingHomeworkCount: 1,
        overdueHomeworkCount: 0,
        courseProgressPercent: 0.45,
        courses: [
          ParentLearningHubCourse(
            id: 'course-literature',
            name: 'Ngữ văn chuyên sâu',
            progress: 0.45,
          ),
        ],
        recommendedTopic: 'Lộ trình bổ trợ phương pháp viết luận',
      ),
    };
  }

  @override
  Future<ParentHomeworkListData> getHomeworkList(String childId) async {
    // Preview data chỉ cho mock child khi bật preview
    if (enablePreviewFallback && childId == studentLanId) {
      return _previewList(const [
        ParentHomeworkItem(
          id: 'hw-lan-van-1',
          title: 'Soạn bài: Luyện tập viết đoạn văn nghị luận',
          subjectCode: '文',
          subjectName: 'NGỮ VĂN 7B',
          teacherName: 'Thầy Hưng',
          dueTagLabel: 'HẠN NGÀY MAI',
          dueTagTextColor: Color(0xFFD97706),
          dueTagBgColor: Color(0xFFFEF3C7),
          timeRemainingText: 'Còn 1 ngày',
          status: ParentHomeworkStatus.inProgress,
          isPreview: true,
        ),
      ]);
    }

    // Mock theo Ảnh 0 & 1 cho Minh
    if (enablePreviewFallback && childId == studentMinhId) {
      return _previewList(const [
        ParentHomeworkItem(
          id: 'hw-minh-toan-1',
          title: 'Bài tập 1: Phân số cơ bản & Rút gọn',
          subjectCode: 'Σ',
          subjectName: 'TOÁN NÂNG CAO 10',
          teacherName: 'Cô Lan',
          dueTagLabel: 'CẦN NỘP HÔM NAY',
          dueTagTextColor: Color(0xFFDC2626),
          dueTagBgColor: Color(0xFFFEE2E2),
          timeRemainingText: 'Còn 6 giờ',
          status: ParentHomeworkStatus.urgent,
          isUrgent: true,
          isPreview: true,
        ),
        ParentHomeworkItem(
          id: 'hw-minh-anh-1',
          title: 'Unit 4 Reading: Climate Change & Summary',
          subjectCode: 'En',
          subjectName: 'TIẾNG ANH 10',
          teacherName: 'Thầy David Nam',
          dueTagLabel: 'HẠN NGÀY MAI',
          dueTagTextColor: Color(0xFFD97706),
          dueTagBgColor: Color(0xFFFEF3C7),
          timeRemainingText: 'Còn 1 ngày',
          status: ParentHomeworkStatus.inProgress,
          isPreview: true,
        ),
        ParentHomeworkItem(
          id: 'hw-minh-ly-1',
          title: 'Báo cáo thực hành: Đo gia tốc rơi tự do',
          subjectCode: 'Sc',
          subjectName: 'VẬT LÝ 10',
          teacherName: 'Thầy Hưng',
          dueTagLabel: 'HẠN THỨ 6',
          dueTagTextColor: Color(0xFF2563EB),
          dueTagBgColor: Color(0xFFEFF6FF),
          timeRemainingText: 'Còn 3 ngày',
          status: ParentHomeworkStatus.inProgress,
          isPreview: true,
        ),
      ]);
    }

    final api = _apiClient;
    if (api == null) {
      return const ParentHomeworkListData(items: [], totalCount: 0);
    }
    // Lỗi API -> rethrow để UI hiện error, không trả bài mẫu
    final result = await _fetchRealAssignments(api, childId);
    // Giữ cờ isComplete để UI báo "đang hiển thị x/total", không coi là đủ
    return ParentHomeworkListData(
      items: result.items,
      totalCount: result.total,
      isComplete: result.isComplete,
    );
  }

  ParentHomeworkListData _previewList(List<ParentHomeworkItem> items) =>
      ParentHomeworkListData(items: items, totalCount: items.length);

  Future<({List<ParentHomeworkItem> items, int total, bool isComplete})>
  _fetchRealAssignments(ParentHomeApiClient api, String childId) async {
    try {
      final paged = await _fetchAllPages(
        listKey: 'assignments',
        label: 'Assignments',
        fetchPage: (page, pageSize) =>
            api.getAssignments(childId, page: page, pageSize: pageSize),
      );
      final now = DateTime.now();
      final items = paged.items
          .map((raw) => ParentHomeworkMapper.fromAssignmentJson(raw, now: now))
          .where((item) => item.id.isNotEmpty)
          .toList();
      return (items: items, total: paged.total, isComplete: paged.isComplete);
    } catch (e, stackTrace) {
      AppLogger.w('ParentLearning: fetch assignments failed', e);
      AppLogger.d('ParentLearning assignments stackTrace', stackTrace);
      rethrow;
    }
  }

  @override
  Future<ParentHomeworkDetailModel?> getHomeworkDetail(
    String homeworkId, {
    String? childId,
  }) async {
    // Sample chỉ cho mock child, ID thật không bao giờ rơi vào bài mẫu
    if (enablePreviewFallback && (childId == null || _isMockChild(childId))) {
      return _previewHomeworkDetail(homeworkId);
    }

    final api = _apiClient;
    if (api == null || childId == null || childId.isEmpty) return null;
    try {
      final res = await api
          .getAssignmentDetail(childId, homeworkId)
          .timeout(_timeout);
      final data = _extractData(res.data);
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Assignment detail response không hợp lệ');
      }
      return ParentChildApiMapper.assignmentDetail(data);
    } on DioException catch (e) {
      // 404 = bài không thuộc con / nháp / không tồn tại
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  // Sample detail cho preview, có cờ isPreview để UI gắn nhãn demo
  ParentHomeworkDetailModel? _previewHomeworkDetail(String homeworkId) {
    if (homeworkId == 'hw-minh-toan-1') {
      return const ParentHomeworkDetailModel(
        id: 'hw-minh-toan-1',
        title: 'Bài tập 1: Phân số cơ bản & Rút gọn',
        subjectName: 'Toán nâng cao 10',
        teacherName: 'Cô Lan (ThS. Toán học)',
        dueDateText: '23:59 Hôm nay (Thứ 4, 02/10)',
        timeRemainingText: 'Còn khoảng 6 giờ để nộp',
        status: ParentHomeworkStatus.urgent,
        statusLabel: 'Cần nộp gấp hôm nay',
        description:
            'Hoàn thành các bài tập từ Bài 1 đến Bài 5 trong phiếu học '
            'tập số 8. Chú ý trình bày rõ các bước quy đồng mẫu số và '
            'điều kiện xác định của phân thức đại số trước khi rút gọn.',
        attachments: [
          'Phieu_bai_tap_so_8_Phan_so_Rut_gon.pdf',
          'Huong_dan_trinh_bay_mau.pdf',
        ],
        studentSubmissionNote: null,
        submittedFiles: [],
        submittedAtText: null,
        isPreview: true,
      );
    }

    if (homeworkId == 'hw-minh-anh-1') {
      return const ParentHomeworkDetailModel(
        id: 'hw-minh-anh-1',
        title: 'Unit 4 Reading: Climate Change & Summary',
        subjectName: 'Tiếng Anh 10',
        teacherName: 'Thầy David Nam',
        dueDateText: '20:00 Ngày mai (Thứ 5, 03/10)',
        timeRemainingText: 'Còn 1 ngày',
        status: ParentHomeworkStatus.inProgress,
        statusLabel: 'Đang làm',
        description:
            'Đọc bài đọc trang 45 sách học viên và viết tóm tắt khoảng 120 từ '
            'về các giải pháp giảm phát thải rác thải nhựa trong trường học.',
        attachments: ['Unit4_Reading_Materials.pdf'],
        isPreview: true,
      );
    }

    if (homeworkId.startsWith('recent-math')) {
      return const ParentHomeworkDetailModel(
        id: 'recent-math-1',
        title: 'Bài tập tuần 11: Phương trình bậc hai & Vi-ét',
        subjectName: 'Toán nâng cao 10',
        teacherName: 'Cô Lan',
        dueDateText: '23:59 Thứ 6, 27/09',
        timeRemainingText: 'Đã hoàn thành',
        status: ParentHomeworkStatus.graded,
        statusLabel: 'Đã chấm điểm',
        description:
            'Áp dụng định lý Vi-ét để giải các hệ thức đối xứng và '
            'tìm giá trị tham số m.',
        attachments: ['De_kiem_tra_15p_Viet.pdf'],
        studentSubmissionNote:
            'Em đã giải đầy đủ cả 4 câu và vẽ kèm bảng biến thiên minh họa ạ.',
        submittedFiles: ['Bai_lam_Nguyen_Nhat_Minh.pdf'],
        submittedAtText: '19:42 Thứ 6, 27/09/2024',
        teacherFeedback:
            'Minh làm bài rất cẩn thận, lập luận chặt chẽ và chọn '
            'nghiệm chính xác. Tiếp tục phát huy nhé!',
        score: 9.5,
        maxScore: 10.0,
        isPreview: true,
      );
    }

    return null;
  }

  @override
  Future<ParentGradedSummaryModel?> getGradedSummary(String childId) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    // Graded summary chỉ có ở preview, API thật chưa có nguồn
    if (enablePreviewFallback && childId == studentMinhId) {
      return const ParentGradedSummaryModel(
        submissionRatio: '3/3 bài nộp',
        assessmentLabel: 'Tất cả đều đạt loại Giỏi',
        ratingBadge: 'Xuất sắc',
        averageScore: 8.8,
        maxScore: 10.0,
        recentGradedItems: [
          RecentGradedItem(
            id: 'recent-math-1',
            title: 'Toán nâng cao',
            gradedDateText: 'Thứ 6, 27/09',
            score: 9.5,
            iconData: Icons.functions,
            iconColor: Color(0xFF2563EB),
            iconBgColor: Color(0xFFEFF6FF),
          ),
          RecentGradedItem(
            id: 'recent-literature-1',
            title: 'Ngữ văn',
            gradedDateText: 'Thứ 4, 25/09',
            score: 8.5,
            iconData: Icons.menu_book,
            iconColor: Color(0xFF9333EA),
            iconBgColor: Color(0xFFFAF5FF),
          ),
          RecentGradedItem(
            id: 'recent-english-1',
            title: 'Tiếng Anh',
            gradedDateText: 'Thứ 2, 23/09',
            score: 8.5,
            iconData: Icons.language,
            iconColor: Color(0xFF0D9488),
            iconBgColor: Color(0xFFF0FDFA),
          ),
        ],
      );
    }

    // Lan và con thật không có graded summary tuần này -> trả về null
    return null;
  }

  @override
  Future<ParentProgressScreenData?> getProgressOverview(String childId) async {
    if (!_isPreviewChild(childId)) return _fetchRealProgress(childId);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    // Mock chuẩn xác theo Ảnh 2 & 3 cho Lan
    if (childId == studentLanId) {
      return const ParentProgressScreenData(
        isPreview: true,
        overview: ParentProgressOverviewModel(
          activeCourseCount: 2,
          studyingCourseCount: 2,
          completedCourseCount: 0,
          averageProgressPercent: 0.45,
          progressStatusText: 'Tiến độ học tập ổn định',
        ),
        courses: [
          ParentCourseProgressItem(
            courseId: 'course-lan-van-7',
            courseName: 'Ngữ văn 7 nâng cao',
            subjectCode: '文',
            subjectColor: Color(0xFF9333EA),
            subjectBgColor: Color(0xFFFAF5FF),
            teacherName: 'Thầy Hưng',
            locationText: 'Phòng 204',
            statusLabel: 'Đang học',
            statusTextColor: Color(0xFF2563EB),
            statusBgColor: Color(0xFFEFF6FF),
            completedSessions: 5,
            totalSessions: 10,
            progressPercent: 0.50,
            progressColor: Color(0xFF9333EA),
            remainingSessionsText: 'Còn 5 buổi',
            progressNote: 'Đang học đúng lộ trình chuyên đề văn học',
          ),
        ],
        homeroomNote: TeacherHomeroomNote(
          title: 'Ghi chú từ Giáo viên chủ nhiệm (Cô Lan Hương)',
          content:
              'Lan có tinh thần tự giác rất cao. Em luôn chủ động chuẩn bị '
              'bài trước khi đến lớp và tích cực hỗ trợ bạn bè trong các '
              'hoạt động nhóm.',
        ),
      );
    }

    // Minh: đúng theo thiết kế 3 thẻ
    if (childId == studentMinhId) {
      return const ParentProgressScreenData(
        isPreview: true,
        overview: ParentProgressOverviewModel(
          activeCourseCount: 3,
          studyingCourseCount: 2,
          completedCourseCount: 1,
          averageProgressPercent: 0.65,
          progressStatusText: 'Đúng lộ trình đề ra',
        ),
        courses: [
          // Thẻ 1: Toán nâng cao (Ảnh 2)
          ParentCourseProgressItem(
            courseId: 'class-toan-10',
            courseName: 'Toán nâng cao 10',
            subjectCode: 'Σ',
            subjectColor: Color(0xFF2563EB),
            subjectBgColor: Color(0xFFEFF6FF),
            teacherName: 'Cô Lan',
            locationText: 'Phòng 302',
            statusLabel: 'Đang học',
            statusTextColor: Color(0xFF2563EB),
            statusBgColor: Color(0xFFEFF6FF),
            completedSessions: 8,
            totalSessions: 12,
            progressPercent: 0.67,
            progressColor: Color(0xFF2563EB),
            remainingSessionsText: 'Còn 4 buổi',
            progressNote: 'Đúng tiến độ · Buổi tiếp theo thứ 2 (18:00)',
          ),
          // Thẻ 2: Tiếng Anh IELTS (Ảnh 2)
          ParentCourseProgressItem(
            courseId: 'course-ielts-junior',
            courseName: 'Tiếng Anh IELTS Junior',
            subjectCode: '文A',
            subjectColor: Color(0xFFEA580C),
            subjectBgColor: Color(0xFFFFF7ED),
            teacherName: 'Thầy David Nam',
            locationText: 'Trực tuyến Zoom',
            statusLabel: 'Đang học',
            statusTextColor: Color(0xFF2563EB),
            statusBgColor: Color(0xFFEFF6FF),
            completedSessions: 5,
            totalSessions: 10,
            progressPercent: 0.50,
            progressColor: Color(0xFFEA580C),
            remainingSessionsText: 'Còn 5 buổi',
            warningNote: 'Cần chú ý bài tập viết luận',
          ),
          // Thẻ 3: STEM Robotics (Ảnh 3)
          ParentCourseProgressItem(
            courseId: 'course-stem-robotics',
            courseName: 'STEM Robotics cơ bản',
            subjectCode: 'STEM',
            subjectColor: Color(0xFF0D9488),
            subjectBgColor: Color(0xFFF0FDFA),
            teacherName: 'Thầy Hoàng Minh',
            locationText: 'Lab STEM A2',
            statusLabel: 'Xong',
            statusTextColor: Color(0xFF0D9488),
            statusBgColor: Color(0xFFF0FDFA),
            completedSessions: 12,
            totalSessions: 12,
            progressPercent: 1.0,
            progressColor: Color(0xFF0D9488),
            remainingSessionsText: 'Đã hoàn thành',
            isCompleted: true,
            certificateText: 'Đã hoàn thành · Đạt chứng nhận Xuất sắc',
          ),
        ],
        homeroomNote: TeacherHomeroomNote(
          title: 'Ghi chú từ Giáo viên chủ nhiệm (Cô Mai Linh)',
          content:
              'Minh duy trì thái độ học tập rất nghiêm túc và có nhiều '
              'tiến bộ ở các môn tự nhiên. Cần tiếp tục duy trì đà học tập '
              'môn Tiếng Anh và hoàn thành bài viết luận đúng hạn để đạt '
              'kết quả tốt nhất.',
        ),
      );
    }

    return null;
  }

  // Backend giới hạn page_size <= 50; cap cứng chỉ để chặn loop khi total sai
  static const _pageSize = 50;
  static const _maxPages = 200;

  // Tiến độ thật chỉ từ /courses: tổng = `total`, hoàn thành = completed_at != null
  // (cùng định nghĩa completed_courses của backend). Lỗi API rethrow.
  Future<ParentProgressScreenData> _fetchRealProgress(String childId) async {
    final api = _apiClient;
    if (api == null) {
      throw StateError('ParentHomeApiClient chưa được khởi tạo');
    }

    final coursePage = await _fetchAllCourses(api, childId);
    final courses = coursePage.items;
    final completed = courses.where(_isCourseCompleted).length;
    final average = _averageProgress(courses);

    return ParentProgressScreenData(
      overview: ParentProgressOverviewModel(
        activeCourseCount: coursePage.total,
        // Chỉ đếm khóa đã tải được, không suy đoán phần bị cắt trang
        studyingCourseCount: courses.length - completed,
        completedCourseCount: completed,
        // UI dựa vào đây để ghi phạm vi bộ đếm khi thiếu trang
        loadedCourseCount: courses.length,
        averageProgressPercent: average,
        // UI dựng mô tả theo locale từ average + loaded/active count
        progressStatusText: null,
      ),
      courses: [
        for (var i = 0; i < courses.length; i++)
          _mapCourseProgress(courses[i], i),
      ],
      totalCourseCount: coursePage.total,
    );
  }

  Future<_PagedItems> _fetchAllCourses(
    ParentHomeApiClient api,
    String childId,
  ) => _fetchAllPages(
    listKey: 'courses',
    label: 'Courses',
    fetchPage: (page, pageSize) =>
        api.getCourses(childId, page: page, pageSize: pageSize),
  );

  // Gom mọi trang theo total, dừng ở trang cuối; complete=false nếu chạm cap
  Future<_PagedItems> _fetchAllPages({
    required String listKey,
    required String label,
    required Future<HttpResponse<dynamic>> Function(int page, int pageSize)
    fetchPage,
  }) async {
    final items = <Map<String, dynamic>>[];
    var total = 0;
    for (var page = 1; page <= _maxPages; page++) {
      final res = await fetchPage(
        page,
        _pageSize,
      ).timeout(const Duration(seconds: 10));
      final data = _extractData(res.data);
      if (data is! Map<String, dynamic>) {
        throw FormatException('$label response không hợp lệ');
      }
      final pageItems = (data[listKey] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      items.addAll(pageItems);
      total = (data['total'] as num?)?.toInt() ?? items.length;
      final pageSize = (data['page_size'] as num?)?.toInt() ?? _pageSize;
      if (items.length >= total || pageItems.length < pageSize) {
        return (items: items, total: total, isComplete: true);
      }
    }
    AppLogger.w('$label: dừng ở $_maxPages trang, ${items.length}/$total mục');
    return (items: items, total: total, isComplete: false);
  }

  bool _isCourseCompleted(Map<String, dynamic> json) =>
      json['completed_at'] != null;

  // TB progress_percent; không có khóa => null (khác 0% hợp lệ)
  double? _averageProgress(List<Map<String, dynamic>> courses) {
    if (courses.isEmpty) return null;
    final sum = courses
        .map((c) => _progressFraction(c['progress_percent']))
        .reduce((a, b) => a + b);
    return sum / courses.length;
  }

  ParentLearningHubCourse? _hubCourse(Map<String, dynamic> json) {
    final name = (json['course_name'] as String?)?.trim() ?? '';
    if (name.isEmpty) return null;
    return ParentLearningHubCourse(
      id: json['course_id'] as String? ?? json['id'] as String? ?? '',
      name: name,
      progress: _progressFraction(json['progress_percent']),
    );
  }

  // progress_percent backend thang 0-100 => 0.0-1.0
  double _progressFraction(Object? raw) {
    final value = raw is num ? raw.toDouble() : double.tryParse('$raw') ?? 0;
    return (value / 100).clamp(0.0, 1.0);
  }

  static const _coursePalette = <(Color, Color)>[
    (Color(0xFF2563EB), Color(0xFFEFF6FF)),
    (Color(0xFF9333EA), Color(0xFFFAF5FF)),
    (Color(0xFFEA580C), Color(0xFFFFF7ED)),
    (Color(0xFF0D9488), Color(0xFFF0FDFA)),
  ];

  ParentCourseProgressItem _mapCourseProgress(
    Map<String, dynamic> json,
    int index,
  ) {
    final name = (json['course_name'] as String?)?.trim() ?? '';
    final progress = _progressFraction(json['progress_percent']);
    final isCompleted = _isCourseCompleted(json);
    final (color, bg) = _coursePalette[index % _coursePalette.length];
    final instructor = (json['instructor_name'] as String?)?.trim() ?? '';

    return ParentCourseProgressItem(
      courseId: json['course_id'] as String? ?? json['id'] as String? ?? '',
      courseName: name,
      subjectCode: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
      subjectColor: color,
      subjectBgColor: bg,
      teacherName: instructor,
      locationText: '',
      statusLabel: null,
      statusTextColor: isCompleted ? const Color(0xFF0D9488) : color,
      statusBgColor: isCompleted
          ? const Color(0xFFF0FDFA)
          : const Color(0xFFEFF6FF),
      progressPercent: progress,
      progressColor: color,
      isCompleted: isCompleted,
    );
  }
}

typedef _PagedItems = ({
  List<Map<String, dynamic>> items,
  int total,
  bool isComplete,
});
