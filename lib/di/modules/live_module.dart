import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/features/student/bloc/live/student_live_room_cubit.dart';
import 'package:study/features/student/bloc/live/student_live_sessions_cubit.dart';
import 'package:study/features/student/data/live/livekit_student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_collab_repository.dart';
import 'package:study/features/student/data/live/student_live_connector.dart';
import 'package:study/features/student/data/live/student_live_repository.dart';

@module
abstract class StudentLiveModule {
  @lazySingleton
  StudentLiveRepository provideStudentLiveRepository(Dio dio) =>
      StudentLiveRepositoryImpl(dio);

  @lazySingleton
  StudentLiveCollabRepository provideStudentLiveCollabRepository(Dio dio) =>
      StudentLiveCollabRepositoryImpl(dio);

  // Mỗi phòng một connector riêng, dispose cùng cubit
  @injectable
  StudentLiveConnector provideStudentLiveConnector() =>
      LiveKitStudentLiveConnector();

  @injectable
  StudentLiveRoomCubit provideStudentLiveRoomCubit(
    StudentLiveRepository repository,
    StudentLiveConnector connector,
    RealtimeClient realtime,
  ) => StudentLiveRoomCubit(repository, connector, realtime: realtime);

  @injectable
  StudentLiveSessionsCubit provideStudentLiveSessionsCubit(
    StudentLiveRepository repository,
    RealtimeClient realtime,
  ) => StudentLiveSessionsCubit(repository, realtime: realtime);
}
