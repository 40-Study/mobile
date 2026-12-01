import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/features/student/bloc/messages/messages_unread_cubit.dart';
import 'package:study/features/student/data/messages/messages_api_client.dart';
import 'package:study/features/student/data/messages/messages_realtime.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/widgets/chat/chat_draft_store.dart';

/// Tin nhắn 1-1 + nhóm (M1–M5)
@module
abstract class MessagesModule {
  @factoryMethod
  MessagesApiClient provideMessagesApiClient(Dio dio) => MessagesApiClient(dio);

  @lazySingleton
  MessagesRepository provideMessagesRepository(MessagesApiClient api) =>
      MessagesRepositoryImpl(api);

  @lazySingleton
  MessagesRealtime provideMessagesRealtime(RealtimeClient client) =>
      MessagesRealtime(client);

  /// Nháp theo hội thoại, chỉ trong RAM; xoá khi đăng xuất (`clearAll`).
  @lazySingleton
  ChatDraftStore provideChatDraftStore() => ChatDraftStore();

  @injectable
  MessagesUnreadCubit provideMessagesUnreadCubit(
    MessagesRepository repository,
    MessagesRealtime realtime,
  ) => MessagesUnreadCubit(repository, realtime);
}
