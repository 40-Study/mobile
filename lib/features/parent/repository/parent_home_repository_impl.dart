import 'dart:async';

import 'package:retrofit/retrofit.dart';
import 'package:study/config/preview_flags.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/child_schedule_pages.dart';
import 'package:study/features/parent/repository/parent_child_forbidden.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/theme/achievement_colors.dart';

class ParentHomeRepositoryImpl implements ParentHomeRepository {
  ParentHomeRepositoryImpl({
    ParentHomeApiClient? apiClient,
    this.enablePreviewFallback = kPreviewDataEnabled,
  }) : _api = apiClient;

  final ParentHomeApiClient? _api;

  /// Bật fallback data mẫu để demo UI đầy đủ khi backend chưa có data.
  final bool enablePreviewFallback;

  static const _childrenReuseWindow = Duration(seconds: 30);
  List<FamilyScopeChild>? _lastChildren;
  DateTime? _childrenFetchedAt;

  @override
  Future<ParentHomeData> getHomeDashboard({String? childId}) async {
    // 1. Luôn tải danh sách con thật từ backend nếu được
    var realChildren = <FamilyScopeChild>[];
    try {
      realChildren = await _fetchChildren();
    } catch (e, stackTrace) {
      if (!enablePreviewFallback) {
        rethrow;
      }
      AppLogger.w(
        'ParentHome: fetch children failed, falling back to mock children',
        e,
      );
      AppLogger.d('ParentHome children stackTrace', stackTrace);
    }

    if (enablePreviewFallback) {
      final children = _mergeWithMockChildren(realChildren);
      // Có con thật => cùng chính sách non-preview, lỗi API giữ nguyên
      if (!_isDemoList(children)) {
        return _fetchRealDashboard(children, childId);
      }
      return _previewDemoDashboard(children, childId);
    }

    return _fetchRealDashboard(realChildren, childId);
  }

  Future<ParentHomeData> _fetchRealDashboard(
    List<FamilyScopeChild> children,
    String? childId,
  ) async {
    // "Tất cả các con" => lấy data của con đầu tiên
    final target = _resolveChild(children, childId);

    final results = await Future.wait([
      childId == null
          ? _fetchAllSchedules(children)
          : _fetchSchedules(target?.id, childName: target?.name),
      _fetchAlerts(target?.id),
      _fetchAnalytics(target),
    ]);

    return ParentHomeData(
      children: children,
      selectedChildId: childId,
      schedules: results[0] as List<ParentScheduleItem>,
      alerts: results[1] as List<ParentAlertItem>,
      analytics: results[2] as ParentAnalyticsData?,
    );
  }

  // List demo (chưa liên kết con): chỉ con mẫu có báo cáo mẫu
  Future<ParentHomeData> _previewDemoDashboard(
    List<FamilyScopeChild> children,
    String? childId,
  ) async {
    final target = _resolveChild(children, childId);
    final analytics = target == null
        ? null
        : await _previewAnalyticsFor(target, isDemoList: true);

    final isRealIdSelected =
        target != null && childId != null && !_isMockChild(target.id);
    if (!isRealIdSelected) {
      return ParentHomeData(
        children: children,
        selectedChildId: childId,
        alerts: _filterFallbackAlerts(childId),
        schedules: _filterFallbackSchedules(childId),
        analytics: analytics,
      );
    }

    // Tùng trong list demo: thử API thật, lỗi => không gắn lịch/cảnh báo mẫu
    List<ParentScheduleItem> schedules;
    List<ParentAlertItem> alerts;
    try {
      final results = await Future.wait([
        _fetchSchedules(target.id, childName: target.name),
        _fetchAlerts(target.id),
      ]);
      schedules = results[0] as List<ParentScheduleItem>;
      alerts = results[1] as List<ParentAlertItem>;
    } catch (e, st) {
      AppLogger.w('ParentHome: demo-list real-ID dashboard failed', e);
      AppLogger.d('ParentHome demo-list stackTrace', st);
      schedules = const [];
      alerts = const [];
    }
    return ParentHomeData(
      children: children,
      selectedChildId: childId,
      alerts: alerts,
      schedules: schedules,
      analytics: analytics,
    );
  }

