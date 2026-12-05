import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:retrofit/retrofit.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/data/last_accessed_course_storage.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/course/data/course_api_client.dart';
import 'package:study/features/student/bloc/family_link/family_link_cubit.dart';
import 'package:study/features/student/bloc/family_link/family_link_state.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/data/quiz_result_storage.dart';
import 'package:study/features/student/data/student_api_client.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/features/student/repository/student_repository_impl.dart';

class _Repo extends Mock implements StudentRepository {}

class _Api extends Mock implements StudentApiClient {}

class _CourseApi extends Mock implements CourseApiClient {}

class _Auth extends Mock implements AuthRepository {}

class _LastAccessed extends Mock implements LastAccessedCourseStorage {}

const _ha = LinkedParentModel(
  id: 'p1',
  username: 'ha',
  fullName: 'Nguyễn Thu Hà',
  linkedAt: '2026-09-12T08:00:00Z',
  canViewAttendance: false,
);

void _stubUpdate(
  _Repo repo,
  Future<ApiResult<LinkedParentModel>> Function() f,
) {
  when(
    () => repo.updateParentPermissions(
      any(),
      canViewProgress: any(named: 'canViewProgress'),
      canViewGrades: any(named: 'canViewGrades'),
      canViewAttendance: any(named: 'canViewAttendance'),
    ),
  ).thenAnswer((_) => f());
}

