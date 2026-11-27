import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Repo extends Mock implements ParentHomeRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

void main() {
  group('ParentHomeScreen', () {
    late _Repo repo;
    late _AuthBloc authBloc;
    late ParentHomeBloc homeBloc;

    setUp(() {
      repo = _Repo();
      authBloc = _AuthBloc();
      when(() => authBloc.state).thenReturn(AuthInitial());
      when(
        () => repo.getAlerts(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
      when(
        () => repo.getAnalyticsList(childId: any(named: 'childId')),
      ).thenAnswer((_) async => []);
    });

    tearDown(() => homeBloc.close());

    Future<void> pump(WidgetTester tester) async {
      homeBloc = ParentHomeBloc(repo);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ParentHomeBloc>.value(value: homeBloc),
          ],
          child: const MaterialApp(
            locale: Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ParentHomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'should show children sync error and retry on refresh failure',
      (tester) async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
        await pump(tester);
        expect(
          find.text('Danh sách con có thể chưa được cập nhật.'),
          findsNothing,
        );

        // Kéo làm mới: GET children lỗi, các khối vẫn tải được
        when(
          () => repo.getChildren(),
        ).thenThrow(const NetworkFailure('offline'));
        homeBloc.add(const ParentHomeRefreshed());
        await tester.pumpAndSettle();
        expect(
          find.text('Danh sách con có thể chưa được cập nhật.'),
          findsOneWidget,
        );

        // Retry → sync được con mới, banner biến mất
        when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();

        expect(
          find.text('Danh sách con có thể chưa được cập nhật.'),
          findsNothing,
        );
        expect(
          (homeBloc.state as ParentHomeSuccess).children.map((c) => c.id),
          ['c1', 'c2'],
        );
      },
    );
  });
}