  @override
  Future<List<FamilyScopeChild>> getChildren() async {
    var realChildren = <FamilyScopeChild>[];
    try {
      realChildren = await _fetchChildren();
    } catch (e, stackTrace) {
      if (!enablePreviewFallback) {
        rethrow;
      }
      AppLogger.w(
        'ParentHome: fetch children failed, falling back to mock children',
        e,
      );
      AppLogger.d('ParentHome children stackTrace', stackTrace);
    }
    if (enablePreviewFallback) {
      return _mergeWithMockChildren(realChildren);
    }
    return realChildren;
  }

  @override
  Future<List<ParentAlertItem>> getAlerts({String? childId}) async {
    if (enablePreviewFallback) {
      final isRealChild =
          childId != null &&
          childId != studentMinhId &&
          childId != studentLanId;
      // Con thật lỗi API => rethrow, không trả list rỗng như "0 việc tồn đọng"
      if (isRealChild) return _fetchAlerts(childId);
      return _filterFallbackAlerts(childId);
    }
    return _fetchAlerts(childId);
  }

  @override
  Future<List<ParentScheduleItem>> getSchedules({String? childId}) async {
    if (childId == null) {
      if (!enablePreviewFallback) {
        return _fetchAllSchedules(await _recentChildren());
      }
      // Dev: có con thật => lịch thật; chưa có => lịch mẫu
      var real = <FamilyScopeChild>[];
      try {
        real = await _recentChildren();
      } catch (e) {
        AppLogger.w('ParentHome: children for all schedules failed', e);
      }
      return real.isNotEmpty
          ? _fetchAllSchedules(real)
          : _filterFallbackSchedules(null);
    }
    final name = _lastChildren?.where((c) => c.id == childId).firstOrNull?.name;
    if (enablePreviewFallback &&
        (childId == studentMinhId || childId == studentLanId)) {
      return _filterFallbackSchedules(childId);
    }
    if (enablePreviewFallback) {
      try {
        return await _fetchSchedules(childId, childName: name);
      } catch (e, st) {
        AppLogger.w(
          'ParentHome: getSchedules for real child failed, fallback to mock',
          e,
        );
        AppLogger.d('ParentHome getSchedules stackTrace', st);
        return _filterFallbackSchedules(childId);
      }
    }
    return _fetchSchedules(childId, childName: name);
  }

  @override
  Future<ParentAnalyticsData?> getAnalytics({String? childId}) async {
    final children = await getChildren();
    final target = _resolveChild(children, childId);
    if (enablePreviewFallback) {
      if (target == null) return _fallbackAnalytics(null);
      return _previewAnalyticsFor(target, isDemoList: _isDemoList(children));
    }
    return _fetchAnalytics(target);
  }

  @override
  Future<List<ParentAnalyticsData>> getAnalyticsList({String? childId}) async {
    final children = await getChildren();
    if (childId != null) {
      final target = _resolveChild(children, childId);
      if (target == null) return const [];
      final single = enablePreviewFallback
          ? await _previewAnalyticsFor(
              target,
              isDemoList: _isDemoList(children),
            )
          : await _fetchAnalytics(target);
      return single != null ? [single] : const [];
    }
    if (enablePreviewFallback) {
      final isDemoList = _isDemoList(children);
      final list = await Future.wait(
        children.map((c) => _previewAnalyticsFor(c, isDemoList: isDemoList)),
      );
      return list.whereType<ParentAnalyticsData>().toList();
    }
    return _fetchAllAnalytics(children);
  }

  // "Tất cả các con": con bị 403 (phụ huynh bị tắt quyền xem) bị bỏ qua;
  // chỉ báo lỗi khi mọi con đều 403, lỗi khác vẫn báo lỗi cả mục
  Future<List<ParentAnalyticsData>> _fetchAllAnalytics(
    List<FamilyScopeChild> children,
  ) async {
    (Object, StackTrace)? firstError;
    var failures = 0;
    final results = await Future.wait(
      children.map((c) async {
        try {
          return await _fetchAnalytics(c);
        } catch (e, st) {
          if (!isParentChildForbidden(e)) rethrow;
          AppLogger.w('ParentHome: analytics hidden for ${c.id}', e);
          firstError ??= (e, st);
          failures++;
          return null;
        }
      }),
    );
    final error = firstError;
    if (error != null && failures == children.length) {
      Error.throwWithStackTrace(error.$1, error.$2);
    }
    return results.whereType<ParentAnalyticsData>().toList();
  }

