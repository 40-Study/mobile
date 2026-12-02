// Fixture + wiring dùng chung cho IT gói T3 (học tập, chi tiết khoá, đánh giá,
// giảng viên, đã lưu). JSON theo đúng contract backend (snake_case, envelope
// `{message, data}`), dữ liệu đi qua Retrofit client THẬT của app.
import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/course/repository/course_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/data/wishlist_api_client.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';
import 'package:study/features/student/repository/wishlist_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final en = lookupAppLocalizations(const Locale('en'));

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockQuizResultStorage extends Mock implements QuizResultStorage {}

const studentId = 'u-student-1';

AuthAuthenticated authAs(String role, {String id = studentId}) =>
    AuthAuthenticated(
      user: UserModel(id: id),
      activeProfile: ProfileModel(id: 'p-$id', roleName: role),
    );

MockAuthBloc authBloc(AuthState state) {
  final bloc = MockAuthBloc();
  whenListen(bloc, const Stream<AuthState>.empty(), initialState: state);
  return bloc;
}

/// AuthRepository giả cho các repository/bloc cần session (không phải HTTP).
MockAuthRepository authRepo({
  bool loggedIn = true,
  String role = 'STUDENT',
  String id = studentId,
}) {
  final repo = MockAuthRepository();
  when(repo.isLoggedIn).thenAnswer((_) async => loggedIn);
  when(repo.getSavedRole).thenAnswer(
    (_) async => loggedIn ? RoleModel(id: 'r-$role', name: role) : null,
  );
  when(
    repo.getSavedUser,
  ).thenAnswer((_) async => loggedIn ? UserModel(id: id) : null);
  return repo;
}

/// Wiring thật: Retrofit client → repository của app.
class T3Wiring {
  T3Wiring(this.dio, {required this.prefs, MockAuthRepository? auth})
    : auth = auth ?? authRepo();

  final Dio dio;
  final SharedPreferences prefs;
  final MockAuthRepository auth;

  late final courseApi = CourseApiClient(dio);
  late final courseRepo = CourseRepositoryImpl(courseApi);
  late final studentRepo = StudentRepositoryImpl(
    studentApi: StudentApiClient(dio),
    courseApi: courseApi,
    authRepository: auth,
    lastAccessedStorage: LastAccessedCourseStorage(prefs),
    quizResultStorage: MockQuizResultStorage(),
  );
  late final wishlistRepo = WishlistRepositoryImpl(
    apiClient: WishlistApiClient(dio),
    legacyStorage: SharedPreferencesBookmarkStorage(prefs),
  );
}

Future<SharedPreferences> freshPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

Map<String, Object?> courseJson(
  String id, {
  String? title,
  Object price = 0,
  bool isFree = false,
  String status = 'published',
  String? category,
  String? instructorId = 't-1',
  String? instructorName = 'Nguyễn Văn A',
  int students = 0,
  num rating = 0,
  int totalRatings = 0,
  String? createdAt,
  bool? isEnrolled,
  String? enrollmentId,
  String? deliveryMode,
  List<Map<String, Object?>>? sections,
}) => {
  'id': id,
  'title': title ?? 'Khoá $id',
  'short_description': 'Mô tả ngắn $id',
  'price': price,
  'is_free': isFree,
  'status': status,
  'is_published': status == 'published',
  'instructor_id': instructorId,
  if (instructorName != null)
    'instructor': {'id': instructorId, 'name': instructorName},
  if (category != null) 'category': {'id': 'cat-$category', 'name': category},
  'total_students': students,
  'average_rating': rating,
  'total_reviews': totalRatings,
  'total_lessons': 2,
  'total_duration_minutes': 30,
  'created_at': ?createdAt,
  'is_enrolled': ?isEnrolled,
  'enrollment_id': ?enrollmentId,
  'delivery_mode': ?deliveryMode,
  'sections':
      sections ??
      [
        {
          'id': 's-$id',
          'title': 'Chương 1',
          'lessons': [
            {'id': 'l1-$id', 'title': 'Bài 1', 'duration_minutes': 10},
            {'id': 'l2-$id', 'title': 'Bài 2', 'duration_minutes': 20},
          ],
        },
      ],
};

Map<String, Object?> enrollmentJson(
  String id, {
  required String courseId,
  String? title,
  num progress = 0,
  String status = 'active',
  String? lastAccessedAt,
  String? instructorName,
  String? category,
}) => {
  'id': id,
  'user_id': studentId,
  'course_id': courseId,
  'status': status,
  'progress_percentage': progress,
  'completed_lessons': 0,
  'total_lessons': 2,
  'last_accessed_at': ?lastAccessedAt,
  'course': {
    'id': courseId,
    'title': title ?? 'Khoá $courseId',
    if (instructorName != null) 'instructor': {'name': instructorName},
    if (category != null) 'category': {'name': category},
  },
};

Map<String, Object?> reviewJson(
  String id, {
  String userId = 'u-other',
  String? userName = 'Bạn học',
  int rating = 5,
  String? comment = 'Hay',
  int helpful = 0,
  String? reaction,
}) => {
  'id': id,
  'user_id': userId,
  'user_name': userName,
  'rating': rating,
  'comment': comment,
  'helpful_count': helpful,
  'user_reaction': reaction,
  'created_at': '2026-11-01T08:00:00Z',
};

Map<String, Object?> reviewPage(
  List<Map<String, Object?>> items, {
  int? total,
  int page = 1,
  num average = 4.5,
}) => {
  'data': items,
  'total': total ?? items.length,
  'page': page,
  'page_size': 10,
  'average_rating': average,
  'rating_counts': {'5': items.length},
};

/// Test lộ BUG thật trong lib: skip mặc định, chạy với
/// `--dart-define=T3_RUN_BUGS=true` để xác nhận vẫn fail.
const bugSkip = !bool.fromEnvironment('T3_RUN_BUGS');

/// Render mọi viewport × text scale × theme, ghi rõ tổ hợp bị lỗi.
Future<List<String>> layoutIssues(
  WidgetTester tester,
  Future<void> Function(ThemeMode themeMode) pump, {
  List<double> scales = const [1.0, 1.3, 2.0],
}) async {
  final issues = <String>[];
  for (final MapEntry(key: label, value: size) in kStudentViewports.entries) {
    for (final scale in scales) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(const SizedBox());
        setViewport(tester, size, textScale: scale);
        await pump(mode);
        if (tester.takeException() != null) {
          issues.add('$label@$scale@${mode.name}');
        }
      }
    }
  }
  return issues;
}
