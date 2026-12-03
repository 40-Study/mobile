import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/bloc/parent_load_error.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class ParentHomeBloc extends Bloc<ParentHomeEvent, ParentHomeState> {
  ParentHomeBloc(
    this._repository, {
    ChildAttendanceRepository? attendanceRepository,
    ChildAbsenceRepository? absenceRepository,
    ParentPaymentRepository? paymentRepository,
    ParentLearningRepository? learningRepository,
    DateTime Function()? clock,
  }) : _attendance = attendanceRepository,
       _absence = absenceRepository,
       _payment = paymentRepository,
       _learning = learningRepository,
       _clock = clock ?? DateTime.now,
       super(const ParentHomeInitial()) {
    on<ParentHomeStarted>(_onStarted);
    on<ParentHomeChildSelected>(_onChildSelected);
    on<ParentHomeRefreshed>(_onRefreshed);
    on<ParentHomeChildrenChanged>(_onChildrenChanged);
    on<ParentHomeSectionRetried>(_onSectionRetried);
  }

  final ParentHomeRepository _repository;
  final ChildAttendanceRepository? _attendance;
  final ChildAbsenceRepository? _absence;
  final ParentPaymentRepository? _payment;
  final ParentLearningRepository? _learning;
  final DateTime Function() _clock;

  /// Chỉ nhắc buổi vắng gần đây, buổi cũ hơn xem ở Chuyên cần.
  static const absenceLookback = Duration(days: 14);
  String? _selectedChildId;
  // Phiên tải theo con đang chọn; response của phiên cũ bị bỏ
  int _loadSeq = 0;

  Future<void> _onStarted(
    ParentHomeStarted event,
    Emitter<ParentHomeState> emit,
  ) async {
    await _initializeDashboard(emit);
  }

  Future<void> _onChildSelected(
    ParentHomeChildSelected event,
    Emitter<ParentHomeState> emit,
  ) async {
    _selectedChildId = event.childId;
    final currentState = state;
    if (currentState is ParentHomeSuccess) {
      final seq = ++_loadSeq;
      emit(
        currentState.copyWith(
          selectedChildId: _selectedChildId,
          clearSelectedChild: _selectedChildId == null,
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
          // Dữ liệu bổ sung của con cũ → bỏ
          absenceTodos: const [],
          pendingOrders: const [],
          weekAttendance: () => null,
          attendanceRate: () => null,
          weekRecords: () => null,
          classes: () => null,
        ),
      );
      await _loadSectionsIndependently(emit, seq);
    } else {
      await _initializeDashboard(emit);
    }
  }

  Future<void> _onRefreshed(
    ParentHomeRefreshed event,
    Emitter<ParentHomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is ParentHomeSuccess) {
      final seq = ++_loadSeq;
      emit(
        currentState.copyWith(
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
        ),
      );
      // Kéo làm mới cũng sync list con (vd. con vừa accept trên web)
      try {
        final children = await _repository.getChildren();
        if (seq != _loadSeq) return;
        _resolveSelectedChild(children);
        final current = state;
        if (current is ParentHomeSuccess) {
          emit(
            current.copyWith(
              children: children,
              selectedChildId: _selectedChildId,
              clearSelectedChild: _selectedChildId == null,
              clearChildrenSyncFailure: true,
            ),
          );
        }
      } catch (e) {
        if (seq != _loadSeq) return;
        // Lỗi list con: giữ list cũ nhưng lưu Failure để UI báo + retry
        final current = state;
        if (current is ParentHomeSuccess) {
          emit(
            current.copyWith(
              childrenSyncFailure: e is Failure ? e : const UnknownFailure(),
            ),
          );
        }
      }
      if (seq != _loadSeq) return;
      await _loadSectionsIndependently(emit, seq);
    } else {
      await _initializeDashboard(emit);
    }
  }

  Future<void> _onChildrenChanged(
    ParentHomeChildrenChanged event,
    Emitter<ParentHomeState> emit,
  ) async {
    // Chưa Started thì để Started tự load, tránh gọi API thừa
    if (state is ParentHomeInitial) return;
    await _initializeDashboard(emit);
  }

  Future<void> _onSectionRetried(
    ParentHomeSectionRetried event,
    Emitter<ParentHomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ParentHomeSuccess) return;
    // Retry thuộc phiên hiện tại, không mở phiên mới
    final seq = _loadSeq;

    switch (event.section) {
      case ParentHomeSection.alerts:
        emit(
          currentState.copyWith(
            alertsStatus: HomeSectionStatus.loading,
            alertsErrorMessage: null,
          ),
        );
        await Future.wait([_fetchAlerts(emit, seq), _fetchExtras(emit, seq)]);
      case ParentHomeSection.schedules:
        emit(
          currentState.copyWith(
            schedulesStatus: HomeSectionStatus.loading,
            schedulesErrorMessage: null,
          ),
        );
        await _fetchSchedules(emit, seq);
      case ParentHomeSection.analytics:
        emit(
          currentState.copyWith(
            analyticsStatus: HomeSectionStatus.loading,
            analyticsErrorMessage: null,
          ),
        );
        await _fetchAnalytics(emit, seq);
    }
  }

  Future<void> _initializeDashboard(Emitter<ParentHomeState> emit) async {
    final seq = ++_loadSeq;
    // Phiên mới (login/đổi con) => bỏ list con cũ trong repo
    _repository.clearCachedChildren();
    emit(const ParentHomeLoading());
    try {
      final children = await _repository.getChildren();
      if (seq != _loadSeq) return;
      _resolveSelectedChild(children);
      emit(
        ParentHomeSuccess(
          children: children,
          selectedChildId: _selectedChildId,
          alertsStatus: HomeSectionStatus.loading,
          schedulesStatus: HomeSectionStatus.loading,
          analyticsStatus: HomeSectionStatus.loading,
        ),
      );
      await _loadSectionsIndependently(emit, seq);
    } catch (e) {
      if (seq != _loadSeq) return;
      emit(ParentHomeFailure(_formatErrorMessage(e)));
    }
  }

  // Con đang chọn đã bị gỡ → fallback con đầu tiên (hoặc null nếu hết con)
  void _resolveSelectedChild(List<FamilyScopeChild> children) {
    if (_selectedChildId != null &&
        !children.any((c) => c.id == _selectedChildId)) {
      _selectedChildId = children.firstOrNull?.id;
    }
  }

  Future<void> _loadSectionsIndependently(
    Emitter<ParentHomeState> emit,
    int seq,
  ) async {
    // Tải song song cả 3 khối, lỗi ở khối nào xử lý riêng ở khối đó
    await Future.wait([
      _fetchAlerts(emit, seq),
      _fetchSchedules(emit, seq),
      _fetchAnalytics(emit, seq),
      _fetchExtras(emit, seq),
      _fetchClasses(emit, seq),
    ]);
  }

  // Lớp đang học từ hub Học tập; lỗi → ẩn mục, không chặn màn
  Future<void> _fetchClasses(Emitter<ParentHomeState> emit, int seq) async {
    final learning = _learning;
    if (learning == null) return;
    final ids = _scopeChildIds();
    if (ids.isEmpty) return;
    List<ParentHomeClass>? classes;
    try {
      final hubs = await learning.getAllLearningHubData();
      classes = [
        for (final id in ids)
          if (hubs[id] case final hub?)
            for (final c in hub.classes)
              ParentHomeClass(
                childId: id,
                childName: hub.childName,
                summary: c,
              ),
      ];
    } catch (_) {
      classes = null;
    }
    if (seq != _loadSeq) return;
    final current = state;
    if (current is! ParentHomeSuccess) return;
    emit(current.copyWith(classes: () => classes));
  }

  List<String> _scopeChildIds() {
    final current = state;
    if (current is! ParentHomeSuccess) return const [];
    final selected = _selectedChildId;
    if (selected != null) return [selected];
    return [for (final c in current.children) c.id];
  }

  // Vắng chưa xin phép + đơn chờ trả + chuyên cần tuần; nguồn lỗi → bỏ qua
  Future<void> _fetchExtras(Emitter<ParentHomeState> emit, int seq) async {
    if (_attendance == null && _payment == null) return;
    final ids = _scopeChildIds();
    if (ids.isEmpty) return;
    final now = _clock();
    final perChild = await Future.wait([
      for (final id in ids)
        Future.wait<Object?>([_absenceTodosOf(id, now), _ordersOf(id, now)]),
    ]);
    if (seq != _loadSeq) return;
    final current = state;
    if (current is! ParentHomeSuccess) return;
    final todos = <ParentHomeAbsenceTodo>[];
    final orders = <ParentChildOrder>[];
    ParentWeekAttendance? week;
    double? rate;
    List<ChildAttendanceRecord>? weekRecords;
    for (var i = 0; i < ids.length; i++) {
      final absence = perChild[i][0] as _AbsenceLoad?;
      if (absence != null) {
        todos.addAll(absence.todos);
        if (ids.length == 1) {
          week = absence.week;
          rate = absence.rate;
          weekRecords = absence.weekRecords;
        }
      }
      orders.addAll(perChild[i][1] as List<ParentChildOrder>? ?? const []);
    }
    emit(
      current.copyWith(
        absenceTodos: todos,
        pendingOrders: orders,
        weekAttendance: () => week,
        attendanceRate: () => rate,
        weekRecords: () => weekRecords,
      ),
    );
  }

  Future<_AbsenceLoad?> _absenceTodosOf(String childId, DateTime now) async {
    final attendance = _attendance;
    if (attendance == null) return null;
    final absence = _absence;
    final results = await Future.wait<Object?>([
      attendance.getAttendance(childId),
      if (absence != null)
        for (final status in const [
          AbsenceRequestStatus.pending,
          AbsenceRequestStatus.approved,
        ])
          absence.getRequests(childId, pageSize: 50, status: status),
    ]);
    final page = (results[0]! as ApiResult<ChildAttendancePage>).valueOrNull;
    if (page == null) return null;
    final weekRecords = _weekRecords(page.records, now);
    final week = _weekAttendance(weekRecords);
    final rate = _attendanceRate(page);
    // Không đọc được đơn → không nhắc, tránh báo sai
    final requestPages = [
      for (final r in results.skip(1))
        (r! as ApiResult<AbsenceRequestPage>).valueOrNull,
    ];
    if (absence == null || requestPages.any((p) => p == null)) {
      return (
        todos: const <ParentHomeAbsenceTodo>[],
        week: week,
        rate: rate,
        weekRecords: weekRecords,
      );
    }
    final requested = {
      for (final p in requestPages)
        for (final r in p!.items)
          if (r.classId != null && r.sessionDate != null)
            _dayKey(r.classId!, r.sessionDate!),
    };
    final today = DateTime(now.year, now.month, now.day);
    final from = today.subtract(absenceLookback);
    return (
      todos: [
        for (final r in page.records)
          if (r.status == ChildAttendanceStatus.absent &&
              r.classId != null &&
              r.date != null &&
              !r.date!.isBefore(from) &&
              !requested.contains(_dayKey(r.classId!, r.date!)))
            ParentHomeAbsenceTodo(childId: childId, record: r),
      ],
      week: week,
      rate: rate,
      weekRecords: weekRecords,
    );
  }

  static String _dayKey(String classId, DateTime d) =>
      '$classId|${d.year}-${d.month}-${d.day}';

  // Ưu tiên stats server; thiếu stats → tính từ record đã tải
  static double? _attendanceRate(ChildAttendancePage page) {
    if (page.stats.totalSessions > 0) return page.stats.attendanceRate;
    final known = page.records
        .where((r) => r.status != ChildAttendanceStatus.unknown)
        .toList();
    if (known.isEmpty) return null;
    final attended = known
        .where(
          (r) =>
              r.status == ChildAttendanceStatus.present ||
              r.status == ChildAttendanceStatus.late,
        )
        .length;
    return attended * 100 / known.length;
  }

  // Record đã điểm danh trong tuần (thứ Hai → hôm nay, giờ máy)
  static List<ChildAttendanceRecord> _weekRecords(
    List<ChildAttendanceRecord> records,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    return [
      for (final r in records)
        if (r.date != null &&
            !r.date!.isBefore(monday) &&
            !r.date!.isAfter(today) &&
            r.status != ChildAttendanceStatus.unknown)
          r,
    ];
  }

  static ParentWeekAttendance? _weekAttendance(
    List<ChildAttendanceRecord> inWeek,
  ) {
    final total = inWeek.length;
    if (total == 0) return null;
    final attended = inWeek
        .where(
          (r) =>
              r.status == ChildAttendanceStatus.present ||
              r.status == ChildAttendanceStatus.late,
        )
        .length;
    return (attended: attended, total: total);
  }

  Future<List<ParentChildOrder>?> _ordersOf(
    String childId,
    DateTime now,
  ) async {
    final payment = _payment;
    if (payment == null) return null;
    final result = await payment.getChildOrders(childId, limit: 20);
    return result.valueOrNull?.orders.where((o) => o.isPayable(now)).toList();
  }

  Future<void> _fetchAlerts(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final alerts = await _loadAlerts();
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            alerts: alerts,
            alertsStatus: HomeSectionStatus.success,
            alertsErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            alertsStatus: HomeSectionStatus.failure,
            alertsErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  // "Cả nhà": gộp cảnh báo từng con; chỉ báo lỗi khi mọi con đều lỗi
  Future<List<ParentAlertItem>> _loadAlerts() async {
    final current = state;
    final children = current is ParentHomeSuccess
        ? current.children
        : const <FamilyScopeChild>[];
    if (_selectedChildId != null || children.length < 2) {
      return _repository.getAlerts(
        childId: _selectedChildId ?? children.firstOrNull?.id,
      );
    }
    (Object, StackTrace)? firstError;
    var failures = 0;
    final lists = await Future.wait(
      children.map((c) async {
        try {
          return await _repository.getAlerts(childId: c.id);
        } catch (e, st) {
          firstError ??= (e, st);
          failures++;
          return const <ParentAlertItem>[];
        }
      }),
    );
    final error = firstError;
    if (error != null && failures == children.length) {
      Error.throwWithStackTrace(error.$1, error.$2);
    }
    return [
      for (var i = 0; i < children.length; i++)
        for (final a in lists[i])
          // Gắn childId để UI ghi tên con trước dòng
          a.childId != null
              ? a
              : ParentAlertItem(
                  tier: a.tier,
                  type: a.type,
                  childId: children[i].id,
                  targetId: a.targetId,
                  childName: a.childName,
                  subjectName: a.subjectName,
                  detail: a.detail,
                  metaText: a.metaText,
                  tagLabel: a.tagLabel,
                  timestamp: a.timestamp,
                  partialNotice: a.partialNotice,
                  overdueNotice: a.overdueNotice,
                ),
    ];
  }

  Future<void> _fetchSchedules(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final schedules = await _repository.getSchedules(
        childId: _selectedChildId,
      );
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            schedules: schedules,
            schedulesStatus: HomeSectionStatus.success,
            schedulesErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            schedulesStatus: HomeSectionStatus.failure,
            schedulesErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  Future<void> _fetchAnalytics(Emitter<ParentHomeState> emit, int seq) async {
    try {
      final analyticsList = await _repository.getAnalyticsList(
        childId: _selectedChildId,
      );
      final singleAnalytics = analyticsList.firstOrNull;
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            analytics: singleAnalytics,
            analyticsList: analyticsList,
            analyticsStatus: HomeSectionStatus.success,
            analyticsErrorMessage: null,
          ),
        );
      }
    } catch (e) {
      // Response của con/phiên cũ → bỏ
      if (seq != _loadSeq) return;
      final current = state;
      if (current is ParentHomeSuccess) {
        emit(
          current.copyWith(
            analyticsStatus: HomeSectionStatus.failure,
            analyticsErrorMessage: _formatErrorMessage(e),
          ),
        );
      }
    }
  }

  // Map lỗi sang loại, câu hiển thị do UI dịch qua l10n
  ParentLoadError _formatErrorMessage(Object error) =>
      ParentLoadError.from(error);
}

typedef _AbsenceLoad = ({
  List<ParentHomeAbsenceTodo> todos,
  ParentWeekAttendance? week,
  double? rate,
  List<ChildAttendanceRecord> weekRecords,
});
