@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/bloc/achievement/achievement_bloc.dart';
import 'package:study/features/student/bloc/achievement/achievement_state.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/presentation/achievement/achievement_screen.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

import '../support/pump_until.dart';
import '../support/student_it_harness.dart';

class _Auth extends Mock implements AuthRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

// StudentAppHeader của AchievementScreen đọc AuthBloc
Widget _withAuth(Widget child) {
  final auth = _AuthBloc();
  when(() => auth.state).thenReturn(
    AuthAuthenticated(
      user: const UserModel(id: 'student'),
      activeProfile: ProfileModel(id: 'p', roleName: 'student'),
    ),
  );
  return BlocProvider<AuthBloc>.value(value: auth, child: child);
}

class _Last extends Mock implements LastAccessedCourseStorage {}

class _Quiz extends Mock implements QuizResultStorage {}

void main() {
  _errorAndLayoutCases();
  group('AchievementScreen', () {
    for (final count in [0, 1, 20, 1001]) {
      testWidgets('should load Retrofit achievement data with $count badges', (
        tester,
      ) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/users/student/public-profile',
            200,
            ok({
              'stats': {'level': 2, 'total_points': 1234, 'level_progress': 75},
              'activity': <Object?>[],
            }),
          )
          ..reply(
            'GET',
            '/api/achievements/me',
            200,
            ok(
              List.generate(
                count,
                (i) => {'id': '$i', 'name': 'QA Badge $i', 'unlocked': true},
              ),
            ),
          )
          ..reply('GET', '/api/certificates', 200, ok([]));
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final auth = _Auth();
        when(
          auth.getSavedUser,
        ).thenAnswer((_) async => const UserModel(id: 'student'));
        final repository = StudentRepositoryImpl(
          studentApi: StudentApiClient(dio),
          courseApi: CourseApiClient(dio),
          authRepository: auth,
          lastAccessedStorage: _Last(),
          quizResultStorage: _Quiz(),
        );
        final bloc = AchievementBloc(repository, auth);
        addTearDown(bloc.close);
        final done = bloc.stream.firstWhere((s) => s is AchievementSuccess);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: bloc,
              child: _withAuth(const AchievementScreen()),
            ),
          ),
        );
        await pumpUntilDone(tester, done);
        await _settle(tester);
        final state = bloc.state as AchievementSuccess;
        expect(state.badges, hasLength(count));
        expect(state.stats.currentXp, 1234);
        expect(
          find.text(
            count == 0 ? 'Chưa mở khóa huy hiệu nào' : 'QA Badge 0',
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        expect(backend.callsTo('GET', '/api/achievements/me'), hasLength(1));
        expect(
          backend.callsTo('GET', '/api/certificates').single.queryParameters,
          {'page': 1, 'page_size': 20},
        );
        expect(
          backend.callsTo('GET', '/api/users/student/public-profile'),
          hasLength(2),
        );
      });
    }
    testWidgets(
      'should fetch every certificate page instead of dropping page two',
      (tester) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/users/student/public-profile',
            200,
            ok({'stats': <String, Object?>{}, 'activity': <Object?>[]}),
          )
          ..reply('GET', '/api/achievements/me', 200, ok([]));
        backend.on('GET', '/api/certificates', (r) {
          final page = r.queryParameters['page'] as int;
          return (
            200,
            ok({
              'certificates': List.generate(
                page == 1 ? 20 : 1,
                (i) => {'id': '$page-$i', 'course_name': 'Course $page-$i'},
              ),
              'total': 21,
              'page': page,
              'page_size': 20,
            }),
          );
        });
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final auth = _Auth();
        when(
          auth.getSavedUser,
        ).thenAnswer((_) async => const UserModel(id: 'student'));
        final repository = StudentRepositoryImpl(
          studentApi: StudentApiClient(dio),
          courseApi: CourseApiClient(dio),
          authRepository: auth,
          lastAccessedStorage: _Last(),
          quizResultStorage: _Quiz(),
        );
        final bloc = AchievementBloc(repository, auth);
        addTearDown(bloc.close);
        final done = bloc.stream.firstWhere((s) => s is AchievementSuccess);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: bloc,
              child: _withAuth(const AchievementScreen()),
            ),
          ),
        );
        await pumpUntilDone(tester, done);
        await _settle(tester);
        expect((bloc.state as AchievementSuccess).certificates, hasLength(21));
        expect(backend.callsTo('GET', '/api/certificates'), hasLength(2));
        expect(find.byType(AchievementScreen), findsOneWidget);
      },
    );
  });
}

