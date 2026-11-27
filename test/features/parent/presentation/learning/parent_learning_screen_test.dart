import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/learning/parent_learning_bloc.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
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
            courseProgressPercent: 0.42,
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

    testWidgets('should show no progress when average is null', (tester) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(childId: 'c1', childName: 'An'),
        },
      );

      await pump(tester);

      expect(find.text('Chưa có tiến độ khóa học'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should label course count as enrolled courses', (
      tester,
    ) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 3,
          ),
        },
      );

      await pump(tester);

      // courses.total đếm lượt ghi danh, không phải số lớp đang học
      expect(find.text('3 khóa đã ghi danh'), findsOneWidget);
      expect(find.textContaining('lớp đang'), findsNothing);
    });

    testWidgets('should keep 0% average as real progress', (tester) async {
      when(repo.getAllLearningHubData).thenAnswer(
        (_) async => {
          'c1': const ParentLearningHubData(
            childId: 'c1',
            childName: 'An',
            activeClassCount: 1,
            courseProgressPercent: 0,
          ),
        },
      );

      await pump(tester);

      expect(find.text('Tiến độ trung bình 0% các khóa học'), findsOneWidget);
    });
  });
}
