import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/report/teacher_report_data.dart';
import 'package:study/features/teacher/presentation/report/teacher_report_list_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

class TeacherReportScreen extends StatefulWidget {
  const TeacherReportScreen({
    super.key,
    this.initialMonth,
    this.monthRequestRevision = 0,
    this.refreshRevision = 0,
    required this.api,
    required this.organizationId,
    required this.workplaceLabel,
  });

  final DateTime? initialMonth;
  final int monthRequestRevision;
  final int refreshRevision;
  final TeacherApi api;
  final String? organizationId;
  final String workplaceLabel;

  @override
  State<TeacherReportScreen> createState() => _TeacherReportScreenState();
}

class _TeacherReportScreenState extends State<TeacherReportScreen>
    with AutomaticKeepAliveClientMixin {
  late DateTime _month;
  late Future<TeacherReportData> _future;
  String? _classId;
  String? _className;

  @override
  bool get wantKeepAlive => true;

  DateTime get _currentMonth => _monthStart(DateTime.now());

  DateTime _monthStart(DateTime date) => DateTime(date.year, date.month);

  @override
  void initState() {
    super.initState();
    _month = _monthStart(widget.initialMonth ?? DateTime.now());
    _future = _load();
  }

  @override
  void didUpdateWidget(TeacherReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final scopeChanged =
        oldWidget.organizationId != widget.organizationId ||
        oldWidget.api != widget.api;
    final requested =
        oldWidget.monthRequestRevision != widget.monthRequestRevision;
    final refreshed = oldWidget.refreshRevision != widget.refreshRevision;
    if (scopeChanged) {
      _month = _currentMonth;
      _classId = _className = null;
    } else if (requested) {
      _month = _monthStart(widget.initialMonth ?? DateTime.now());
    }
    if (scopeChanged || requested || refreshed) _future = _load();
  }

  Future<TeacherReportData> _load() =>
      TeacherReportData.load(widget.api, widget.organizationId, _month);

  void _selectMonth(DateTime month) {
    final next = _monthStart(month);
    if (next == _month || next.year < 1 || next.year > 9999) return;
    setState(() {
      _month = next;
      _future = _load();
    });
  }

  void _reload() => setState(() {
    _future = _load();
  });

  Future<void> _refresh() async {
    _reload();
    try {
      await _future;
    } catch (_) {
      // The report body displays the error and retry action.
    }
  }

  Future<void> _pickMonth() async {
    final month = await showDialog<DateTime>(
      context: context,
      builder: (_) => _ReportMonthPicker(initialMonth: _month),
    );
    if (mounted && month != null) _selectMonth(month);
  }

  void _clearClass() => setState(() => _classId = _className = null);

  String _classLabel(TeacherReportData? data) =>
      data?.classes.where((row) => row.id == _classId).firstOrNull?.name ??
      _className ??
      'Tất cả lớp';

  Future<void> _filter(TeacherReportData data) async {
    final scope = widget.organizationId;
    final selection = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(title: Text('Lọc theo lớp')),
            ListTile(
              title: const Text('Tất cả lớp'),
              selected: _classId == null,
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final row in data.classes)
              ListTile(
                title: Text(row.name),
                selected: _classId == row.id,
                onTap: () => Navigator.pop(context, row.id),
              ),
          ],
        ),
      ),
    );
    if (!mounted || selection == null || scope != widget.organizationId) return;
    if (selection.isEmpty) {
      _clearClass();
    } else {
      setState(() {
        _classId = selection;
        _className = data.classes.firstWhere((row) => row.id == selection).name;
      });
    }
  }

  void _openGroup(TeacherReportData data, TeacherReportStatus? status) {
    final month = _month;
    final api = widget.api;
    final organizationId = widget.organizationId;
    teacherPush<void>(
      context,
      TeacherReportListScreen(
        api: api,
        month: month,
        title: status?.label ?? 'Tất cả buổi đã hoàn tất',
        data: data,
        classId: _classId,
        classLabel: _classLabel(data),
        workplaceLabel: widget.workplaceLabel,
        status: status,
        reload: () async {
          final previous = _future;
          final next = await TeacherReportData.load(api, organizationId, month);
          if (mounted &&
              widget.api == api &&
              widget.organizationId == organizationId &&
              _month == month &&
              _future == previous) {
            setState(() {
              _future = Future.value(next);
            });
          }
          return next;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final before = DateTime(_month.year, _month.month - 1);
    final after = DateTime(_month.year, _month.month + 1);
    return FutureBuilder<TeacherReportData>(
      key: ValueKey((widget.api, widget.organizationId, _month)),
      future: _future,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final data = snapshot.data;
        var drag = 0.0;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (_) => drag = 0,
          onHorizontalDragUpdate: (details) => drag += details.delta.dx,
          onHorizontalDragEnd: (details) {
            final movement = drag.abs() >= 35
                ? drag
                : details.primaryVelocity ?? 0;
            if (drag.abs() < 35 && movement.abs() < 100) return;
            if (movement < 0 && after.year <= 9999) _selectMonth(after);
            if (movement > 0 && before.year >= 1) _selectMonth(before);
          },
          child: Column(
            children: [
              Padding(
                padding: AppSpacing.paddingHorizontalLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: before.year < 1
                              ? null
                              : () => _selectMonth(before),
                          tooltip: 'Tháng trước',
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            onPressed: _pickMonth,
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text(
                              teacherReportMonthLabel(_month),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: after.year > 9999
                              ? null
                              : () => _selectMonth(after),
                          tooltip: 'Tháng sau',
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: data == null ? null : () => _filter(data),
                          icon: const Icon(Icons.filter_list),
                          label: Text(
                            _classLabel(data),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_classId != null)
                          TextButton(
                            onPressed: _clearClass,
                            child: const Text('Xóa bộ lọc'),
                          ),
                        if (_month != _currentMonth)
                          TextButton(
                            onPressed: () => _selectMonth(_currentMonth),
                            child: const Text('Về tháng hiện tại'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 2,
                child: loading && data != null
                    ? const LinearProgressIndicator()
                    : null,
              ),
              Expanded(
                child: data != null
                    ? _reportBody(data)
                    : loading
                    ? const Center(child: CircularProgressIndicator())
                    : TeacherErrorView(
                        error:
                            snapshot.error ??
                            StateError('Chưa tải được báo cáo'),
                        onRetry: _reload,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _reportBody(TeacherReportData data) {
    final rows = data.group(_classId, null);
    final totalMinutes = teacherReportTotalMinutes(rows);
    final plannedMinutes = data.plannedMinutes(_classId);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.paddingLg,
        children: [
          Card(
            margin: EdgeInsets.zero,
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.borderLg,
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Giờ dạy trong tháng',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  AppSpacing.vGap12,
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final count = _metric(
                        context,
                        'Giờ dạy dự kiến',
                        teacherReportDuration(plannedMinutes),
                      );
                      final duration = _metric(
                        context,
                        'Giờ đã hoàn tất',
                        teacherReportDuration(rows.isEmpty ? 0 : totalMinutes),
                      );
                      if (constraints.maxWidth < 260 ||
                          MediaQuery.textScalerOf(context).scale(14) > 20) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [count, AppSpacing.vGap8, duration],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: count),
                          AppSpacing.hGap12,
                          Expanded(child: duration),
                        ],
                      );
                    },
                  ),
                  AppSpacing.vGap8,
                  if (totalMinutes != null &&
                      rows.any((row) => row.minutes == null))
                    Text(
                      'Tổng chỉ gồm các buổi có thời lượng.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  if (rows.isNotEmpty &&
                      rows.every(
                        (row) =>
                            row.confirmation == TeacherReportStatus.unknown,
                      ))
                    Text(
                      'Chưa có thông tin xác nhận giờ.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () => _openGroup(data, null),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Xem chi tiết'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ReportMonthPicker extends StatefulWidget {
  const _ReportMonthPicker({required this.initialMonth});
  final DateTime initialMonth;

  @override
  State<_ReportMonthPicker> createState() => _ReportMonthPickerState();
}

class _ReportMonthPickerState extends State<_ReportMonthPicker> {
  late int _year = widget.initialMonth.year;
  late final _years = FixedExtentScrollController(initialItem: _year - 1);
  late int _month = widget.initialMonth.month;

  @override
  void dispose() {
    _years.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Chọn tháng báo cáo'),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Năm'),
        SizedBox(
          height: 126,
          child: CupertinoPicker.builder(
            scrollController: _years,
            itemExtent: 42,
            childCount: 9999,
            onSelectedItemChanged: (index) => _year = index + 1,
            itemBuilder: (_, index) => Center(child: Text('${index + 1}')),
          ),
        ),
        AppSpacing.vGap12,
        DropdownButtonFormField<int>(
          initialValue: _month,
          decoration: const InputDecoration(labelText: 'Tháng'),
          items: [
            for (var i = 1; i <= 12; i++)
              DropdownMenuItem(value: i, child: Text('Tháng $i')),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _month = value);
          },
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, DateTime(_year, _month)),
        child: const Text('Xem báo cáo'),
      ),
    ],
  );
}