void _errorAndLayoutCases() {
  group('AchievementScreen', () {
    for (final status in [400, 401, 403, 404, 409, 422, 500]) {
      testWidgets(
        'should retry achievement HTTP $status and render recovered badges',
        (tester) async {
          final backend = FakeBackend()
            ..reply(
              'GET',
              '/api/users/student/public-profile',
              status,
              err('QA_ERROR'),
            )
            ..reply('GET', '/api/achievements/me', 200, ok([]))
            ..reply('GET', '/api/certificates', 200, ok([]));
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final auth = _Auth();
          when(
            auth.getSavedUser,
          ).thenAnswer((_) async => const UserModel(id: 'student'));
          final repository = StudentRepositoryImpl(
            studentApi: StudentApiClient(dio),
            courseApi: CourseApiClient(dio),
            authRepository: auth,
            lastAccessedStorage: _Last(),
            quizResultStorage: _Quiz(),
          );
          final bloc = AchievementBloc(repository, auth);
          addTearDown(bloc.close);
          final failed = bloc.stream.firstWhere((s) => s is AchievementFailure);
          await tester.pumpWidget(
            studentApp(
              BlocProvider.value(
                value: bloc,
                child: _withAuth(const AchievementScreen()),
              ),
            ),
          );
          await pumpUntilDone(tester, failed);
          await _settle(tester);
          expect(
            find.text('Không thể tải thành tích', skipOffstage: false),
            findsOneWidget,
          );
          backend.reply(
            'GET',
            '/api/users/student/public-profile',
            200,
            ok({'stats': <String, Object?>{}, 'activity': <Object?>[]}),
          );
          final done = bloc.stream.firstWhere((s) => s is AchievementSuccess);
          await tester.tap(find.text('Thử lại'));
          await pumpUntilDone(tester, done);
          await _settle(tester);
          expect(
            find.text('Chưa mở khóa huy hiệu nào', skipOffstage: false),
            findsOneWidget,
          );
          expect(backend.callsTo('GET', '/api/achievements/me'), hasLength(2));
          expect(
            backend.callsTo('GET', '/api/users/student/public-profile'),
            hasLength(3),
          );
        },
      );
    }
    testWidgets(
      'should show badge section error while keeping stats when badges fail',
      (tester) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/users/student/public-profile',
            200,
            ok({
              'stats': {'level': 2, 'total_points': 1234},
              'activity': <Object?>[],
            }),
          )
          ..reply('GET', '/api/achievements/me', 500, err('QA_ERROR'))
          ..reply('GET', '/api/certificates', 200, ok([]));
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final auth = _Auth();
        when(
          auth.getSavedUser,
        ).thenAnswer((_) async => const UserModel(id: 'student'));
        final repository = StudentRepositoryImpl(
          studentApi: StudentApiClient(dio),
          courseApi: CourseApiClient(dio),
          authRepository: auth,
          lastAccessedStorage: _Last(),
          quizResultStorage: _Quiz(),
        );
        final bloc = AchievementBloc(repository, auth);
        addTearDown(bloc.close);
        final done = bloc.stream.firstWhere((s) => s is AchievementSuccess);
        await tester.pumpWidget(
          studentApp(
            BlocProvider.value(
              value: bloc,
              child: _withAuth(const AchievementScreen()),
            ),
          ),
        );
        await pumpUntilDone(tester, done);
        await _settle(tester);
        final state = bloc.state as AchievementSuccess;
        expect(state.badgesFailure, isNotNull);
        expect(state.stats.currentXp, 1234);
        expect(
          find.text(
            'Không tải được huy hiệu. Vui lòng thử lại.',
            skipOffstage: false,
          ),
          findsOneWidget,
        );
        // Không giả là "chưa có huy hiệu"
        expect(
          find.text('Chưa mở khóa huy hiệu nào', skipOffstage: false),
          findsNothing,
        );
      },
    );
    testWidgets(
      'should render AchievementScreen across student viewports scales themes and locales',
      (tester) async {
        final backend = FakeBackend()
          ..reply(
            'GET',
            '/api/users/student/public-profile',
            200,
            ok({
              'stats': {'level': 2, 'total_points': 1234},
              'activity': <Object?>[],
            }),
          )
          ..reply('GET', '/api/achievements/me', 200, ok([]))
          ..reply('GET', '/api/certificates', 200, ok([]));
        final dio = fakeDio(backend);
        addTearDown(dio.close);
        final auth = _Auth();
        when(
          auth.getSavedUser,
        ).thenAnswer((_) async => const UserModel(id: 'student'));
        final repository = StudentRepositoryImpl(
          studentApi: StudentApiClient(dio),
          courseApi: CourseApiClient(dio),
          authRepository: auth,
          lastAccessedStorage: _Last(),
          quizResultStorage: _Quiz(),
        );
        final bloc = AchievementBloc(repository, auth);
        addTearDown(bloc.close);
        for (final viewport in kStudentViewports.entries) {
          for (final scale in [1.0, 1.3, 2.0]) {
            for (final language in ['vi', 'en']) {
              for (final dark in [false, true]) {
                setViewport(tester, viewport.value, textScale: scale);
                final loaded = bloc.stream.firstWhere(
                  (s) => s is AchievementSuccess,
                );
                await tester.pumpWidget(
                  KeyedSubtree(
                    key: UniqueKey(),
                    child: studentApp(
                      BlocProvider.value(
                        value: bloc,
                        child: _withAuth(const AchievementScreen()),
                      ),
                      locale: Locale(language),
                      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
                    ),
                  ),
                );
                await pumpUntilDone(tester, loaded);
                await _settle(tester);
                expect(find.byType(RefreshIndicator), findsOneWidget);
                expect(
                  tester.takeException(),
                  isNull,
                  reason:
                      '${viewport.key} scale=$scale locale=$language dark=$dark',
                );
              }
            }
          }
        }
        expect(backend.callsTo('GET', '/api/achievements/me'), hasLength(72));
      },
    );
  });
}

// Header có animation lặp nên pumpAndSettle không bao giờ xong → pump có giới hạn
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
