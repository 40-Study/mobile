import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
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
      builder: (_) => BlocProvider<StudentLiveRoomCubit>(
        create: (_) => diContainer<StudentLiveRoomCubit>()..start(sessionId),
        child: const StudentLiveRoomScreen(),
      ),
    ),
  );
}
