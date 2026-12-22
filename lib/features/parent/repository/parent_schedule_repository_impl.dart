import 'package:flutter/material.dart';

import 'package:study/config/preview_flags.dart';
import 'package:study/core/logger/app_logger.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/data/models/parent_session_time.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/child_schedule_pages.dart';
import 'package:study/features/parent/repository/parent_schedule_repository.dart';
import 'package:study/theme/achievement_colors.dart';

class ParentScheduleRepositoryImpl implements ParentScheduleRepository {
  ParentScheduleRepositoryImpl({
    ParentHomeApiClient? apiClient,
    this.enablePreviewFallback = kPreviewDataEnabled,
  }) : _apiClient = apiClient;

  final ParentHomeApiClient? _apiClient;
  final bool enablePreviewFallback;

  // Cache trong 1 lần tải: getChildren/getSessionsForDate/... dùng chung
  // response; TTL chặn data cũ nếu caller quên invalidate
  static const _cacheTtl = Duration(seconds: 30);
  DateTime? _cachedAt;
  Future<List<FamilyScopeChild>>? _childrenCache;
  final _scheduleCache = <String, Future<List<ParentScheduleSession>>>{};

  @override
  void invalidateCache() {
    _cachedAt = null;
    _childrenCache = null;
    _scheduleCache.clear();
  }

  void _expireCache() {
    final at = _cachedAt;
    if (at != null && DateTime.now().difference(at) > _cacheTtl) {
      invalidateCache();
    }
    _cachedAt ??= DateTime.now();
  }

  // Lỗi không được cache để lần tải sau gọi lại API
  Future<T> _remember<T>(Future<T> future, void Function() evict) {
    future.then<void>((_) {}, onError: (_) => evict());
    return future;
  }