  // =========================================================================
  // FETCH HELPERS (BỌC TIMEOUT VÀ BÁO LỖI MINH BẠCH KHI GỌI API THẤT BẠI)
  // =========================================================================

  Future<List<FamilyScopeChild>> _fetchChildren() async {
    final api = _api;
    if (api == null) return [];
    try {
      // Giới hạn thời gian chờ tối đa 10 giây; nếu backend phản hồi chậm
      // hoặc mạng lỗi thì ném lỗi để UI hiển thị thông báo lỗi kèm nút Thử lại.
      final response = await api.getChildren().timeout(
        const Duration(seconds: 10),
      );
      final data = _extractData(response.data);
      final list = _extractList(data, keys: ['children', 'items']);
      final children = list
          .asMap()
          .entries
          .map(
            (e) => FamilyScopeChild.fromUserModel(
              UserModel.fromJson(e.value as Map<String, dynamic>),
              index: e.key,
            ),
          )
          .toList();
      _lastChildren = children;
      _childrenFetchedAt = DateTime.now();
      return children;
    } catch (e, stackTrace) {
      // Lỗi => không dùng list cũ cho lần sau
      clearCachedChildren();
      AppLogger.w('ParentHome: fetch children failed', e);
      AppLogger.d('ParentHome children stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý và hiển thị màn hình báo lỗi,
      // không tự ý dùng mock data khi API thất bại.
      rethrow;
    }
  }

  // "Tất cả các con": 1 request /schedule mỗi con, gộp + sắp theo giờ
  Future<List<ParentScheduleItem>> _fetchAllSchedules(
    List<FamilyScopeChild> children,
  ) async {
    Exception? firstError;
    var failures = 0;
    final lists = await Future.wait(
      children.map((c) async {
        try {
          return await _fetchSchedules(c.id, childName: c.name);
        } on Exception catch (e) {
          // 1 con lỗi không làm hỏng lịch các con còn lại
          firstError ??= e;
          failures++;
          return const <ParentScheduleItem>[];
        }
      }),
    );
    // Mọi con đều lỗi => báo lỗi thật, không hiện "không có buổi học"
    final error = firstError;
    if (error != null && failures == children.length) throw error;
    return lists.expand((l) => l).toList()
      ..sort((a, b) => a.startAt!.compareTo(b.startAt!));
  }

  @override
  void clearCachedChildren() {
    _lastChildren = null;
    _childrenFetchedAt = null;
  }

  // Dùng lại list con bloc vừa tải để không gọi /me/children lần nữa
  Future<List<FamilyScopeChild>> _recentChildren() async {
    final at = _childrenFetchedAt;
    final cached = _lastChildren;
    if (cached != null &&
        at != null &&
        DateTime.now().difference(at) < _childrenReuseWindow) {
      return cached;
    }
    return _fetchChildren();
  }

  Future<List<ParentScheduleItem>> _fetchSchedules(
    String? childId, {
    String? childName,
  }) async {
    final api = _api;
    if (childId == null || api == null) return [];
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final sunday = DateTime(
        today.year,
        today.month,
        today.day + 7 - today.weekday,
      );
      Future<HttpResponse<dynamic>> page(int p, int size, {DateTime? to}) => api
          .getSchedule(
            childId,
            from: childScheduleDate(today),
            to: to == null ? null : childScheduleDate(to),
            page: p,
            pageSize: size,
          )
          .timeout(const Duration(seconds: 10));
      // Dải tuần: mọi buổi còn lại của tuần này (lật trang, không cắt ở 20)
      var list = await fetchAllChildUpcomingSessions(
        (p, size) => page(p, size, to: sunday),
      );
      // Tuần này hết buổi → lấy 1 buổi gần nhất cho "Buổi tiếp theo"
      if (list.isEmpty) {
        list = await fetchAllChildUpcomingSessions(
          page,
          pageSize: 1,
          maxPages: 1,
        );
      }
      // Bỏ buổi đã kết thúc, sắp theo thời điểm thật
      return list
          .map((e) => _mapSchedule(e, childId: childId, childName: childName))
          .whereType<ParentScheduleItem>()
          .where((s) => s.statusAt(now) != ParentSessionStatus.completed)
          .toList()
        ..sort((a, b) => a.startAt!.compareTo(b.startAt!));
    } catch (e, stackTrace) {
      AppLogger.w('ParentHome: fetch schedule failed', e);
      AppLogger.d('ParentHome schedule stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý khi tải lịch của con thất bại.
      rethrow;
    }
  }

  Future<List<ParentAlertItem>> _fetchAlerts(String? childId) async {
    final api = _api;
    if (childId == null || api == null) return [];
    try {
      // Lọc server-side status=overdue; vẫn phân trang theo total sau lọc
      const pageSize = 50;
      // Cap cứng chỉ chặn loop khi total sai, không cắt ở 1000 bài
      const maxPages = 200;
      final list = <dynamic>[];
      var isComplete = false;
      int? total;
      for (var page = 1; page <= maxPages; page++) {
        final response = await api
            .getAssignments(
              childId,
              page: page,
              pageSize: pageSize,
              status: 'overdue',
            )
            .timeout(const Duration(seconds: 10));
        final data = _extractData(response.data);
        final pageItems = _extractList(data, keys: ['assignments', 'items']);
        list.addAll(pageItems);
        total = data is Map<String, dynamic>
            ? (data['total'] as num?)?.toInt()
            : null;
        if (pageItems.length < pageSize ||
            (total != null && list.length >= total)) {
          isComplete = true;
          break;
        }
      }
      final overdue = list
          .map((e) => _mapOverdueAlert(e as Map<String, dynamic>, childId))
          .whereType<ParentAlertItem>()
          .toList();
      if (!isComplete) {
        AppLogger.w(
          'ParentHome alerts: dừng ở $maxPages trang, '
          '${list.length}/${total ?? '?'} bài',
        );
        // Chạm cap => báo partial, không để UI hiện "0 việc tồn đọng"
        overdue.add(_partialAlertsNotice(childId, list.length, total));
      }
      return overdue;
    } catch (e, stackTrace) {
      AppLogger.w('ParentHome: fetch alerts failed', e);
      AppLogger.d('ParentHome alerts stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý khi tải thông báo bài tập của con thất bại.
      rethrow;
    }
  }

  Future<ParentAnalyticsData?> _fetchAnalytics(FamilyScopeChild? target) async {
    final api = _api;
    if (target == null || api == null) return null;
    try {
      final response = await api
          .getGrades(target.id)
          .timeout(const Duration(seconds: 10));
      final data = _extractData(response.data);
      // Backend hiện luôn trả final_grades rỗng; điểm thật nằm ở `grades`
      final finalGrades = data is Map<String, dynamic>
          ? (data['final_grades'] as List<dynamic>? ?? const [])
          : _extractList(data, keys: ['final_grades', 'items']);
      final rawGrades = data is Map<String, dynamic>
          ? (data['grades'] as List<dynamic>? ?? const [])
          : const <dynamic>[];
      final summary = _extractAverage(finalGrades);
      final classGrades = _summarizeClassGrades(rawGrades);
      // Không có điểm nào => chưa có dữ liệu, không dựng số giả
      if (summary == null && classGrades.isEmpty) return null;

      final classNames = summary != null
          ? finalGrades
                .whereType<Map<String, dynamic>>()
                .map((g) => g['class_name'] as String?)
                .whereType<String>()
                .where((n) => n.isNotEmpty)
                .toSet()
          : classGrades
                .map((g) => g.className)
                .where((n) => n.isNotEmpty)
                .toSet();

      return ParentAnalyticsData(
        childId: target.id,
        childBadgeColor: target.badgeColor,
        childName: target.name,
        className: target.className,
        // reportLabel null → UI dựng nhãn theo locale từ count bên dưới
        reportLabel: null,
        subjectName: classNames.length == 1 ? classNames.first : null,
        // Chưa có final_grades => fallback TB các lớp (cùng thang điểm)
        averageScore: summary?.average ?? _averageOfClasses(classGrades),
        gradedClassCount:
            summary?.count ??
            (_averageOfClasses(classGrades) == null
                ? null
                : classGrades.length),
        classGrades: classGrades,
      );
    } catch (e, stackTrace) {
      AppLogger.w('ParentHome: fetch analytics failed', e);
      AppLogger.d('ParentHome analytics stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý khi tải phân tích kết quả học tập thất bại.
      rethrow;
    }
  }

  // =========================================================================
  // MAP HELPERS
  // =========================================================================

  ParentScheduleItem? _mapSchedule(
    Map<String, dynamic> json, {
    required String childId,
    String? childName,
  }) {
    // `date` + giờ "HH:MM:SS"; thiếu ngày => bỏ, không gán nhầm hôm nay
    final range = ParentSessionTime.range(json);
    if (range == null) return null;
    final start = range.start;
    final end = range.end;
    String hhmm(DateTime t) =>
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';

    final className = json['class_name'] as String? ?? '';
    final room = json['room'] as String? ?? '';
    final isOnline = _isOnline(json);
    final topic = json['topic'] as String?;

    final classId = json['class_id']?.toString().trim();
    return ParentScheduleItem(
      id: json['id']?.toString(),
      childId: childId,
      classId: classId == null || classId.isEmpty ? null : classId,
      startAt: start,
      endAt: end,
      startTime: hhmm(start),
      endTime: end == null ? null : hhmm(end),
      // Backend không trả tên con => UI lấy theo childId
      childName: childName ?? json['child_name'] as String? ?? '',
      subjectName: className,
      lessonTopic: topic != null && topic.isNotEmpty ? topic : null,
      // Raw phòng; UI dựng nhãn l10n ("Phòng học A1" / "Tại cơ sở")
      locationOrLink: room,
      teacherOrRoom: json['instructor_name'] as String? ?? '',
      instructorId: json['instructor_id'] as String?,
      mode: isOnline ? ParentScheduleMode.online : ParentScheduleMode.offline,
      // Nhãn thời gian do UI tính theo giờ hiện tại
      statusLabel: '',
    );
  }

  ParentAlertItem _partialAlertsNotice(String childId, int loaded, int? total) {
    // Text do UI dựng theo locale từ [partialNotice]
    return ParentAlertItem(
      tier: ParentAlertTier.generalInfo,
      type: ParentAlertType.announcement,
      childId: childId,
      childName: '',
      subjectName: '',
      detail: '',
      metaText: '',
      tagLabel: '',
      partialNotice: (loaded: loaded, total: total),
    );
  }

  ParentAlertItem? _mapOverdueAlert(Map<String, dynamic> json, String childId) {
    final status = json['status'] as String?;
    if (status != 'overdue') return null;

    final title = json['title'] as String?;
    final dueDate = json['due_date'] as String? ?? '';
    final id = json['id'] as String? ?? json['assignment_id'] as String?;
    // BE /assignments không trả student_id => dùng con đang fetch để UI tra tên
    final studentId =
        json['student_id'] as String? ?? json['child_id'] as String? ?? childId;

    return ParentAlertItem(
      tier: ParentAlertTier.emergency,
      type: ParentAlertType.overdue,
      childId: studentId,
      targetId: id,
      // Rỗng → UI fallback tên con theo locale
      childName: json['child_name'] as String? ?? '',
      subjectName: json['course_name'] as String? ?? '',
      // Text do UI dựng theo locale từ [overdueNotice]
      detail: '',
      metaText: '',
      tagLabel: '',
      overdueNotice: (title: title, dueDate: dueDate),
    );
  }

  bool _isOnline(Map<String, dynamic> json) {
    final raw = [
      json['room'],
      json['location'],
      json['type'],
      json['meeting_url'],
      json['livestream_id'],
    ].whereType<String>().join(' ').toLowerCase();
    return raw.contains('online') ||
        raw.contains('meet') ||
        raw.contains('zoom') ||
        raw.contains('livestream');
  }

  // Gom điểm lẻ theo lớp; cùng thang => TB trên thang đó, khác thang => %
  List<ParentClassGrade> _summarizeClassGrades(List<dynamic> grades) {
    final groups = <String, List<({double score, double max})>>{};
    final names = <String, String>{};
    for (final g in grades) {
      if (g is! Map<String, dynamic>) continue;
      final score = (g['score'] as num?)?.toDouble();
      final max = (g['max_score'] as num?)?.toDouble();
      // Thiếu thang điểm => không quy đổi được, bỏ qua
      if (score == null || max == null || max <= 0) continue;
      final name = (g['class_name'] as String?)?.trim() ?? '';
      final key = (g['class_id'] as String?) ?? name;
      groups.putIfAbsent(key, () => []).add((score: score, max: max));
      // Rỗng → UI hiện nhãn lớp mặc định theo locale
      names.putIfAbsent(key, () => name);
    }

    return [
      for (final entry in groups.entries)
        _classGradeOf(names[entry.key]!, entry.value),
    ];
  }

  ParentClassGrade _classGradeOf(
    String className,
    List<({double score, double max})> items,
  ) {
    final sameScale = items.every((i) => i.max == items.first.max);
    final values = items.map(
      (i) => sameScale ? i.score : i.score / i.max * 100,
    );
    final avg = values.reduce((a, b) => a + b) / items.length;
    return ParentClassGrade(
      className: className,
      score: double.parse(avg.toStringAsFixed(1)),
      maxScore: sameScale ? items.first.max : 100,
      gradeCount: items.length,
    );
  }

  // Khác thang điểm => không gộp được, trả null thay vì số sai đơn vị
  double? _averageOfClasses(List<ParentClassGrade> grades) {
    if (grades.isEmpty) return null;
    final scale = grades.first.maxScore;
    if (grades.any((g) => g.maxScore != scale)) return null;
    final avg =
        grades.map((g) => g.score).reduce((a, b) => a + b) / grades.length;
    return double.parse(avg.toStringAsFixed(1));
  }

  ({double average, int count})? _extractAverage(List<dynamic> grades) {
    if (grades.isEmpty) return null;
    var total = 0.0;
    var count = 0;
    for (final g in grades) {
      if (g is! Map<String, dynamic>) continue;
      final value = g['weighted_average'] ?? g['average'];
      if (value == null) continue;
      final parsed = double.tryParse(value.toString());
      if (parsed != null) {
        total += parsed;
        count++;
      }
    }
    if (count == 0) return null;
    return (
      average: double.parse((total / count).toStringAsFixed(1)),
      count: count,
    );
  }

  // =========================================================================
  // EXTRACT HELPERS
  // =========================================================================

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
      if (data['data'] is List) return data['data'] as List<dynamic>;
    }
    return [];
  }

  FamilyScopeChild? _resolveChild(
    List<FamilyScopeChild> children,
    String? childId,
  ) {
    if (children.isEmpty) return null;
    if (childId == null) return children.first;
    return children.where((c) => c.id == childId).firstOrNull ?? children.first;
  }

  // =========================================================================
  // FALLBACK DATA (PREVIEW MOCKUP)
  // =========================================================================

  static const String studentTungId = '31843f49-fd61-47aa-af78-d1badbdcce52';
  static const String studentMinhId = 'a055e1b3-bbfe-46b1-8e01-df7aac8c2732';
  static const String studentLanId = 'a0f88b81-94ca-4328-b46a-b61a1a53a9ad';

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
      FamilyScopeChild.sample(
        id: studentMinhId,
        name: 'Minh',
        className: '10A1',
      ),
      FamilyScopeChild.sample(id: studentLanId, name: 'Lan', className: '7B'),
    ];
  }

  List<ParentAlertItem> _filterFallbackAlerts(String? childId) {
    final allAlerts = [
      // Tier 1: Khẩn cấp / Quá hạn / Đổi lịch bất thường
      const ParentAlertItem(
        tier: ParentAlertTier.emergency,
        type: ParentAlertType.overdue,
        childId: studentMinhId,
        childName: 'Minh',
        subjectName: 'Hình học 10',
        detail: '1 bài tập trắc nghiệm đã quá hạn nộp',
        metaText: 'Hạn chót: 23:59 hôm qua',
        tagLabel: 'Quá hạn',
      ),
      const ParentAlertItem(
        tier: ParentAlertTier.emergency,
        type: ParentAlertType.scheduleChange,
        childId: studentLanId,
        childName: 'Lan',
        subjectName: 'Anh văn giao tiếp',
        detail: 'Lớp đổi giờ bắt đầu sang 17:00 (lùi 30 phút)',
        metaText: 'Giáo viên vừa cập nhật',
        tagLabel: 'Đổi lịch',
      ),
      // Tier 2: Đến hạn trong hôm nay
      const ParentAlertItem(
        tier: ParentAlertTier.dueToday,
        type: ParentAlertType.dueToday,
        childId: studentMinhId,
        childName: 'Minh',
        subjectName: 'Ngữ văn 10',
        detail: 'Bài viết luận văn học đến hạn nộp tối nay',
        metaText: 'Hạn chót: 23:59 hôm nay',
        tagLabel: 'Đến hạn hôm nay',
      ),
      // Tier 3: Sự kiện tiếp theo (Sắp tới)
      const ParentAlertItem(
        tier: ParentAlertTier.nextEvent,
        type: ParentAlertType.upcomingExam,
        childId: studentLanId,
        childName: 'Lan',
        subjectName: 'Toán 7',
        detail: 'Bài kiểm tra giữa kỳ vào Thứ Năm tuần này',
        metaText: 'Chuẩn bị máy tính Casio & thước kẻ',
        tagLabel: 'Sắp tới',
      ),
      // Tier 4: Tổng quan / Thông tin chung
      const ParentAlertItem(
        tier: ParentAlertTier.generalInfo,
        type: ParentAlertType.announcement,
        childId: studentMinhId,
        childName: 'Minh',
        subjectName: 'Vật lý 10',
        detail: 'Giáo viên nhận xét: Nắm vững kiến thức động học',
        metaText: 'Đã hoàn thành 5/5 bài tập tuần 4',
        tagLabel: 'Thông tin',
      ),
    ];

    final filtered =
        (childId == null
              ? allAlerts
              : allAlerts.where((a) => a.childId == childId).toList())
          ..sort((a, b) => a.tier.index.compareTo(b.tier.index));
    return filtered;
  }

  List<ParentScheduleItem> _filterFallbackSchedules(String? childId) {
    const allSchedules = [
      ParentScheduleItem(
        id: 'home_sched_minh_1',
        childId: studentMinhId,
        startTime: '09:00',
        endTime: '10:00',
        childName: 'Minh',
        childInitial: 'M',
        childBadgeColor: AchievementColors.blue,
        subjectName: 'Toán (Đại số 10)',
        lessonTopic: 'Phương trình bậc hai & Định lý Vi-ét',
        locationOrLink: 'Google Meet',
        teacherOrRoom: 'Cô Lan',
        mode: ParentScheduleMode.online,
        status: ParentSessionStatus.inProgress,
        statusLabel: 'Đang diễn ra',
        durationMinutes: 60,
      ),
      ParentScheduleItem(
        id: 'home_sched_lan_1',
        childId: studentLanId,
        startTime: '14:00',
        endTime: '15:30',
        childName: 'Lan',
        childInitial: 'L',
        childBadgeColor: AchievementColors.pink,
        subjectName: 'Tiếng Anh giao tiếp',
        lessonTopic: 'Speaking Fluency & Unit 4 Presentation',
        locationOrLink: 'Phòng 302, CS Phan Xích Long',
        teacherOrRoom: 'Thầy Nam',
        mode: ParentScheduleMode.offline,
        status: ParentSessionStatus.upcoming,
        statusLabel: 'Sắp diễn ra',
        durationMinutes: 90,
      ),
      ParentScheduleItem(
        id: 'home_sched_minh_2',
        childId: studentMinhId,
        startTime: '07:30',
        endTime: '08:45',
        childName: 'Minh',
        childInitial: 'M',
        childBadgeColor: AchievementColors.blue,
        subjectName: 'Khoa học tự nhiên',
        lessonTopic: 'Cấu tạo phân tử & Phản ứng hoá học cơ bản',
        locationOrLink: 'Phòng 101, CS Quận 1',
        teacherOrRoom: 'Thầy Hùng',
        mode: ParentScheduleMode.offline,
        status: ParentSessionStatus.completed,
        statusLabel: 'Đã kết thúc',
        durationMinutes: 75,
      ),
    ];
    if (childId == studentMinhId) {
      return allSchedules.where((s) => s.childName == 'Minh').toList();
    }
    if (childId == studentLanId) {
      return allSchedules.where((s) => s.childName == 'Lan').toList();
    }
    return allSchedules;
  }

  // Báo cáo mẫu chỉ cho ID mẫu (Minh, Lan)
  bool _isMockChild(String id) => id == studentMinhId || id == studentLanId;

  // List demo chỉ xuất hiện khi chưa có con thật (xem _mergeWithMockChildren)
  bool _isDemoList(List<FamilyScopeChild> children) =>
      children.any((c) => _isMockChild(c.id));

  // Preview: con mẫu dùng demo, con khác luôn dùng API thật
  Future<ParentAnalyticsData?> _previewAnalyticsFor(
    FamilyScopeChild child, {
    required bool isDemoList,
  }) async {
    if (_isMockChild(child.id)) return _fallbackAnalytics(child);
    try {
      return await _fetchAnalytics(child);
    } catch (e) {
      // Con thật đã liên kết: rethrow để section hiện lỗi
      if (!isDemoList) rethrow;
      // Tùng trong list demo chưa liên kết => chưa có dữ liệu, không gắn mẫu
      AppLogger.w('ParentHome: demo-list child analytics failed', e);
      return null;
    }
  }

  ParentAnalyticsData _fallbackAnalytics(FamilyScopeChild? target) {
    final isLan = target?.id == studentLanId;
    final name = target?.name ?? (isLan ? 'Lan' : 'Minh');
    final className = target?.className ?? (isLan ? 'Lớp 7B' : 'Lớp 10A1');
    final subject = isLan ? 'Tiếng Anh' : 'Toán';
    final reportLabel = 'Báo cáo tuần 42 • Môn $subject';
    final averageScore = isLan ? 8.8 : 8.4;
    final weeklyTrend = isLan
        ? const [0.5, 0.6, 0.7, 0.85, 0.95]
        : const [0.35, 0.5, 0.65, 0.8, 0.95];

    return ParentAnalyticsData(
      childId: target?.id ?? (isLan ? studentLanId : studentMinhId),
      childBadgeColor: target?.badgeColor,
      childName: name,
      className: className,
      reportLabel: reportLabel,
      subjectName: subject,
      progressPercent: isLan ? 18 : 15,
      averageScore: averageScore,
      weeklyTrend: weeklyTrend,
      insightText: isLan
          ? 'Tiến bộ vượt bậc ở dạng Viết luận môn Tiếng Anh. '
                'Hoàn thành 100% bài tập giao về nhà đúng hạn.'
          : _fallbackInsightText,

      insightHighlight: isLan ? 'Viết luận' : 'Đọc hiểu',
      isPreview: true,
    );
  }

  static const _fallbackInsightText =
      'Cải thiện rõ ở dạng Đọc hiểu so với 3 buổi gần đây. '
      'Tốc độ làm bài trắc nghiệm nhanh hơn 22%.';

  @override
  Future<void> sendLinkRequest({
    required String studentEmail,
    required String relationship,
    String? message,
  }) async {
    final api = _api;
    if (api == null) throw Exception('API client not available');

    final body = <String, dynamic>{
      'student_email': studentEmail,
      'relationship': relationship,
      if (message != null && message.isNotEmpty) 'message': message,
    };

    final response = await api.createLinkRequest(body);
    if (response.response.statusCode != 200 &&
        response.response.statusCode != 201) {
      final data = response.data as Map<String, dynamic>?;
      throw Exception(data?['message'] ?? 'Không thể gửi yêu cầu liên kết');
    }
  }
}
