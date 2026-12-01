import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

import '../support/student_it_harness.dart';

class T2Auth extends Mock implements AuthRepository {}

class T2Fixture {
  final backend = FakeBackend();
  final auth = T2Auth();
  late StudentRepositoryImpl repository;

  Future<void> init() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await DailyGoalsStorage.instance.clear();
    await DailyGoalsStorage.instance.init(prefs);
    when(auth.getSavedUser).thenAnswer((_) async => null);
    final dio = fakeDio(backend);
    repository = StudentRepositoryImpl(
      studentApi: StudentApiClient(dio),
      courseApi: CourseApiClient(dio),
      authRepository: auth,
      lastAccessedStorage: LastAccessedCourseStorage(prefs),
      quizResultStorage: QuizResultStorage(),
    );
    backend
      ..reply('GET', '/api/enrollments', 200, ok(<Object?>[]))
      ..reply('GET', '/api/me/timetable', 200, ok({'entries': <Object?>[]}))
      ..reply('GET', '/api/achievements/me', 200, ok(<Object?>[]))
      ..reply('GET', '/api/certificates', 200, ok(<Object?>[]));
    assignments(0);
  }

  void assignments(int count) {
    backend.on('GET', '/api/me/assignments', (request) {
      final page = request.queryParameters['page'] as int;
      final start = (page - 1) * 100;
      final end = (start + 100).clamp(0, count);
      return (
        200,
        {
          ...ok([for (var i = start; i < end; i++) assignment(i)]),
          'total': count,
          'page': page,
          'page_size': 100,
        },
      );
    });
  }

  static Map<String, Object?> assignment(int i) => {
    'id': 'a-$i',
    'title': 'Bài ${i.toString().padLeft(4, '0')}',
    'type': 'homework',
    'class_id': 'class-1',
    'description': 'Tiếng Việt 🎓 <script>alert(1)</script>',
  };

  static Map<String, Object?> timetable(DateTime date) => {
    'entries': [
      {
        'schedule_id': 's-1',
        'class_name': 'Toán T2',
        'day_of_week': date.weekday == 7 ? 0 : date.weekday,
        'start_time': '09:00:00',
        'end_time': '10:00:00',
      },
      {
        'schedule_id': 'other',
        'class_name': 'Không thuộc ngày chọn',
        'day_of_week': (date.weekday + 1) % 7,
        'start_time': '11:00:00',
        'end_time': '12:00:00',
      },
    ],
  };
}
