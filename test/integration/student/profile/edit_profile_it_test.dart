@Timeout(Duration(seconds: 60))
library;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/data/bookmark_storage.dart';
import 'package:study/data/daily_goals_storage.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/bloc/account/account_cubit.dart';
import 'package:study/features/auth/bloc/account/account_state.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/auth_api_client.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/presentation/edit_profile_screen.dart';
import 'package:study/features/auth/presentation/utils/auth_error_text.dart';
import 'package:study/features/auth/repository/auth_repository_impl.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/l10n/app_localizations.dart';

import '../support/student_it_harness.dart';

class _Storage extends Mock implements AuthStorage {}

class _Bookmarks extends Mock implements BookmarkStorage {}

class _Goals extends Mock implements DailyGoalsStorage {}

class _Last extends Mock implements LastAccessedCourseStorage {}

class _Quiz extends Mock implements QuizResultStorage {}

class _AuthBloc extends Mock implements AuthBloc {}

void main() {
  setUpAll(() => registerFallbackValue(const UserModel(id: 'fallback')));
  group('EditProfileScreen', () {
    for (final status in [200, 400, 401, 403, 404, 409, 422, 500]) {
      testWidgets(
        'should submit exact Retrofit account fields with HTTP $status',
        (tester) async {
          const original = UserModel(
            id: 'student',
            fullName: 'QA Original',
            phone: '+84901234567',
            dateOfBirth: '2008-02-29',
          );
          final backend = FakeBackend()
            ..reply('GET', '/api/auth/me', 200, ok(original.toJson()))
            ..reply(
              'PUT',
              '/api/auth/me',
              status,
              status == 200
                  ? ok(original.copyWith(fullName: 'QA Updated').toJson())
                  : err('QA_ERROR'),
            );
          final dio = fakeDio(backend);
          addTearDown(dio.close);
          final storage = _Storage();
          when(() => storage.saveUser(any())).thenAnswer((_) async {});
          final repository = AuthRepositoryImpl(
            apiClient: AuthApiClient(dio),
            authStorage: storage,
            dio: dio,
            bookmarkStorage: _Bookmarks(),
            lastAccessedStorage: _Last(),
            dailyGoalsStorage: _Goals(),
            quizResultStorage: _Quiz(),
          );
          final account = AccountCubit(authRepository: repository);
          addTearDown(account.close);
          await tester.runAsync(account.loadAccount);
          final auth = _AuthBloc();
          when(
            () => auth.state,
          ).thenReturn(const AuthAuthenticated(user: original));
          when(
            () => auth.stream,
          ).thenAnswer((_) => const Stream<AuthState>.empty());
          await tester.pumpWidget(
            MultiBlocProvider(
              providers: [
                // Khai báo type AuthBloc, nếu không provider là _AuthBloc
                BlocProvider<AuthBloc>.value(value: auth),
                BlocProvider.value(value: account),
              ],
              child: studentApp(
                Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      ),
                      child: const Text('Open edit profile'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.text('Open edit profile'));
          await tester.pumpAndSettle();
          final fields = find.byType(TextFormField);
          expect(
            tester.widget<TextFormField>(fields.at(1)).controller!.text,
            '0901234567',
          );
          expect(
            tester.widget<TextFormField>(fields.at(2)).controller!.text,
            '29/02/2008',
          );
          await tester.enterText(fields.first, '  QA Updated  ');
          final l10n = AppLocalizations.of(
            tester.element(find.byType(EditProfileScreen)),
          )!;
          final done = account.stream.firstWhere(
            (s) => s is AccountUpdateSuccess || s is AccountFailure,
          );
          await tester.runAsync(() async {
            await tester.tap(find.text(l10n.saveChanges));
            await done;
          });
          await tester.pumpAndSettle();
          expect(backend.callsTo('PUT', '/api/auth/me').single.data, {
            'full_name': 'QA Updated',
            'phone': '+84901234567',
            'date_of_birth': '2008-02-29',
          });
          expect(backend.callsTo('GET', '/api/auth/me'), hasLength(1));
          if (status == 200) {
            expect(
              (account.state as AccountUpdateSuccess).user.fullName,
              'QA Updated',
            );
            expect(find.text('Cập nhật thành công'), findsOneWidget);
            verify(
              () => storage.saveUser(
                any(
                  that: isA<UserModel>().having(
                    (u) => u.fullName,
                    'fullName',
                    'QA Updated',
                  ),
                ),
              ),
            ).called(1);
          } else {
            expect((account.state as AccountFailure).user, original);
            expect(find.byType(EditProfileScreen), findsOneWidget);
            expect(
              find.text(
                authErrorText(l10n, (account.state as AccountFailure).reason),
              ),
              findsOneWidget,
            );
            verifyNever(() => storage.saveUser(any()));
          }
        },
      );
    }
  });
}
