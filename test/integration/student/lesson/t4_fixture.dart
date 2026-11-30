import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

import '../support/student_it_harness.dart';

class _AuthRepository extends Mock implements AuthRepository {}

// Retrofit/repository thật; chỉ mock session và platform storage.
Future<StudentRepositoryImpl> t4Repository(FakeBackend backend) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final auth = _AuthRepository();
  when(
    auth.getSavedUser,
  ).thenAnswer((_) async => const UserModel(id: 't4-student'));
  when(auth.getSavedRole).thenAnswer((_) async => null);
  when(auth.getSavedProfile).thenAnswer((_) async => null);
  final dio = fakeDio(backend);
  return StudentRepositoryImpl(
    studentApi: StudentApiClient(dio),
    courseApi: CourseApiClient(dio),
    authRepository: auth,
    lastAccessedStorage: LastAccessedCourseStorage(prefs),
    quizResultStorage: QuizResultStorage(),
  );
}