  static const String studentTungId = '31843f49-fd61-47aa-af78-d1badbdcce52';
  static const String studentMinhId = 'a055e1b3-bbfe-46b1-8e01-df7aac8c2732';
  static const String studentLanId = 'a0f88b81-94ca-4328-b46a-b61a1a53a9ad';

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
        'ParentSchedule: fetch real children failed, fallback to mock',
        e,
      );
      AppLogger.d('ParentSchedule children stackTrace', stackTrace);
    }

    // 2. Nếu bật fallback, gộp với con mẫu Minh & Lan giống như trang Home
    if (enablePreviewFallback) {
      return _mergeWithMockChildren(realChildren);
    }
    return realChildren;
  }

  @override
  Future<List<ParentScheduleSession>> getSessionsForDate({
    String? childId,
    required DateTime date,
  }) async {
    final allSessions = await _getAllSessionsForTarget(
      childId: childId,
      anchorDate: date,
    );

    var filtered = allSessions.where((s) => _isSameDay(s.startTime, date));

    if (childId != null && childId.isNotEmpty) {
      filtered = filtered.where((s) => s.childId == childId);
    }

    final list = filtered.toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  @override
  Future<Map<DateTime, List<String>>> getEventsMapByMonth({
    String? childId,
    required DateTime month,
  }) async {
    final allSessions = await _getAllSessionsForTarget(
      childId: childId,
      anchorDate: month,
    );
    final map = <DateTime, Set<String>>{};

    for (final session in allSessions) {
      if (childId != null && childId.isNotEmpty && session.childId != childId) {
        continue;
      }
      final dateKey = DateTime(
        session.startTime.year,
        session.startTime.month,
        session.startTime.day,
      );
      map.putIfAbsent(dateKey, () => <String>{}).add(session.childId);
    }

    return map.map((key, value) => MapEntry(key, value.toList()));
  }

  @override
  Future<int> getSessionCountForWeek({
    String? childId,
    required DateTime anchorDate,
  }) async {
    final monday = anchorDate.subtract(Duration(days: anchorDate.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    final allSessions = await _getAllSessionsForTarget(
      childId: childId,
      anchorDate: anchorDate,
    );

    final weekSessions = allSessions.where((s) {
      if (childId != null && childId.isNotEmpty && s.childId != childId) {
        return false;
      }
      final sDate = DateTime(
        s.startTime.year,
        s.startTime.month,
        s.startTime.day,
      );
      final mDate = DateTime(monday.year, monday.month, monday.day);
      final suDate = DateTime(sunday.year, sunday.month, sunday.day);
      return !sDate.isBefore(mDate) && !sDate.isAfter(suDate);
    });

    return weekSessions.length;
  }

  @override
  Future<List<ParentScheduleSession>> getScheduleSessions({
    String? childId,
    DateTime? date,
    ParentScheduleTab tab = ParentScheduleTab.week,
  }) async {
    final targetDate = date ?? DateTime.now();
    return getSessionsForDate(childId: childId, date: targetDate);
  }

  @override
  Future<List<DateTime>> getEventDates({
    String? childId,
    required DateTime anchorDate,
  }) async {
    final eventsMap = await getEventsMapByMonth(
      childId: childId,
      month: anchorDate,
    );
    return eventsMap.keys.toList();
  }

  // =========================================================================
  // API FETCH & SYNC HELPERS
  // =========================================================================

  Future<List<FamilyScopeChild>> _fetchRealChildren() {
    _expireCache();
    final cached = _childrenCache;
    if (cached != null) return cached;
    final future = _loadRealChildren();
    _childrenCache = future;
    return _remember(future, () {
      if (identical(_childrenCache, future)) _childrenCache = null;
    });
  }

  Future<List<FamilyScopeChild>> _loadRealChildren() async {
    if (_apiClient == null) return [];
    try {
      // Giới hạn thời gian chờ tối đa 10 giây; nếu lỗi mạng thì ném lỗi
      final response = await _apiClient.getChildren().timeout(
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
      AppLogger.w('ParentSchedule: fetch real children failed', e);
      AppLogger.d('ParentSchedule children stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý và hiển thị thông báo lỗi trên UI tab Lịch học
      rethrow;
    }
  }

  Future<List<ParentScheduleSession>> _fetchRealSchedules(
    String childId,
    String childName,
    Color childBadgeColor, {
    required DateTime from,
    required DateTime to,
  }) {
    _expireCache();
    // Cache theo con + khoảng ngày đang xem
    final key = '$childId|${childScheduleDate(from)}|${childScheduleDate(to)}';
    final cached = _scheduleCache[key];
    if (cached != null) return cached;
    final future = _loadRealSchedules(
      childId,
      childName,
      childBadgeColor,
      from: from,
      to: to,
    );
    _scheduleCache[key] = future;
    return _remember(future, () {
      if (identical(_scheduleCache[key], future)) {
        _scheduleCache.remove(key);
      }
    });
  }

  Future<List<ParentScheduleSession>> _loadRealSchedules(
    String childId,
    String childName,
    Color childBadgeColor, {
    required DateTime from,
    required DateTime to,
  }) async {
    final api = _apiClient;
    if (api == null) return [];
    try {
      // Lọc theo khoảng đang xem + lật trang theo upcoming_total (mặc định
      // backend chỉ trả 20 buổi); mỗi trang chờ tối đa 10 giây
      final list = await fetchAllChildUpcomingSessions(
        (page, pageSize) => api
            .getSchedule(
              childId,
              from: childScheduleDate(from),
              to: childScheduleDate(to),
              page: page,
              pageSize: pageSize,
            )
            .timeout(const Duration(seconds: 10)),
      );
      return list
          .map(
            (e) => _mapRealSchedule(
              e,
              childId: childId,
              childName: childName,
              childBadgeColor: childBadgeColor,
            ),
          )
          .whereType<ParentScheduleSession>()
          .toList();
    } catch (e, stackTrace) {
      AppLogger.w('ParentSchedule: fetch real schedule failed', e);
      AppLogger.d('ParentSchedule schedule stackTrace', stackTrace);
      // Ném lỗi để Bloc xử lý khi tải lịch học thất bại
      rethrow;
    }
  }

  ParentScheduleSession? _mapRealSchedule(
    Map<String, dynamic> json, {
    required String childId,
    required String childName,
    required Color childBadgeColor,
  }) {
    // upcoming_sessions: `date` + giờ "HH:MM:SS"; không gán nhầm sang hôm nay
    final range = ParentSessionTime.range(json);
    if (range == null) return null;
    final startDt = range.start;
    final endDt = range.end ?? startDt.add(const Duration(minutes: 90));
    final className =
        json['class_name'] as String? ??
        json['subject'] as String? ??
        'Lớp học';
    final topic =
        json['lesson_topic'] as String? ??
        json['topic'] as String? ??
        json['title'] as String? ??
        // Rỗng → UI hiện "Chưa cập nhật nội dung bài học" theo locale
        '';
    final instructor =
        json['instructor_name'] as String? ??
        json['teacher'] as String? ??
        'Giáo viên';
    final room =
        json['room'] as String? ??
        (json['meeting_url'] != null ? 'Google Meet' : 'Tại cơ sở');

    return ParentScheduleSession(
      id: json['id']?.toString() ?? 'real_${startDt.millisecondsSinceEpoch}',
      childId: childId,
      childName: childName,
      childInitial: childName.isNotEmpty ? childName[0].toUpperCase() : 'C',
      childBadgeColor: childBadgeColor,
      subjectName: className,
      lessonTopic: topic,
      startTime: startDt,
      endTime: endDt,
      instructorName: instructor,
      instructorId: _nonEmpty(json['instructor_id']),
      status: startDt.isBefore(DateTime.now())
          ? ParentSessionStatus.completed
          : ParentSessionStatus.upcoming,
      roomOrPlatform: room,
      classId: _nonEmpty(json['class_id']),
    );
  }

  static String? _nonEmpty(Object? raw) {
    final text = raw?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  Future<List<ParentScheduleSession>> _getAllSessionsForTarget({
    String? childId,
    required DateTime anchorDate,
  }) async {
    final list = <ParentScheduleSession>[];
    var realChildren = <FamilyScopeChild>[];
    try {
      realChildren = await _fetchRealChildren();
    } catch (e, stackTrace) {
      if (!enablePreviewFallback) {
        rethrow;
      }
      AppLogger.w('ParentSchedule: fetch real children in sessions failed', e);
      AppLogger.d('ParentSchedule children stackTrace', stackTrace);
    }

    // 1. Tải lịch của con thật từ backend, đủ các tuần chạm tháng đang xem
    final range = _visibleRange(anchorDate);
    // Mai Hoàng Tùng là tài khoản thật, chỉ hiển thị lịch học thật từ API,
    // tuyệt đối không tự sinh mock ca học khi backend chưa có lịch.
    if (realChildren.isNotEmpty) {
      for (final child in realChildren) {
        if (childId == null || childId == child.id) {
          try {
            final realSessions = await _fetchRealSchedules(
              child.id,
              child.name,
              child.badgeColor,
              from: range.from,
              to: range.to,
            );
            if (realSessions.isNotEmpty) {
              list.addAll(realSessions);
            }
          } catch (e, stackTrace) {
            AppLogger.w(
              'ParentSchedule: fetch schedule for ${child.id} failed',
              e,
            );
            AppLogger.d('ParentSchedule child schedule stackTrace', stackTrace);
            if (!enablePreviewFallback) {
              rethrow;
            }
          }
        }
      }
    }

    // 2. Gộp mock sessions của Minh & Lan khi enablePreviewFallback
    // để phục vụ demo tính năng Family Scope
    if (enablePreviewFallback) {
      if (childId == null ||
          childId == studentMinhId ||
          childId == studentLanId) {
        list.addAll(_buildMockSessionsForMonth(anchorDate));
      }
    }

    return list;
  }

  // =========================================================================
  // MOCK DATA GENERATORS (DEMO FAMILY SCOPE CHO 2 CON MẪU MINH & LAN)
  // =========================================================================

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
        badgeColor: AchievementColors.blue,
      ),
      const FamilyScopeChild(
        id: studentLanId,
        name: 'Lan',
        className: '7B',
        initialLetter: 'L',
        badgeColor: AchievementColors.pink,
      ),
    ];
  }

  List<ParentScheduleSession> _buildMockSessionsForMonth(DateTime anchorMonth) {
    final now = DateTime.now();
    final y = anchorMonth.year;
    final m = anchorMonth.month;
    final daysInMonth = DateTime(y, m + 1, 0).day;
    final list = <ParentScheduleSession>[];

    // 1. Luôn tạo ca học cho ngày HÔM NAY thực tế
    if (now.year == y && now.month == m) {
      list.addAll([
        ParentScheduleSession(
          id: 'mock_${now.day}_minh_1',
          childId: studentMinhId,
          childName: 'Minh',
          childInitial: 'M',
          childBadgeColor: AchievementColors.blue,
          subjectName: 'Toán (Đại số 10)',
          lessonTopic: 'Phương trình bậc hai & Định lý Vi-ét',
          startTime: DateTime(y, m, now.day, 9, 0),
          endTime: DateTime(y, m, now.day, 10, 0),
          instructorName: 'Cô Lan',
          status: ParentSessionStatus.inProgress,
          roomOrPlatform: 'Google Meet',
        ),
        ParentScheduleSession(
          id: 'mock_${now.day}_minh_2',
          childId: studentMinhId,
          childName: 'Minh',
          childInitial: 'M',
          childBadgeColor: AchievementColors.blue,
          subjectName: 'Vật lý 10',
          lessonTopic: 'Chuyển động thẳng biến đổi đều & Đồ thị vận tốc',
          startTime: DateTime(y, m, now.day, 15, 30),
          endTime: DateTime(y, m, now.day, 17, 0),
          instructorName: 'Thầy Dũng',
          status: ParentSessionStatus.upcoming,
          roomOrPlatform: 'Phòng 204, CS Phan Xích Long',
        ),
        ParentScheduleSession(
          id: 'mock_${now.day}_lan_1',
          childId: studentLanId,
          childName: 'Lan',
          childInitial: 'L',
          childBadgeColor: AchievementColors.pink,
          subjectName: 'Tiếng Anh giao tiếp',
          lessonTopic: 'Speaking Fluency & Unit 4 Presentation',
          startTime: DateTime(y, m, now.day, 14, 0),
          endTime: DateTime(y, m, now.day, 15, 30),
          instructorName: 'Thầy Nam',
          status: ParentSessionStatus.upcoming,
          roomOrPlatform: 'Phòng 302, CS Phan Xích Long',
        ),
      ]);
    }

    // 2. Mock các ngày khác trong tháng theo mẫu Ảnh 3
    final minhDays = {
      1,
      3,
      5,
      7,
      9,
      10,
      12,
      14,
      16,
      18,
      19,
      21,
      23,
      24,
      28,
      31,
    };
    for (final day in minhDays) {
      final isToday = now.year == y && now.month == m && day == now.day;
      if (day > daysInMonth || isToday) continue;
      list.add(
        ParentScheduleSession(
          id: 'mock_${day}_minh',
          childId: studentMinhId,
          childName: 'Minh',
          childInitial: 'M',
          childBadgeColor: AchievementColors.blue,
          subjectName: day % 2 == 0 ? 'Tin học 10' : 'Toán (Đại số 10)',
          lessonTopic: day % 2 == 0
              ? 'Lập trình Python cơ bản & Cấu trúc rẽ nhánh'
              : 'Hàm số bậc nhất và đồ thị ứng dụng',
          startTime: DateTime(y, m, day, 9, 0),
          endTime: DateTime(y, m, day, 10, 30),
          instructorName: day % 2 == 0 ? 'Thầy Hoàng' : 'Cô Lan',
          status: day < now.day
              ? ParentSessionStatus.completed
              : ParentSessionStatus.upcoming,
          roomOrPlatform: day % 2 == 0 ? 'Google Meet' : 'Phòng 101, CS Quận 1',
        ),
      );
    }

    final lanDays = {2, 4, 6, 9, 10, 13, 14, 15, 18, 20, 23, 24, 26, 28, 30};
    for (final day in lanDays) {
      final isToday = now.year == y && now.month == m && day == now.day;
      if (day > daysInMonth || isToday) continue;
      list.add(
        ParentScheduleSession(
          id: 'mock_${day}_lan',
          childId: studentLanId,
          childName: 'Lan',
          childInitial: 'L',
          childBadgeColor: AchievementColors.pink,
          subjectName: day % 3 == 0 ? 'Ngữ văn 7' : 'Tiếng Anh giao tiếp',
          lessonTopic: day % 3 == 0
              ? 'Phân tích văn bản nghị luận xã hội'
              : 'Vocabulary in Context & Pronunciation Practice',
          startTime: DateTime(y, m, day, 14, 0),
          endTime: DateTime(y, m, day, 15, 30),
          instructorName: day % 3 == 0 ? 'Cô Mai' : 'Thầy Nam',
          status: day < now.day
              ? ParentSessionStatus.completed
              : ParentSessionStatus.upcoming,
          roomOrPlatform: day % 3 == 0 ? 'Phòng 202' : 'Google Meet',
        ),
      );
    }

    return list;
  }

  // =========================================================================
  // UTILITIES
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

  // Tháng chứa [anchor], nới ra thứ 2 đầu tuần / chủ nhật cuối tuần để lịch
  // tuần cắt ngang 2 tháng vẫn đủ buổi
  static ({DateTime from, DateTime to}) _visibleRange(DateTime anchor) {
    final first = DateTime(anchor.year, anchor.month);
    final last = DateTime(anchor.year, anchor.month + 1, 0);
    return (
      from: DateTime(first.year, first.month, first.day - first.weekday + 1),
      to: DateTime(last.year, last.month, last.day + 7 - last.weekday),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
