import 'package:flutter/material.dart';
import 'package:study/utils/string_resources.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_session_phase.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/theme/theme.dart';

class TeacherClassSessionsPanel extends StatefulWidget {
  const TeacherClassSessionsPanel({
    super.key,
    required this.detail,
    required this.load,
    required this.onCreate,
    required this.onOpen,
    this.refreshToken,
  });
  final TeacherClassData detail;
  final Future<List<Map<String, dynamic>>> Function() load;
  final VoidCallback onCreate;
  final ValueChanged<Map<String, dynamic>> onOpen;
  final Object? refreshToken;
  @override
  State<TeacherClassSessionsPanel> createState() =>
      _TeacherClassSessionsPanelState();
}

class _TeacherClassSessionsPanelState extends State<TeacherClassSessionsPanel> {
  String? _status;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (widget.detail.canManage)
        Padding(
          padding: AppSpacing.paddingHorizontalLg,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: widget.onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Tạo buổi lẻ'),
            ),
          ),
        ),
      Expanded(
        child: TeacherAsyncView<List<Map<String, dynamic>>>(
          load: widget.load,
          refreshToken: widget.refreshToken,
          builder: (context, sessions) {
            if (sessions.isEmpty && _status == null) {
              return const Padding(
                padding: AppSpacing.paddingLg,
                child: TeacherClassPanel(
                  TeacherClassEmpty(
                    Icons.event_outlined,
                    'Chưa có buổi cụ thể.',
                  ),
                ),
              );
            }
            final now = DateTime.now();
            final upcoming = <Map<String, dynamic>>[];
            final history = <Map<String, dynamic>>[];
            for (final session in sessions) {
              if (_status != null && _phase(session, now).name != _status) {
                continue;
              }
              (_isUpcoming(session, now) ? upcoming : history).add(session);
            }
            upcoming.sort((a, b) => _sortKey(a).compareTo(_sortKey(b)));
            history.sort((a, b) => _sortKey(b).compareTo(_sortKey(a)));
            final items = <Object>[
              if (upcoming.isNotEmpty) ...['Sắp tới và đang dạy', ...upcoming],
              if (history.isNotEmpty) ...['Đã qua và đã hủy', ...history],
            ];
            return ListView.separated(
              key: PageStorageKey('class-sessions-${widget.detail.id}'),
              padding: AppSpacing.paddingLg,
              itemCount: items.isEmpty ? 2 : items.length + 1,
              separatorBuilder: (_, _) => AppSpacing.vGap12,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return DropdownButtonFormField<String>(
                    initialValue: _status ?? '',
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Trạng thái buổi học',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Tất cả trạng thái'),
                      ),
                      for (final phase in const [
                        TeacherSessionPhase.upcoming,
                        TeacherSessionPhase.soon,
                        TeacherSessionPhase.live,
                        TeacherSessionPhase.done,
                        TeacherSessionPhase.cancelled,
                      ])
                        DropdownMenuItem(
                          value: phase.name,
                          child: Text(phase.label),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _status = value == '' ? null : value),
                  );
                }
                if (items.isEmpty)
                  return const Text('Không có buổi ở trạng thái này.');
                final item = items[index - 1];
                if (item is String) {
                  return Text(
                    item,
                    style: Theme.of(context).textTheme.titleSmall,
                  );
                }
                final session = item as Map<String, dynamic>;
                final phase = _phase(session, now);
                final topic = '${session['topic'] ?? ''}'.trim();
                final date = teacherClassDate(session['date']);
                final start = teacherTime(session['start_time']);
                final end = teacherTime(session['end_time']);
                return TeacherClassPanel(
                  ListTile(
                    contentPadding: AppSpacing.paddingHorizontalLg,
                    title: Text(
                      topic.isEmpty
                          ? context.l10n.teacherClassSessionFallback
                          : topic,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$date · $start–$end'),
                          AppSpacing.vGap4,
                          TeacherClassStatus(
                            phase.label,
                            muted:
                                phase == TeacherSessionPhase.cancelled ||
                                phase == TeacherSessionPhase.done,
                          ),
                        ],
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => widget.onOpen(session),
                  ),
                  padding: EdgeInsets.zero,
                );
              },
            );
          },
        ),
      ),
    ],
  );

  TeacherSessionPhase _phase(Map<String, dynamic> session, DateTime now) =>
      teacherSessionPhase(
        status: session['status'],
        date: session['date'],
        startTime: session['start_time'],
        endTime: session['end_time'],
        now: now,
      );

  bool _isUpcoming(Map<String, dynamic> session, DateTime now) => !const [
    TeacherSessionPhase.done,
    TeacherSessionPhase.cancelled,
  ].contains(_phase(session, now));

  String _sortKey(Map<String, dynamic> session) =>
      '${session['date']} ${teacherTime(session['start_time'])}';
}
