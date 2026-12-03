import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/presentation/widgets/parent_summary_block.dart';
import 'package:study/features/parent/presentation/widgets/parent_tab_hero.dart';
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Mở màn chuyên cần của [childId] (đổi thanh chọn con sang con này).
Future<void> openChildAttendance(
  BuildContext context,
  String childId, {
  String? childName,
}) => Navigator.of(context).push<void>(
  parentScopedRoute<void>(
    context,
    (_) => ChildAttendanceScreen(childId: childId),
  ),
);

/// Chuyên cần của con: số liệu inline + dải ô theo lớp (mỗi ô một buổi).
class ChildAttendanceScreen extends StatelessWidget {
  const ChildAttendanceScreen({
    super.key,
    this.childId,
    this.childName,
    this.repository,
    this.absenceRepository,
  });

  /// null = con đang chọn ở [ParentChildBar].
  final String? childId;

  /// Giữ cho chỗ gọi cũ; tên con hiện ở thanh chọn con.
  final String? childName;

  /// Inject cho test; mặc định lấy từ DI.
  final ChildAttendanceRepository? repository;
  final ChildAbsenceRepository? absenceRepository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final absenceRepo =
        absenceRepository ??
        (diContainer.isRegistered<ChildAbsenceRepository>()
            ? diContainer<ChildAbsenceRepository>()
            : null);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentDrawerAttendance),
        bottom: const ParentChildBar(),
      ),
      body: ParentSingleChildBuilder(
        childId: childId,
        builder: (context, id) => BlocProvider(
          // Đổi con → tạo cubit mới, tải lại
          key: ValueKey(id),
          create: (_) => ChildAttendanceCubit(
            repository ?? diContainer<ChildAttendanceRepository>(),
            childId: id,
            absenceRepository: absenceRepo,
          )..load(),
          child: _AttendanceView(childId: id, absenceRepository: absenceRepo),
        ),
      ),
    );
  }
}

class _AttendanceView extends StatefulWidget {
  const _AttendanceView({required this.childId, this.absenceRepository});

  final String childId;
  final ChildAbsenceRepository? absenceRepository;

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  String? _selectedId;
  // Chặn bấm 2 lần push 2 màn
  bool _opening = false;

  Future<void> _guard(Future<void> Function() action) async {
    if (_opening) return;
    _opening = true;
    try {
      await action();
    } finally {
      _opening = false;
    }
  }

  Future<void> _openForm() => _guard(
    () => openChildAbsenceForm(
      context,
      childId: widget.childId,
      repository: widget.absenceRepository,
    ),
  );

  // Xin phép bổ sung: điền sẵn buổi theo lớp + ngày của ô vắng
  Future<void> _openFormFor(ChildAttendanceRecord record) => _guard(
    () => openChildAbsenceForm(
      context,
      childId: widget.childId,
      repository: widget.absenceRepository,
      initialClassId: record.classId,
      initialDate: record.date,
    ),
  );

  Future<void> _openRequests() => _guard(
    () => Navigator.of(context).push<void>(
      parentScopedRoute<void>(
        context,
        (_) => ChildAbsenceScreen(
          childId: widget.childId,
          repository: widget.absenceRepository,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<ChildAttendanceCubit, ChildAttendanceState>(
            builder: (context, state) {
              final cubit = context.read<ChildAttendanceCubit>();
              return RefreshIndicator(
                onRefresh: cubit.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  children: _children(context, state, cubit),
                ),
              );
            },
          ),
        ),
        if (widget.absenceRepository != null)
          ChildRecordsFooter(
            child: ChildAbsenceCreateButton(onPressed: _openForm),
          ),
      ],
    );
  }

  List<Widget> _children(
    BuildContext context,
    ChildAttendanceState state,
    ChildAttendanceCubit cubit,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (state.isLoading && state.records.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final failure = state.failure;
    if (state.status == ChildAttendanceLoadStatus.failure &&
        failure != null &&
        state.records.isEmpty) {
      return [
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.load,
        ),
      ];
    }
    final groups = _groupByClass(state.records);
    final count = state.requestCount;
    return [
      if (failure != null && !state.failedOnLoadMore) ...[
        AppSpacing.vGap8,
        ChildRecordsStaleBanner(onRetry: cubit.load),
      ],
      _Summary(childId: widget.childId, stats: state.stats),
      if (state.records.isEmpty)
        ChildRecordsEmpty(
          message: l10n.parentP2AttendanceEmpty,
          icon: Icons.event_available_outlined,
        )
      else ...[
        const _Legend(),
        for (final group in groups)
          _ClassStrip(
            name: group.name ?? l10n.parentP2UnknownClass,
            records: group.records,
            selectedId: _selectedId,
            onSelect: (id) =>
                setState(() => _selectedId = _selectedId == id ? null : id),
            onRequestLate: widget.absenceRepository == null
                ? null
                : _openFormFor,
          ),
      ],
      if (failure != null && state.failedOnLoadMore)
        ChildRecordsError(
          message: childRecordsFailureText(l10n, failure),
          onRetry: cubit.loadMore,
        )
      else if (state.hasMore)
        Center(
          child: TextButton(
            onPressed: state.loadingMore ? null : cubit.loadMore,
            child: state.loadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.parentP2LoadMore),
          ),
        ),
      if (widget.absenceRepository != null)
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 18),
          child: Center(
            child: TextButton(
              key: const Key('attendance_sent_requests'),
              onPressed: _openRequests,
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 44),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: Text(
                count == null
                    ? l10n.parentAttendanceSentRequestsPlain
                    : l10n.parentAttendanceSentRequests(count),
              ),
            ),
          ),
        ),
    ];
  }
}

