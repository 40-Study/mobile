import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/di/di_initializer.config.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

void main() {
  group('GroupsModule', () {
    test('should register one shared GroupsRepository on app Dio', () async {
      final container = GetIt.asNewInstance()..init();
      addTearDown(container.reset);
      // Thay Dio thật để không đụng network/storage
      if (container.isRegistered<Dio>()) await container.unregister<Dio>();
      container.registerSingleton<Dio>(Dio());

      final repo = container<GroupsRepository>();
      expect(repo, isA<GroupsRepositoryImpl>());
      expect(identical(repo, container<GroupsRepository>()), isTrue);
    });
  });
}
