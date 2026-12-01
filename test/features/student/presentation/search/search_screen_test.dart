import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/data/models/user_model.dart';
import 'package:study/features/student/data/search_history_storage.dart';
import 'package:study/features/student/presentation/search/search_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements StudentRepository {}

class _Auth extends Mock implements AuthBloc {}

void main() {
  group('SearchScreen', () {
    late _Repo repo;
    late _Auth auth;
    late StreamController<AuthState> sessions;
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      repo = _Repo();
      auth = _Auth();
      sessions = StreamController<AuthState>.broadcast(sync: true);
      when(
        () => auth.state,
      ).thenReturn(const AuthAuthenticated(user: UserModel(id: 'widget-user')));
      when(() => auth.stream).thenAnswer((_) => sessions.stream);
      GetIt.instance.registerSingleton<StudentRepository>(repo);
      when(
        () => repo.getAllCourses(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => repo.getActiveEnrollments(),
      ).thenAnswer((_) async => const ApiResult.success([]));
      when(
        () => repo.searchCourses(any()),
      ).thenAnswer((_) async => const ApiResult.success([]));
    });
    tearDown(() async {
      await GetIt.instance.reset();
      await sessions.close();
    });
    Future<AppLocalizations> pump(WidgetTester tester, String language) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: auth,
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: const SearchScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return AppLocalizations.of(tester.element(find.byType(SearchScreen)))!;
    }

    for (final language in ['vi', 'en']) {
      testWidgets(
        'should show honest empty recommendations and search in $language',
        (tester) async {
          final l10n = await pump(tester, language);
          expect(find.text('Flutter'), findsNothing);
          expect(find.text('React Native'), findsNothing);
          expect(
            find.text(l10n.studentSearchNoRecommendations),
            findsOneWidget,
          );
          expect(find.text(l10n.studentSearchRecent), findsNothing);
          await tester.enterText(find.byType(TextField), 'nothing');
          // Chờ hết debounce 350ms trước khi bloc gọi API
          await tester.pump(const Duration(milliseconds: 400));
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentSearchNoResults), findsOneWidget);
          expect(
            find.text(l10n.studentSearchEmptyQuery('nothing')),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
      testWidgets(
        'should show failure and retry recommendations in $language',
        (tester) async {
          when(() => repo.getAllCourses()).thenAnswer(
            (_) async => const ApiResult.failure(UnauthorizedFailure()),
          );
          final l10n = await pump(tester, language);
          expect(find.text(l10n.studentSessionExpired), findsOneWidget);
          expect(find.text(l10n.studentSearchNoRecommendations), findsNothing);
          when(
            () => repo.getAllCourses(),
          ).thenAnswer((_) async => const ApiResult.success([]));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(
            find.text(l10n.studentSearchNoRecommendations),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
      testWidgets(
        'should retry failed query and clear stored history in $language',
        (tester) async {
          final l10n = await pump(tester, language);
          when(
            () => repo.searchCourses('retry'),
          ).thenAnswer((_) async => const ApiResult.failure(NetworkFailure()));
          await tester.enterText(find.byType(TextField), 'retry');
          // Enter = chốt từ khoá → tìm ngay và lưu lịch sử
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pumpAndSettle();
          expect(find.text(l10n.errorNetworkError), findsOneWidget);
          when(
            () => repo.searchCourses('retry'),
          ).thenAnswer((_) async => const ApiResult.success([]));
          await tester.tap(find.text(l10n.tryAgainButton));
          await tester.pumpAndSettle();
          expect(find.text(l10n.studentSearchNoResults), findsOneWidget);
          await tester.tap(find.byIcon(Icons.close));
          await tester.pumpAndSettle();
          expect(find.text('retry'), findsOneWidget);
          await tester.tap(find.text(l10n.studentSearchClearAll));
          await tester.pumpAndSettle();
          expect(find.text('retry'), findsNothing);
          expect(
            (await SearchHistoryStorage().load('widget-user')).valueOrNull,
            isEmpty,
          );
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  });
}