typedef _ClassGroup = ({String? name, List<ChildAttendanceRecord> records});

// Nhóm theo lớp, giữ thứ tự xuất hiện; trong lớp xếp buổi cũ → mới
List<_ClassGroup> _groupByClass(List<ChildAttendanceRecord> records) {
  final map = <String, List<ChildAttendanceRecord>>{};
  final names = <String, String?>{};
  for (final r in records) {
    final key = r.classId ?? r.className ?? '';
    map.putIfAbsent(key, () => []).add(r);
    names[key] ??= r.className;
  }
  int byDate(ChildAttendanceRecord a, ChildAttendanceRecord b) {
    final c = (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0));
    return c != 0 ? c : a.sessionNumber.compareTo(b.sessionNumber);
  }

  return [
    for (final e in map.entries)
      (name: names[e.key], records: [...e.value]..sort(byDate)),
  ];
}

// Vắng chưa phép + muộn = cam; đỏ chỉ cho quá hạn/lỗi
ChildRecordsTone _tone(ChildAttendanceStatus status) => switch (status) {
  ChildAttendanceStatus.present => ChildRecordsTone.success,
  ChildAttendanceStatus.excused => ChildRecordsTone.info,
  ChildAttendanceStatus.late => ChildRecordsTone.warning,
  ChildAttendanceStatus.absent => ChildRecordsTone.warning,
  ChildAttendanceStatus.unknown => ChildRecordsTone.neutral,
};

String _statusLabel(AppLocalizations l10n, ChildAttendanceRecord r) =>
    switch (r.status) {
      ChildAttendanceStatus.present => l10n.parentP2AttendancePresent,
      ChildAttendanceStatus.excused => l10n.parentP2AttendanceExcused,
      ChildAttendanceStatus.late =>
        r.lateMinutes > 0
            ? l10n.parentP2AttendanceLateMinutes(r.lateMinutes)
            : l10n.parentP2AttendanceLate,
      ChildAttendanceStatus.absent => l10n.parentP2AttendanceAbsent,
      ChildAttendanceStatus.unknown => l10n.parentP2AttendanceUnknown,
    };

// Có mặt + trễ, khớp cách backend tính attendance_rate
bool _attended(ChildAttendanceRecord r) =>
    r.status == ChildAttendanceStatus.present ||
    r.status == ChildAttendanceStatus.late;

/// Biểu tượng trạng thái (✓ / P / ⏱ / ✕) 14dp, màu theo tông: không chỉ
/// dựa vào màu (người mù màu).
class _StatusGlyph extends StatelessWidget {
  const _StatusGlyph({required this.status});

  final ChildAttendanceStatus status;

  static const double size = 14;

  @override
  Widget build(BuildContext context) {
    final color = childRecordsToneColor(context, _tone(status));
    final icon = switch (status) {
      ChildAttendanceStatus.present => Icons.check_rounded,
      ChildAttendanceStatus.late => Icons.schedule_rounded,
      ChildAttendanceStatus.absent => Icons.close_rounded,
      ChildAttendanceStatus.unknown => Icons.remove_rounded,
      ChildAttendanceStatus.excused => null,
    };
    if (icon != null) {
      return Icon(icon, size: size + 1, color: color, weight: 900);
    }
    return Text(
      'P',
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w900,
        height: 1.1,
        color: color,
      ),
    );
  }
}

/// Khối tóm tắt (v7): tên con + "x/n buổi có mặt"; 3 số Chuyên cần % ·
/// Số buổi · Vắng chưa phép (cam khi > 0). Chưa có số → "—".
class _Summary extends StatelessWidget {
  const _Summary({required this.childId, required this.stats});

  final String childId;
  final ChildAttendanceStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = stats;
    final hasData = s != null && s.totalSessions > 0;
    final name = context
        .read<ParentChildScopeCubit?>()
        ?.state
        .childById(childId)
        ?.name
        .trim();
    return ParentSummaryBlock(
      title: name == null || name.isEmpty ? l10n.parentDrawerAttendance : name,
      subtitle: hasData
          ? l10n.parentAttendanceSummarySub(
              s.presentCount + s.lateCount,
              s.totalSessions,
            )
          : l10n.parentP2NoData,
      stats: [
        ParentSummaryStat(
          value: hasData ? '${s.attendanceRate.round()}%' : null,
          label: l10n.parentDrawerAttendance,
        ),
        ParentSummaryStat(
          value: hasData ? '${s.totalSessions}' : null,
          label: l10n.parentAttendanceStatSessions,
        ),
        ParentSummaryStat(
          value: hasData ? '${s.absentCount}' : null,
          label: l10n.parentScheduleStatUnexcused,
          tone: hasData && s.absentCount > 0
              ? ParentTone.warning
              : ParentTone.neutral,
        ),
      ],
    );
  }
}

