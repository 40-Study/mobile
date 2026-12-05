import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/presentation/family/family_link_screen.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Repo extends Mock implements StudentRepository {}

const _request = ParentLinkRequestModel(
  id: 'r1',
  relationship: 'guardian',
  parent: LinkUserModel(
    id: 'p1',
    username: 'bo',
    fullName: 'Nguyễn Văn Bố',
    email: 'bo@x.vn',
  ),
);
const _parent = LinkedParentModel(
  id: 'p2',
  username: 'me',
  fullName: 'Trần Thị Mẹ',
);

void main() {
  group('FamilyLinkScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      GetIt.instance.registerSingleton<StudentRepository>(repo);
      when(
        () => repo.getIncomingLinkRequests(),
      ).thenAnswer((_) async => const Result.success([_request]));
      when(
        () => repo.getLinkedParents(),
      ).thenAnswer((_) async => const Result.success([_parent]));
    });

    tearDown(() => GetIt.instance.reset());

    Future<void> pump(
      WidgetTester tester, {
      Locale locale = const Locale('vi'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: const FamilyLinkScreen(),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'should keep request until server accepts then show linked parent',
      (tester) async {
        await mockNetworkImagesFor(() async {
          final completer = Completer<ApiResult<void>>();
          when(
            () => repo.respondLinkRequest('r1', accept: true),
          ).thenAnswer((_) => completer.future);
          await pump(tester);

          await tester.tap(find.text('Chấp nhận'));
          await tester.pump();
          // Đang chờ server: request vẫn hiện, nút bị khóa
          expect(find.text('Nguyễn Văn Bố'), findsOneWidget);
          final accept = tester.widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Chấp nhận'),
          );
          expect(accept.onPressed, isNull);
          await tester.tap(find.text('Từ chối'), warnIfMissed: false);

          when(
            () => repo.getIncomingLinkRequests(),
          ).thenAnswer((_) async => const Result.success([]));
          when(() => repo.getLinkedParents()).thenAnswer(
            (_) async => const Result.success([
              _parent,
              LinkedParentModel(
                id: 'p1',
                username: 'bo',
                fullName: 'Nguyễn Văn Bố',
              ),
            ]),
          );
          completer.complete(const Result.success(null));
          await tester.pumpAndSettle();

          verify(() => repo.respondLinkRequest('r1', accept: true)).called(1);
          verifyNever(() => repo.respondLinkRequest('r1', accept: false));
          expect(find.text('Chấp nhận'), findsNothing);
          expect(
            find.text('Đã xác nhận liên kết với phụ huynh.'),
            findsOneWidget,
          );
        });
      },
    );

    testWidgets('should show backend message when reject fails', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(() => repo.respondLinkRequest('r1', accept: false)).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(
              statusCode: 409,
              code: FamilyLinkErrorCode.parentRoleRevoked,
              message:
                  'Tài khoản gửi yêu cầu không còn là tài khoản phụ huynh, không thể xác nhận.',
            ),
          ),
        );
        await pump(tester);

        await tester.tap(find.text('Từ chối'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Tài khoản gửi yêu cầu không còn là tài khoản phụ huynh, không thể xác nhận.',
          ),
          findsOneWidget,
        );
      });
    });

    testWidgets('should unlink parent only after confirm', (tester) async {
      await mockNetworkImagesFor(() async {
        when(
          () => repo.unlinkParent('p2'),
        ).thenAnswer((_) async => const Result.success(null));
        await pump(tester);

        // Huỷ liên kết nay nằm trong sheet quyền (wireframe g1-perm)
        await tester.tap(find.byKey(const Key('family_link_parent_p2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('parent_perm_unlink')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
        verifyNever(() => repo.unlinkParent(any()));

        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([]));
        await tester.tap(find.byKey(const Key('family_link_parent_p2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('parent_perm_unlink')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Xác nhận'));
        await tester.pumpAndSettle();

        verify(() => repo.unlinkParent('p2')).called(1);
        expect(find.text('Trần Thị Mẹ'), findsNothing);
        expect(find.text('Đã huỷ liên kết với phụ huynh.'), findsOneWidget);
      });
    });

    testWidgets('should keep network cause when requests fail', (tester) async {
      DioException dio(DioExceptionType type) => DioException(
        requestOptions: RequestOptions(path: '/api/family/link-requests'),
        type: type,
      );
      await mockNetworkImagesFor(() async {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => Result.failure(
            familyLinkFailureFrom(dio(DioExceptionType.receiveTimeout)),
          ),
        );
        await pump(tester, locale: const Locale('en'));
        expect(
          find.text('The connection is too slow, please try again.'),
          findsOneWidget,
        );

        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => Result.failure(
            familyLinkFailureFrom(dio(DioExceptionType.badCertificate)),
          ),
        );
        await pump(tester);
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();
        expect(find.text('Chứng chỉ kết nối không hợp lệ'), findsOneWidget);
      });
    });

    testWidgets('should show section error with retry when requests fail', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => const Result.failure(NetworkFailure('Mất kết nối')),
        );
        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([]));
        await pump(tester);

        // Không được báo "Chưa có liên kết" khi list yêu cầu lỗi
        expect(find.text('Chưa có liên kết'), findsNothing);
        expect(
          find.byKey(const Key('family_link_pending_error')),
          findsOneWidget,
        );

        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([_request]));
        await tester.tap(find.text('Thử lại'));
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('family_link_pending_error')),
          findsNothing,
        );
        expect(find.text('Nguyễn Văn Bố'), findsOneWidget);
      });
    });

    testWidgets('should pull to refresh empty view to show new request', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getLinkedParents(),
        ).thenAnswer((_) async => const Result.success([]));
        await pump(tester);
        expect(find.text('Chưa có liên kết'), findsOneWidget);

        // Phụ huynh vừa gửi yêu cầu khi học sinh đang mở màn
        when(
          () => repo.getIncomingLinkRequests(),
        ).thenAnswer((_) async => const Result.success([_request]));
        await tester.fling(
          find.text('Chưa có liên kết'),
          const Offset(0, 400),
          1000,
        );
        await tester.pumpAndSettle();

        expect(find.text('Nguyễn Văn Bố'), findsOneWidget);
      });
    });

    testWidgets('should show date of birth entered by parent on request', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(() => repo.getIncomingLinkRequests()).thenAnswer(
          (_) async => const Result.success([
            ParentLinkRequestModel(
              id: 'r1',
              relationship: 'guardian',
              studentDateOfBirth: '2011-05-20',
              parent: LinkUserModel(id: 'p1', username: 'bo', email: 'bo@x.vn'),
            ),
          ]),
        );
        await pump(tester);

        final dob = tester.widget<Text>(
          find.byKey(const Key('family_link_request_dob_r1')),
        );
        expect(dob.data, contains('20/05/2011'));
      });
    });

    testWidgets('should hide unlink for student managed by parent', (
      tester,
    ) async {
      await mockNetworkImagesFor(() async {
        when(() => repo.getLinkedParents()).thenAnswer(
          (_) async => const Result.success([
            LinkedParentModel(
              id: 'p2',
              username: 'me',
              fullName: 'Trần Thị Mẹ',
              managedByParent: true,
            ),
          ]),
        );
        await pump(tester);

        expect(find.byKey(const Key('family_link_managed_p2')), findsOneWidget);
        // Lời giải thích nằm ở tooltip khoá; sheet quyền không có nút huỷ
        expect(
          find.byTooltip(
            'Bạn dưới 18 tuổi nên chỉ phụ huynh huỷ được liên kết.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('family_link_parent_p2')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('parent_perm_unlink')), findsNothing);
        expect(find.byIcon(Icons.link_off), findsNothing);
      });
    });
  });
}
