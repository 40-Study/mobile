import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/attendance/child_attendance_cubit.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/absence/child_absence_screen.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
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
      _InlineStats(stats: state.stats),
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
        Center(
          child: TextButton(
            key: const Key('attendance_sent_requests'),
            onPressed: _openRequests,
            child: Text(
              count == null
                  ? l10n.parentAttendanceSentRequestsPlain
                  : l10n.parentAttendanceSentRequests(count),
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

ChildRecordsTone _tone(ChildAttendanceStatus status) => switch (status) {
  ChildAttendanceStatus.present => ChildRecordsTone.success,
  ChildAttendanceStatus.excused => ChildRecordsTone.info,
  ChildAttendanceStatus.late => ChildRecordsTone.warning,
  ChildAttendanceStatus.absent => ChildRecordsTone.danger,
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

/// "17/20 buổi   92% chuyên cần" — số đậm, chữ thường, không khung.
class _InlineStats extends StatelessWidget {
  const _InlineStats({required this.stats});

  final ChildAttendanceStats? stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final s = stats;
    final hasData = s != null && s.totalSessions > 0;
    final bold = tt.titleMedium?.copyWith(fontWeight: FontWeight.w800);
    final muted = tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant);
    Widget pair(String value, String unit) => Text.rich(
      TextSpan(
        children: [
          TextSpan(text: value, style: bold),
          TextSpan(text: ' $unit', style: muted),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: hasData
          ? Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.xs,
              children: [
                pair(
                  '${s.presentCount + s.lateCount}/${s.totalSessions}',
                  l10n.parentAttendanceSessionsUnit,
                ),
                pair(
                  '${s.attendanceRate.round()}%',
                  l10n.parentAttendanceRateUnit,
                ),
              ],
            )
          : Text(l10n.parentP2NoData, style: muted),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final items = [
      (l10n.parentP2AttendancePresent, ChildRecordsTone.success),
      (l10n.parentP2AttendanceExcused, ChildRecordsTone.info),
      (l10n.parentP2AttendanceLate, ChildRecordsTone.warning),
      (l10n.parentP2AttendanceAbsent, ChildRecordsTone.danger),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.xs,
        children: [
          for (final (label, tone) in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChildRecordsDot(color: childRecordsToneColor(context, tone)),
                AppSpacing.hGap4,
                Text(
                  label,
                  style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Một lớp: tên + x/n, dải ô buổi; chạm ô hiện chi tiết ngay dưới.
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

  static const double _cell = 22;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ok = records.where(_attended).length;
    final selected = records.where((r) => r.id == selectedId).firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '$ok/${records.length}',
                style: tt.titleSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
          AppSpacing.vGap8,
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final r in records)
                _Cell(
                  record: r,
                  size: _cell,
                  selected: r.id == selectedId,
                  onTap: () => onSelect(r.id),
                ),
            ],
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
          AppSpacing.vGap8,
          Divider(height: 1, color: cs.outlineVariant),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.record,
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final ChildAttendanceRecord record;
  final double size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final color = childRecordsToneColor(context, _tone(record.status));
    final date = record.date;
    return Semantics(
      button: true,
      selected: selected,
      label: l10n.parentAttendanceCellLabel(
        _statusLabel(l10n, record),
        date == null ? '' : formatChildShortDay(date),
      ),
      child: InkResponse(
        key: Key('attendance_cell_${record.id}'),
        onTap: onTap,
        radius: size,
        // Vùng chạm 44dp, ô vẽ nhỏ hơn
        child: SizedBox.square(
          dimension: size + AppSpacing.sm,
          child: Center(
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: selected
                    ? Border.all(color: cs.onSurface, width: 2)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chi tiết ô đang chọn: "Vắng · 25/11", trạng thái xin phép, link bổ sung.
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
      if (record.sessionNumber > 0)
        l10n.parentP2SessionNumber(record.sessionNumber),
    ].join(' · ');
    final checkIn = record.checkInTime;
    final sub = record.status == ChildAttendanceStatus.absent
        ? l10n.parentAttendanceNotExcused
        : checkIn == null
        ? null
        : l10n.parentP2AttendanceCheckIn(checkIn);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs + 2),
            child: ChildRecordsDot(
              color: childRecordsToneColor(context, _tone(record.status)),
            ),
          ),
          AppSpacing.hGap8,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(head, style: tt.titleSmall),
                if (sub != null)
                  Text(
                    sub,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                if (onRequestLate != null)
                  TextButton.icon(
                    key: const Key('attendance_request_late'),
                    onPressed: onRequestLate,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: Text(l10n.parentAttendanceRequestLate),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
