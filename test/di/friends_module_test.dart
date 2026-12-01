import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/core/realtime/realtime_client.dart';
import 'package:study/di/di_initializer.config.dart';
import 'package:study/features/student/data/friends/friends_realtime.dart';
import 'package:study/features/student/data/friends/friends_repository.dart';

import '../features/student/data/friends/friends_realtime_test.dart';

void main() {
  group('FriendsModule', () {
    test('should register one shared FriendsRepository on app Dio', () async {
      final container = GetIt.asNewInstance()..init();
      addTearDown(container.reset);
      // Thay Dio thật để không đụng network/storage
      if (container.isRegistered<Dio>()) await container.unregister<Dio>();
      container.registerSingleton<Dio>(Dio());

      final repo = container<FriendsRepository>();
      expect(repo, isA<FriendsRepositoryImpl>());
      expect(identical(repo, container<FriendsRepository>()), isTrue);
    });

    test('should build FriendsRealtime on shared RealtimeClient', () async {
      final container = GetIt.asNewInstance()..init();
      addTearDown(container.reset);
      final client = FakeFriendsRealtimeClient();
      if (container.isRegistered<RealtimeClient>()) {
        await container.unregister<RealtimeClient>();
      }
      container.registerSingleton<RealtimeClient>(client);
      final realtime = container<FriendsRealtime>();
      expect(identical(realtime, container<FriendsRealtime>()), isTrue);
      final sub = realtime.changes.listen((_) {});
      addTearDown(sub.cancel);
      expect(client.connectCalls, 1);
    });
  });
}
