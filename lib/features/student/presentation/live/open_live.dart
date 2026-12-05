import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/orientation/orientation_scope.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/live/student_live_assignments_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_chat_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_participants_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_recordings_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_room_state.dart';
import 'package:study/features/student/bloc/live/student_live_whiteboard_cubit.dart';
import 'package:study/features/student/data/live/student_live_assignments_repository.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';
import 'package:study/features/student/presentation/live/student_live_room_screen.dart';

/// Mở phòng học trực tiếp; [sessionId] là UUID livestream session của backend.
/// Cubit đóng khi pop route → disconnect LiveKit + báo leave.
Future<void> openStudentLiveRoom(
  BuildContext context, {
  required String sessionId,
}) {
  if (sessionId.isEmpty) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => StudentLiveRoomScope(
        sessionId: sessionId,
        connectorFactory: () => diContainer<StudentLiveConnector>(),
        repository: diContainer<StudentLiveRepository>(),
        collab: diContainer<StudentLiveCollabRepository>(),
        child: const StudentLiveRoomScreen(),
      ),
    ),
  );
}

/// Cung cấp các cubit của một phòng trên cùng một connector; cho xoay ngang
/// trong phạm vi phòng. Đặt trên màn để xoay chỉ đổi layout, không dựng lại kết nối.
class StudentLiveRoomScope extends StatefulWidget {
  const StudentLiveRoomScope({
    super.key,
    required this.sessionId,
    required this.connectorFactory,
    required this.repository,
    required this.collab,
    required this.child,
    this.assignmentsRepository,
    this.realtime,
  });

  final String sessionId;

  /// Tạo connector đúng 1 lần cho vòng đời scope (rebuild không tạo lại)
  final StudentLiveConnector Function() connectorFactory;
  final StudentLiveRepository repository;
  final StudentLiveCollabRepository collab;
  final Widget child;
  final StudentLiveAssignmentsRepository? assignmentsRepository;
  final RealtimeClient? realtime;

  @override
  State<StudentLiveRoomScope> createState() => _StudentLiveRoomScopeState();
}

class _StudentLiveRoomScopeState extends State<StudentLiveRoomScope> {
  // Mỗi phòng một connector, các cubit dùng chung; room cubit dispose khi close
  late final StudentLiveConnector _connector = widget.connectorFactory();

  @override
  Widget build(BuildContext context) {
    final collab = widget.collab;
    final connector = _connector;
    final sessionId = widget.sessionId;
    return OrientationScope(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            lazy: false,
            create: (_) => StudentLiveAssignmentsCubit(
              widget.assignmentsRepository ??
                  (diContainer.isRegistered<Dio>()
                      ? StudentLiveAssignmentsRepositoryImpl(diContainer<Dio>())
                      : null),
              connector,
            ),
          ),
          BlocProvider(
            create: (_) => StudentLiveRoomCubit(
              widget.repository,
              connector,
              realtime:
                  widget.realtime ??
                  (diContainer.isRegistered<RealtimeClient>()
                      ? diContainer<RealtimeClient>()
                      : null),
            )..start(sessionId),
          ),
          // lazy: false → nghe snapshot từ đầu, không lỡ danh sách người
          BlocProvider(
            lazy: false,
            create: (_) => StudentLiveChatCubit(collab, connector),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => StudentLiveWhiteboardCubit(collab, connector),
          ),
          BlocProvider(
            lazy: false,
            create: (_) => StudentLiveParticipantsCubit(collab, connector),
          ),
          // Lazy: chỉ tải bản ghi khi màn "đã kết thúc" cần
          BlocProvider(
            create: (_) =>
                StudentLiveRecordingsCubit(widget.repository)..load(sessionId),
          ),
        ],
        child: StudentLiveRoomCoordinator(
          sessionId: sessionId,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Nối các cubit qua BlocListener (không gọi bloc-to-bloc trực tiếp):
/// vào phòng lần đầu mới tải chat/bảng/roster; đồng bộ host + khoá bảng.
class StudentLiveRoomCoordinator extends StatelessWidget {
  const StudentLiveRoomCoordinator({
    super.key,
    required this.sessionId,
    required this.child,
  });

  final String sessionId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<StudentLiveRoomCubit, StudentLiveRoomState>(
      listenWhen: (prev, next) =>
          next.inRoom &&
          (!prev.inRoom ||
              prev.hostId != next.hostId ||
              prev.whiteboardLocked != next.whiteboardLocked),
      listener: (context, state) {
        final whiteboard = context.read<StudentLiveWhiteboardCubit>()
          ..setAccess(hostId: state.hostId, locked: state.whiteboardLocked);
        final participants = context.read<StudentLiveParticipantsCubit>()
          ..setHost(state.hostId);
        // start() idempotent → gọi lại khi nối lại không tải trùng
        context.read<StudentLiveChatCubit>().start(sessionId);
        context.read<StudentLiveAssignmentsCubit>().start(sessionId);
        whiteboard.start(sessionId);
        participants.start(sessionId);
      },
      child: child,
    );
  }
}
