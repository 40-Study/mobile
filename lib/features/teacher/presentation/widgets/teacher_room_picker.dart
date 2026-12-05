import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/l10n/app_localizations.dart';

/// Đọc phòng trong scope hiện tại; lỗi tải không làm mất phòng đang gán.
class TeacherRoomPicker extends StatefulWidget {
  const TeacherRoomPicker({
    super.key,
    required this.api,
    required this.organizationId,
    required this.roomId,
    required this.onChanged,
    this.enabled = true,
    this.inherit = false,
  });
  final TeacherApi api;
  final String organizationId;
  final String? roomId;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final bool inherit;
  @override
  State<TeacherRoomPicker> createState() => _TeacherRoomPickerState();
}

class _TeacherRoomPickerState extends State<TeacherRoomPicker> {
  late Future<List<TeacherRoom>> _rooms;
  @override
  void initState() {
    super.initState();
    _rooms = teacherRooms(widget.api, widget.organizationId);
  }

  @override
  void didUpdateWidget(TeacherRoomPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.organizationId != widget.organizationId ||
        oldWidget.api != widget.api) {
      _rooms = teacherRooms(widget.api, widget.organizationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return FutureBuilder<List<TeacherRoom>>(
      future: _rooms,
      builder: (context, snapshot) {
        final rooms = snapshot.data;
        if (snapshot.hasError) {
          return Row(
            children: [
              Expanded(child: Text(t.teacherRoomLoadFailed)),
              TextButton(
                onPressed: widget.enabled
                    ? () => setState(() {
                        _rooms = teacherRooms(
                          widget.api,
                          widget.organizationId,
                        );
                      })
                    : null,
                child: Text(t.retry),
              ),
            ],
          );
        }
        if (rooms == null) return const LinearProgressIndicator();
        final current = widget.roomId;
        final available = rooms.any((r) => r.id == current);
        return DropdownButtonFormField<String>(
          key: ValueKey(
            'teacher_room_${widget.organizationId}_${current ?? "none"}',
          ),
          initialValue: current ?? '',
          isExpanded: true,
          decoration: InputDecoration(labelText: t.teacherSchedRoom),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(
                widget.inherit ? t.teacherRoomInherited : t.teacherRoomNone,
              ),
            ),
            if (current != null && !available)
              DropdownMenuItem(
                value: current,
                enabled: false,
                child: Text(t.teacherRoomUnavailable),
              ),
            for (final r in rooms)
              DropdownMenuItem(
                value: r.id,
                child: Text(r.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: widget.enabled
              ? (id) => widget.onChanged(id == null || id.isEmpty ? null : id)
              : null,
        );
      },
    );
  }
}

/// Hiển thị phòng riêng hoặc phòng kế thừa của lớp, kể cả phòng đã ngừng dùng.
class TeacherRoomLabel extends StatefulWidget {
  const TeacherRoomLabel({
    super.key,
    required this.api,
    required this.organizationId,
    required this.roomId,
  });
  final TeacherApi api;
  final String organizationId;
  final String roomId;
  @override
  State<TeacherRoomLabel> createState() => _TeacherRoomLabelState();
}

class _TeacherRoomLabelState extends State<TeacherRoomLabel> {
  late Future<dynamic> _future;
  void _load() {
    _future = widget.api.get(
      '/organizations/'
      '${Uri.encodeComponent(widget.organizationId)}/rooms/'
      '${Uri.encodeComponent(widget.roomId)}',
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(TeacherRoomLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.roomId != widget.roomId ||
        oldWidget.organizationId != widget.organizationId)
      _load();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
    future: _future,
    builder: (context, snapshot) {
      final t = AppLocalizations.of(context)!;
      final room = teacherMap(snapshot.data);
      // Không hiển thị dữ liệu nếu server trả sai scope.
      final valid = room['organization_id'] == widget.organizationId;
      final label = valid
          ? [
              if ('${room['branch_name'] ?? ''}'.isNotEmpty)
                '${room['branch_name']}',
              '${room['name'] ?? ''}',
            ].join(' · ')
          : t.teacherRoomUnavailable;
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.meeting_room_outlined),
        title: Text(t.teacherSchedRoom),
        subtitle: Text(
          snapshot.connectionState == ConnectionState.done ? label : '…',
        ),
      );
    },
  );
}