void main() {
  late _Repo repo;

  setUp(() {
    repo = _Repo();
    when(
      () => repo.getIncomingLinkRequests(),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => repo.getLinkedParents(),
    ).thenAnswer((_) async => const Result.success([_ha]));
  });

  group('LinkedParentModel', () {
    test('should read the three view flags, default on when missing', () {
      final p = LinkedParentModel.fromJson({
        'id': 'p1',
        'email': 'ha@x.vn',
        'relationship': 'parent',
        'can_view_progress': true,
        'can_view_grades': false,
        'can_view_attendance': false,
        'managed_by_parent': true,
      });
      expect(p.canViewProgress, isTrue);
      expect(p.canViewGrades, isFalse);
      expect(p.canViewAttendance, isFalse);
      expect(p.managedByParent, isTrue);

      final old = LinkedParentModel.fromJson({'id': 'p2'});
      expect(
        [old.canViewProgress, old.canViewGrades, old.canViewAttendance],
        [true, true, true],
      );
    });
  });

  group('StudentRepositoryImpl.updateParentPermissions', () {
    test('should PATCH only the given flags and parse data', () async {
      final api = _Api();
      when(() => api.updateParentPermissions(any(), any())).thenAnswer(
        (_) async => HttpResponse<dynamic>({
          'message': 'ok',
          'data': {'id': 'p1', 'can_view_grades': false},
        }, Response(requestOptions: RequestOptions(), statusCode: 200)),
      );
      final impl = StudentRepositoryImpl(
        studentApi: api,
        courseApi: _CourseApi(),
        authRepository: _Auth(),
        lastAccessedStorage: _LastAccessed(),
        quizResultStorage: QuizResultStorage(),
      );

      final result = await impl.updateParentPermissions(
        'p1',
        canViewGrades: false,
      );

      verify(
        () => api.updateParentPermissions('p1', {'can_view_grades': false}),
      ).called(1);
      expect(result.valueOrNull?.canViewGrades, isFalse);
    });
  });

  group('FamilyLinkCubit.updatePermissions', () {
    test('should not call the server when nothing changed', () async {
      final cubit = FamilyLinkCubit(repo);
      await cubit.load();

      expect(await cubit.updatePermissions('p1'), isNull);
      verifyNever(
        () => repo.updateParentPermissions(
          any(),
          canViewProgress: any(named: 'canViewProgress'),
          canViewGrades: any(named: 'canViewGrades'),
          canViewAttendance: any(named: 'canViewAttendance'),
        ),
      );
    });

    test('should replace the parent row with the server copy', () async {
      _stubUpdate(
        repo,
        () async => const Result.success(
          LinkedParentModel(id: 'p1', username: 'ha', canViewGrades: false),
        ),
      );
      final cubit = FamilyLinkCubit(repo);
      await cubit.load();

      expect(await cubit.updatePermissions('p1', canViewGrades: false), isNull);

      final state = cubit.state as FamilyLinkSuccess;
      expect(state.linkedParents.single.canViewGrades, isFalse);
      expect(state.updatingParentId, isNull);
      expect(state.notice?.type, FamilyLinkNoticeType.permissionsSaved);
      verify(
        () => repo.updateParentPermissions(
          'p1',
          canViewProgress: null,
          canViewGrades: false,
          canViewAttendance: null,
        ),
      ).called(1);
    });

    test('should keep the list and return the failure on minor lock', () async {
      _stubUpdate(
        repo,
        () async => const Result.failure(
          ServerFailure(
            code: FamilyLinkErrorCode.minorPermissionsLocked,
            statusCode: 403,
          ),
        ),
      );
      final cubit = FamilyLinkCubit(repo);
      await cubit.load();

      final failure = await cubit.updatePermissions(
        'p1',
        canViewProgress: false,
      );

      expect(failure?.code, FamilyLinkErrorCode.minorPermissionsLocked);
      final state = cubit.state as FamilyLinkSuccess;
      expect(state.linkedParents.single, _ha);
      expect(state.isResponding, isFalse);
    });
  });

  group('FamilyLinkScreen permissions sheet', () {
    setUp(() => GetIt.instance.registerSingleton<StudentRepository>(repo));
    tearDown(() => GetIt.instance.reset());

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: FamilyLinkScreen(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('family_link_parent_p1')));
      await tester.pumpAndSettle();
    }

    bool switchValue(WidgetTester tester, String key) =>
        tester.widget<SwitchListTile>(find.byKey(Key(key))).value;

    testWidgets('should summarize permissions on the parent row', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        await pump(tester);
        expect(find.text('Bố/Mẹ · xem tiến độ, điểm'), findsOneWidget);
      });
    });

    testWidgets('should send only the changed switch and close', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        _stubUpdate(
          repo,
          () async => Result.success(_ha.copyWith(canViewAttendance: true)),
        );
        await pump(tester);
        await openSheet(tester);

        expect(find.text('Bố/Mẹ · liên kết từ 12/09/2026'), findsOneWidget);
        expect(switchValue(tester, 'parent_perm_attendance'), isFalse);
        await tester.tap(find.byKey(const Key('parent_perm_attendance')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('parent_perm_save')));
        await tester.pumpAndSettle();

        verify(
          () => repo.updateParentPermissions(
            'p1',
            canViewProgress: null,
            canViewGrades: null,
            canViewAttendance: true,
          ),
        ).called(1);
        expect(find.byKey(const Key('parent_perm_save')), findsNothing);
        expect(find.text('Đã lưu quyền xem của phụ huynh.'), findsOneWidget);
        expect(
          find.text('Bố/Mẹ · xem tiến độ, điểm, điểm danh'),
          findsOneWidget,
        );
      });
    });

    testWidgets('should save nothing when no switch changed', (tester) async {
      await mockNetworkImagesFor(() async {
        await pump(tester);
        await openSheet(tester);
        await tester.tap(find.byKey(const Key('parent_perm_save')));
        await tester.pumpAndSettle();

        verifyNever(
          () => repo.updateParentPermissions(
            any(),
            canViewProgress: any(named: 'canViewProgress'),
            canViewGrades: any(named: 'canViewGrades'),
            canViewAttendance: any(named: 'canViewAttendance'),
          ),
        );
        expect(find.byKey(const Key('parent_perm_save')), findsNothing);
      });
    });

    testWidgets('should reset switches and explain when server locks', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        _stubUpdate(
          repo,
          () async => const Result.failure(
            ServerFailure(
              code: FamilyLinkErrorCode.minorPermissionsLocked,
              statusCode: 403,
            ),
          ),
        );
        await pump(tester);
        await openSheet(tester);

        await tester.tap(find.byKey(const Key('parent_perm_grades')));
        await tester.pump();
        expect(switchValue(tester, 'parent_perm_grades'), isFalse);
        await tester.tap(find.byKey(const Key('parent_perm_save')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('parent_perm_error')), findsOneWidget);
        expect(switchValue(tester, 'parent_perm_grades'), isTrue);
      });
    });

    testWidgets('should lock on switches for a minor and hide unlink', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(() => repo.getLinkedParents()).thenAnswer(
          (_) async => Result.success([_ha.copyWith(managedByParent: true)]),
        );
        await pump(tester);
        await openSheet(tester);

        SwitchListTile tile(String key) =>
            tester.widget<SwitchListTile>(find.byKey(Key(key)));
        expect(tile('parent_perm_progress').onChanged, isNull);
        expect(tile('parent_perm_grades').onChanged, isNull);
        // Quyền đang tắt vẫn bật thêm được
        expect(tile('parent_perm_attendance').onChanged, isNotNull);
        expect(find.byKey(const Key('parent_perm_minor_note')), findsOneWidget);
        expect(find.byKey(const Key('parent_perm_unlink')), findsNothing);
        expect(find.byKey(const Key('parent_perm_close')), findsOneWidget);
      });
    });
  });
}
