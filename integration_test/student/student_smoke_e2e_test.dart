// Run: flutter test integration_test/student/student_smoke_e2e_test.dart
// --flavor qa --dart-define-from-file=.env.qa --dart-define=ENV=qa
// --dart-define=QA_STUDENT_PASSWORD=<secret>
// -d <device-id> --timeout 60s
// QA fixture cần student1 có khóa đang học và ít nhất một lesson mở được.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/auth/bloc/login/login_bloc.dart';
import 'package:study/features/auth/presentation/login_screen.dart';
import 'package:study/features/auth/presentation/widgets/auth_animated_submit_button.dart';
import 'package:study/features/onboarding/onboarding_screen.dart';
import 'package:study/features/student/bloc/lesson/lesson_bloc.dart';
import 'package:study/features/student/bloc/lesson/lesson_state.dart';
import 'package:study/features/student/presentation/contests/student_contests_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_forum_screen.dart';
import 'package:study/features/student/presentation/home/widgets/continue_learning_card.dart';
import 'package:study/features/student/presentation/leaderboard/leaderboard_screen.dart';
import 'package:study/features/student/presentation/learning/course_detail/course_detail_screen.dart';
import 'package:study/features/student/presentation/learning/lesson_detail/lesson_detail_screen.dart';
import 'package:study/features/student/presentation/learning/widgets/course_detail/lesson_preview_item.dart';
import 'package:study/features/student/presentation/settings/settings_screen.dart';
import 'package:study/features/student/presentation/student_shell.dart';
import 'package:study/features/student/presentation/wallet/coins_screen.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/main.dart' as app;
import 'package:study/widgets/app_drawer.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const password = String.fromEnvironment('QA_STUDENT_PASSWORD');
  const environment = String.fromEnvironment('ENV', defaultValue: 'dev');

  group('StudentShell', () {
    testWidgets(
      'should complete student learning community settings and logout',
      (tester) async {
        expect(environment, 'qa', reason: 'Smoke chỉ chạy backend QA');

        Future<void> waitUntil(bool Function() ready) async {
          for (var i = 0; i < 80; i++) {
            if (ready()) return;
            await tester.pump(const Duration(milliseconds: 100));
          }
          fail('QA UI không sẵn sàng sau 8 giây');
        }

        Future<void> waitFor(Finder finder) =>
            waitUntil(() => finder.evaluate().isNotEmpty);

        Future<void> tap(Finder finder) async {
          await waitFor(finder);
          await tester.ensureVisible(finder.first);
          await tester.tap(finder.first);
          await tester.pump(const Duration(milliseconds: 350));
        }

        AppLocalizations shellCopy() =>
            AppLocalizations.of(tester.element(find.byType(StudentShell)))!;

        Future<void> openDrawer() async {
          await tap(find.byIcon(Icons.menu_rounded).hitTestable());
          await waitFor(find.byType(AppDrawer));
        }

        Future<void> drawerItem(String label) async {
          await openDrawer();
          await tap(
            find.descendant(
              of: find.byType(AppDrawer),
              matching: find.text(label),
            ),
          );
        }

        Future<void> backToShell() async {
          await tester.binding.handlePopRoute();
          await tester.pump(const Duration(milliseconds: 350));
          await waitFor(find.byType(StudentShell));
        }

        await app.main([]);
        await waitUntil(
          () =>
              find.byType(LoginScreen).evaluate().isNotEmpty ||
              find.byType(OnboardingScreen).evaluate().isNotEmpty ||
              find.byType(StudentShell).evaluate().isNotEmpty,
        );
        if (find.byType(OnboardingScreen).evaluate().isNotEmpty) {
          for (var i = 0; i < 3; i++) {
            await tap(find.byType(FilledButton));
          }
        }
        if (find.byType(StudentShell).evaluate().isNotEmpty) {
          await drawerItem(shellCopy().drawerLogout);
        }
        await waitFor(find.byType(LoginScreen));
        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'student1@demo.com');
        await tester.enterText(fields.at(1), password);
        await tap(find.byType(AuthAnimatedSubmitButton<LoginBloc, LoginState>));
        await waitFor(find.byType(StudentShell));
        final auth = tester
            .element(find.byType(StudentShell))
            .read<AuthBloc>()
            .state;
        expect(auth, isA<AuthAuthenticated>());
        expect((auth as AuthAuthenticated).isStudent, isTrue);
        expect(auth.user.email, 'student1@demo.com');

        await tap(find.byType(ContinueLearningCard));
        await waitFor(find.byType(CourseDetailScreen));
        final lesson = find.byWidgetPredicate(
          (w) => w is LessonPreviewItem && !w.isLocked,
        );
        await tap(lesson);
        await waitFor(find.byType(LessonDetailScreen));
        final lessonBloc = tester
            .element(find.byType(LessonDetailScreen))
            .read<LessonBloc>();
        await waitUntil(() => lessonBloc.state is LessonSuccess);
        expect((lessonBloc.state as LessonSuccess).lesson.id, isNotEmpty);
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(milliseconds: 350));
        await waitFor(find.byType(CourseDetailScreen));
        await backToShell();

        final copy = shellCopy();
        for (final (label, screen) in [
          (copy.studentLeaderboardTitle, LeaderboardScreen),
          (copy.studentDiscussionForumTitle, DiscussionForumScreen),
          (copy.studentContestsTitle, StudentContestsScreen),
          (copy.studentCoinsTitle, CoinsScreen),
        ]) {
          await drawerItem(label);
          await waitFor(find.byType(screen));
          expect(find.byType(AppDrawer), findsNothing);
          await backToShell();
        }
        await drawerItem(copy.drawerSettings);
        await waitFor(find.byType(SettingsScreen));
        await tap(find.byKey(const Key('settings_language')));
        await tap(find.byKey(const Key('settings_language_en')));
        final settingsContext = tester.element(find.byType(SettingsScreen));
        await waitUntil(
          () => Localizations.localeOf(settingsContext).languageCode == 'en',
        );
        final english = AppLocalizations.of(settingsContext)!;
        expect(find.text(english.settingsTitle), findsOneWidget);
        await backToShell();
        await drawerItem(shellCopy().drawerLogout);
        await waitFor(find.byType(LoginScreen));
        final signedOut = tester
            .element(find.byType(LoginScreen))
            .read<AuthBloc>()
            .state;
        expect(signedOut, isA<AuthUnauthenticated>());
      },
      skip: password.isEmpty,
      timeout: const Timeout(Duration(seconds: 60)),
    );
  });
}
