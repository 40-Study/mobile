import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/presentation/learning/class_detail/parent_class_detail_screen.dart';
import 'package:study/features/parent/presentation/learning/parent_learning_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Repo extends Mock implements ParentLearningRepository {}

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  group('ParentLearningScreen', () {
    late _Repo repo;
    late _AuthBloc authBloc;
    final child = FamilyScopeChild.sample(
      id: 'c1',
      name: 'An',
      className: '6A',
    );

    setUp(() {
      repo = _Repo();
      // Header cần AuthBloc
      authBloc = _AuthBloc();
      whenListen(
        authBloc,
        const Stream<AuthState>.empty(),
        initialState: AuthUnauthenticated(),
      );
      when(repo.getChildren).thenAnswer((_) async => [child]);
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: BlocProvider(
              create: (_) => ParentLearningBloc(repo),
              child: const ParentLearningScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should show error and retry when hub API fails', (
      tester,
    ) async {
      var calls = 0;
      when(repo.getAllLearningHubData).thenAnswer((_) async {
        calls++;
        if (calls == 1) throw Exception('boom');
        return {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            courses: [
              ParentLearningHubCourse(id: 'k1', name: 'Toán', progress: 0.42),
            ],
          ),
        };
      });

      await pump(tester);

      expect(
        find.text('Không thể tải dữ liệu học tập. Vui lòng thử lại.'),
        findsOneWidget,
      );
      // Không lộ exception thô
      expect(find.textContaining('boom'), findsNothing);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();

      expect(
        find.text('Không thể tải dữ liệu học tập. Vui lòng thử lại.'),
        findsNothing,
      );
      expect(find.text('42%'), findsOneWidget);
    });

    testWidgets('should hide courses section when child has no course', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            courseProgressPercent: 0.5,
          ),
        },
      );

      await pump(tester);

      // Không có khoá → ẩn cả tiêu đề, không vẽ thanh gộp
      expect(find.text('Khoá trực tuyến'), findsNothing);
      expect(find.text('Tiến độ khóa học'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should show progress per course without aggregate bar', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            courseProgressPercent: 0.64,
            courses: [
              ParentLearningHubCourse(id: 'k1', name: 'Toán 10', progress: 0.5),
              ParentLearningHubCourse(id: 'k2', name: 'IELTS', progress: 0.78),
            ],
          ),
        },
      );

      await pump(tester);

      expect(find.text('Toán 10'), findsOneWidget);
      expect(find.text('IELTS'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('64%'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
    });

    testWidgets('should split not-submitted and awaiting-review homework', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            pendingHomeworkCount: 2,
            overdueHomeworkCount: 1,
            awaitingReviewHomeworkCount: 2,
          ),
        },
      );

      await pump(tester);

      expect(find.text('2 chưa nộp'), findsOneWidget);
      expect(find.text('1 quá hạn'), findsOneWidget);
      expect(find.text('2 chờ chấm'), findsOneWidget);
      // Không gộp bài đã nộp vào số cần nộp
      expect(find.text('4 cần nộp'), findsNothing);
    });

    testWidgets('should hide awaiting-review row when none', (tester) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
          ),
        },
      );

      await pump(tester);

      expect(find.text('Không có bài tập nào cần nộp'), findsOneWidget);
      expect(
        find.byKey(const Key('parent_learning_homework_review')),
        findsNothing,
      );
    });

    testWidgets('should list class names from hub when no class detail', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 3,
            activeClassNames: ['Toán 10A', 'Lý 10A', 'Hóa 10A'],
          ),
        },
      );

      await pump(tester);

      // Không còn nhãn "khóa đã ghi danh" cho số lớp
      expect(find.text('Toán 10A, Lý 10A, Hóa 10A'), findsOneWidget);
      expect(find.textContaining('khóa đã ghi danh'), findsNothing);
    });

    testWidgets('should open class detail with real class id', (tester) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 2,
            activeClassNames: ['Toán 10A', 'Lý 10A'],
            classes: [
              ParentChildClassSummary(id: 'cls-toan', name: 'Toán 10A'),
              ParentChildClassSummary(id: 'cls-ly', name: 'Lý 10A'),
            ],
          ),
        },
      );
      when(
        () => repo.getClassDetail(any(), childId: any(named: 'childId')),
      ).thenAnswer((_) async => null);

      await pump(tester);
      // Mỗi lớp là 1 dòng phẳng, chạm mở đúng lớp
      expect(find.text('Toán 10A'), findsOneWidget);
      await tester.tap(find.text('Lý 10A'));
      await tester.pumpAndSettle();

      final screen = tester.widget<ParentClassDetailScreen>(
        find.byType(ParentClassDetailScreen),
      );
      expect(screen.classId, 'cls-ly');
      expect(screen.childId, 'c1');
    });

    testWidgets('should keep 0% average as real progress', (tester) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            courses: [
              ParentLearningHubCourse(id: 'k1', name: 'Toán', progress: 0),
            ],
          ),
        },
      );

      await pump(tester);

      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('should show empty state and hide insights without data', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(childId: 'c1', childName: 'An'),
        },
      );

      await pump(tester);

      expect(find.text('Chưa có lớp học nào'), findsOneWidget);
      expect(find.text('Xem khoá gợi ý'), findsOneWidget);
      // Không lớp, không khoá, không nhận xét → ẩn cả mục Phân tích
      expect(find.text('Phân tích & nhận xét'), findsNothing);
      expect(find.text('Gợi ý'), findsNothing);
    });

    testWidgets('should show insights row and 4 shortcuts when has insights', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            newInsightsCount: 1,
          ),
        },
      );

      await pump(tester);

      expect(find.text('Chưa có lớp học nào'), findsOneWidget);
      expect(find.text('Phân tích & nhận xét'), findsOneWidget);
      for (final tab in ['report', 'weekly', 'scores', 'time']) {
        expect(
          find.byKey(Key('parent_learning_insights_$tab')),
          findsOneWidget,
        );
      }
    });
  });
}
