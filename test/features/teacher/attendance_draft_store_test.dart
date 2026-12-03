import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/teacher/data/schedule_api.dart';

class _Auth extends Mock implements AuthStorage {}

void main() {
  group('TeacherAttendanceDraftStore', () {
    final auth = _Auth();
    const store = TeacherAttendanceDraftStore();
    const draft = {'one': (status: 'absent', note: 'ốm')};

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      diContainer.registerSingleton<AuthStorage>(auth);
    });
    tearDown(() => diContainer.unregister<AuthStorage>());

    void signIn(String id) => when(
      auth.getUser,
    ).thenAnswer((_) async => UserModel(id: id));

    test('should hide a draft from another user on the same device', () async {
      signIn('teacher-a');
      expect(await store.write('session', draft), isTrue);
      signIn('teacher-b');
      expect(await store.read('session'), isNull);
      signIn('teacher-a');
      expect((await store.read('session'))?['one']?.status, 'absent');
    });

    test('should not save a draft when no user is signed in', () async {
      when(auth.getUser).thenAnswer((_) async => null);
      expect(await store.write('session', draft), isFalse);
    });
  });
}
