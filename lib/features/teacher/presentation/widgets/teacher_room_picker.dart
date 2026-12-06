import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_rooms.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_room_repository.dart';
import 'package:study/features/teacher/repository/teacher_room_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

TeacherRoomRepository _rooms(TeacherApi api) =>
    teacherRepo<TeacherRoomRepository>(api, TeacherRoomRepositoryImpl.new);

/// Đọc phòng trong scope hiện tại; lỗi tải không làm mất phòng đang gán.
class TeacherRoomPicker extends StatelessWidget {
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
  Widget build(BuildContext context) =>
      BlocProvider<TeacherLoadCubit<List<TeacherRoom>>>(
        // Đổi tổ chức / api → tải lại danh sách phòng
        key: ValueKey((api, organizationId)),
        create: (_) {
          final repository = _rooms(api);
          return TeacherLoadCubit<List<TeacherRoom>>(
            () => repository.rooms(organizationId),
          )..load();
        },
        child:
            BlocBuilder<
              TeacherLoadCubit<List<TeacherRoom>>,
              TeacherLoadState<List<TeacherRoom>>
            >(builder: _build),
      );

  Widget _build(
    BuildContext context,
    TeacherLoadState<List<TeacherRoom>> state,
  ) {
    final t = AppLocalizations.of(context)!;
    if (state.status == TeacherLoadStatus.failure) {
      return Row(
        children: [
          Expanded(child: Text(t.teacherRoomLoadFailed)),
          TextButton(
            onPressed: enabled
                ? context.read<TeacherLoadCubit<List<TeacherRoom>>>().load
                : null,
            child: Text(t.retry),
          ),
        ],
      );
    }
    final rooms = state.data;
    if (!state.hasData || rooms == null) {
      return const LinearProgressIndicator();
    }
    final current = roomId;
    final available = rooms.any((r) => r.id == current);
    return DropdownButtonFormField<String>(
      key: ValueKey('teacher_room_${organizationId}_${current ?? "none"}'),
      initialValue: current ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: t.teacherSchedRoom),
      items: [
        DropdownMenuItem(
          value: '',
          child: Text(inherit ? t.teacherRoomInherited : t.teacherRoomNone),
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
      onChanged: enabled
          ? (id) => onChanged(id == null || id.isEmpty ? null : id)
          : null,
    );
  }
}

/// Hiển thị phòng riêng hoặc phòng kế thừa của lớp, kể cả phòng đã ngừng dùng.
class TeacherRoomLabel extends StatelessWidget {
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
  Widget build(BuildContext context) =>
      BlocProvider<TeacherLoadCubit<TeacherRoom?>>(
        key: ValueKey((api, organizationId, roomId)),
        create: (_) {
          final repository = _rooms(api);
          return TeacherLoadCubit<TeacherRoom?>(
            () => repository.room(organizationId, roomId),
          )..load();
        },
        child:
            BlocBuilder<
              TeacherLoadCubit<TeacherRoom?>,
              TeacherLoadState<TeacherRoom?>
            >(
              builder: (context, state) {
                final t = AppLocalizations.of(context)!;
                // Lỗi hoặc server trả sai scope → không hiển thị dữ liệu
                final room = state.data;
                final label = room == null
                    ? t.teacherRoomUnavailable
                    : room.label;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.meeting_room_outlined),
                  title: Text(t.teacherSchedRoom),
                  subtitle: Text(state.isLoading ? '…' : label),
                );
              },
            ),
      );
}