/// Chú thích (leg) dùng cùng biểu tượng với ô.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final items = [
      (l10n.parentP2AttendancePresent, ChildAttendanceStatus.present),
      (l10n.parentP2AttendanceExcused, ChildAttendanceStatus.excused),
      (l10n.parentP2AttendanceLate, ChildAttendanceStatus.late),
      (l10n.parentP2AttendanceAbsent, ChildAttendanceStatus.absent),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        10,
        kParentSectionHPadding,
        0,
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 4,
        children: [
          for (final (label, status) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusGlyph(status: status),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: tt.bodySmall?.copyWith(
                    fontSize: 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Một lớp (cls4): tên + x/n buổi, lưới 6 cột; chạm ô hiện chi tiết dưới.
class _ClassStrip extends StatelessWidget {
  const _ClassStrip({
    required this.name,
    required this.records,
    required this.selectedId,
    required this.onSelect,
    required this.onRequestLate,
  });

  final String name;
  final List<ChildAttendanceRecord> records;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<ChildAttendanceRecord>? onRequestLate;

  static const int _columns = 6;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ok = records.where(_attended).length;
    final selected = records.where((r) => r.id == selectedId).firstOrNull;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kParentSectionHPadding,
          vertical: 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: tt.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Chữ lớn x2 → co lại thay vì tràn
                Flexible(
                  child: Text(
                    '$ok/${records.length} ${l10n.parentAttendanceSessionsUnit}',
                    textAlign: TextAlign.end,
                    style: tt.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, box) {
                final cell = (box.maxWidth - _gap * (_columns - 1)) / _columns;
                return Wrap(
                  spacing: _gap,
                  runSpacing: _gap,
                  children: [
                    for (final r in records)
                      SizedBox(
                        width: cell,
                        child: _Cell(
                          record: r,
                          selected: r.id == selectedId,
                          onTap: () => onSelect(r.id),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (selected != null)
              _CellDetail(
                record: selected,
                onRequestLate:
                    selected.status == ChildAttendanceStatus.absent &&
                        onRequestLate != null
                    ? () => onRequestLate!(selected)
                    : null,
                l10n: l10n,
              ),
          ],
        ),
      ),
    );
  }
}

/// Ô buổi: radius 10, padding 5/0/4, nền surfaceContainerHigh; biểu tượng
/// + ngày dd/MM 10.5/800. Ô chọn viền 2 primary.
class _Cell extends StatelessWidget {
  const _Cell({
    required this.record,
    required this.selected,
    required this.onTap,
  });

  final ChildAttendanceRecord record;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final date = record.date;
    final radius = BorderRadius.circular(10);
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.parentAttendanceCellLabel(
        _statusLabel(l10n, record),
        date == null ? '' : formatChildShortDay(date),
      ),
      excludeSemantics: true,
      child: Material(
        color: cs.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(color: cs.primary, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          key: Key('attendance_cell_${record.id}'),
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 16,
                  child: Center(child: _StatusGlyph(status: record.status)),
                ),
                Text(
                  date == null ? '–' : formatChildShortDay(date),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: tt.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Chi tiết ô đang chọn (pop4): "Vắng · 25/11" đậm, dòng phụ riêng, link
/// xin phép bổ sung; viền trái 2dp theo tông.
class _CellDetail extends StatelessWidget {
  const _CellDetail({
    required this.record,
    required this.onRequestLate,
    required this.l10n,
  });

  final ChildAttendanceRecord record;
  final VoidCallback? onRequestLate;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final date = record.date;
    final head = [
      _statusLabel(l10n, record),
      if (date != null) formatChildShortDay(date),
    ].join(' · ');
    final checkIn = record.checkInTime;
    final subs = [
      if (record.status == ChildAttendanceStatus.absent)
        l10n.parentAttendanceNotExcused
      else if (checkIn != null)
        l10n.parentP2AttendanceCheckIn(checkIn),
      if (record.sessionNumber > 0)
        l10n.parentP2SessionNumber(record.sessionNumber),
    ];
    final muted = tt.bodySmall?.copyWith(
      fontSize: 11.5,
      color: cs.onSurfaceVariant,
    );
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsetsDirectional.only(start: 10),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: childRecordsToneDotColor(context, _tone(record.status)),
            width: 2,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            head,
            style: tt.bodySmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          for (final line in subs) Text(line, style: muted),
          if (onRequestLate != null)
            TextButton.icon(
              key: const Key('attendance_request_late'),
              onPressed: onRequestLate,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: AlignmentDirectional.centerStart,
                textStyle: tt.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right_rounded, size: 16),
              label: Text(l10n.parentAttendanceRequestLate),
            ),
        ],
      ),
    );
  }
}
