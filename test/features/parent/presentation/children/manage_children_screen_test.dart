import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

class _Auth extends Mock implements AuthRepository {}

class _LinkRepo extends Mock implements ParentLinkRepository {}

const _an = UserModel(id: 'c1', email: 'an@example.com', fullName: 'Nguyễn An');
const _pending = ParentLinkRequestModel(
  id: 'r1',
  studentEmail: 'pending@example.com',
  // Dù payload lỡ có student, pending vẫn phải che
  student: LinkUserModel(id: 's1', username: 'hidden', fullName: 'Tên Bị Che'),
);
const _accepted = ParentLinkRequestModel(
  id: 'r2',
  status: 'accepted',
  studentEmail: 'an@example.com',
  student: LinkUserModel(id: 's2', username: 'an', fullName: 'Nguyễn An'),
);
const _binh = UserModel(
  id: 'c2',
  email: 'binh@example.com',
  fullName: 'Trần Bình',
);

void main() {
  group('ManageChildrenScreen', () {
    late _Auth auth;
    late _LinkRepo linkRepo;

    setUp(() {
      auth = _Auth();
      linkRepo = _LinkRepo();
      when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]);
      when(
        () => linkRepo.getSentRequests(),
      ).thenAnswer((_) async => const Result.success([_pending, _accepted]));
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider<AuthRepository>.value(
          value: auth,
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ManageChildrenScreen(linkRepository: linkRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // Huỷ liên kết nằm ở Chi tiết con
    Future<void> openDetail(WidgetTester tester, String id) async {
      await tester.tap(find.byKey(Key('child_card_$id')));
      await tester.pumpAndSettle();
    }

    Future<void> tapUnlinkAndConfirm(WidgetTester tester, String id) async {
      await openDetail(tester, id);
      await tester.tap(find.byKey(Key('unlink_child_$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_confirm')));
      await tester.pump();
    }

    testWidgets('should not call API when confirm dialog is dismissed', (
      tester,
    ) async {
      await pump(tester);

      await openDetail(tester, 'c1');
      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pumpAndSettle();
      expect(find.text('Huỷ liên kết với con?'), findsOneWidget);
      await tester.tap(find.text('Không'));
      await tester.pumpAndSettle();

      verifyNever(() => linkRepo.unlinkChild(any()));
      expect(find.text('Nguyễn An'), findsWidgets);
    });

    testWidgets('should unlink then reload children from server', (
      tester,
    ) async {
      when(
        () => linkRepo.unlinkChild('c1'),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);
      // Server sau unlink chỉ còn Bình
      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      verify(() => linkRepo.unlinkChild('c1')).called(1);
      verify(() => auth.getChildren()).called(2);
      expect(find.text('Nguyễn An'), findsNothing);
      expect(find.text('Trần Bình'), findsOneWidget);
      expect(find.text('Đã huỷ liên kết với con.'), findsOneWidget);
    });

    testWidgets('should keep child and show backend error on failure', (
      tester,
    ) async {
      when(() => linkRepo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(
            code: 'INVALID_ID',
            statusCode: 400,
            message: 'Mã không hợp lệ.',
          ),
        ),
      );
      await pump(tester);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      // Lỗi → ở lại Chi tiết con
      expect(find.byKey(const Key('unlink_child_c1')), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
      expect(find.text('Mã không hợp lệ.'), findsOneWidget);
      // Không reload khi server chưa gỡ liên kết
      verify(() => auth.getChildren()).called(1);
    });

    testWidgets('should map LINK_NOT_FOUND and resync list', (tester) async {
      when(() => linkRepo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(
            code: FamilyLinkErrorCode.linkNotFound,
            statusCode: 404,
          ),
        ),
      );
      await pump(tester);
      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      expect(
        find.text('Không tìm thấy liên kết đang hoạt động.'),
        findsOneWidget,
      );
      expect(find.text('Nguyễn An'), findsNothing);
    });

    testWidgets('should block unlink tap and back while request is pending', (
      tester,
    ) async {
      final completer = Completer<ApiResult<void>>();
      when(
        () => linkRepo.unlinkChild(any()),
      ).thenAnswer((_) => completer.future);
      await pump(tester);

      await tapUnlinkAndConfirm(tester, 'c1');
      // Chờ sheet đóng xong; spinner chặn pumpAndSettle
      await tester.pump(const Duration(milliseconds: 500));

      // Dòng huỷ liên kết đang chạy → không bấm lại được
      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Huỷ liên kết với con?'), findsNothing);
      // Back bị chặn tới khi DELETE xong
      await tester.tap(find.byType(BackButton));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byKey(const Key('unlink_child_c1')), findsOneWidget);

      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);
      completer.complete(const Result.success(null));
      await tester.pumpAndSettle();
      verify(() => linkRepo.unlinkChild('c1')).called(1);
      // Xong → tự về danh sách đã reload
      expect(find.byKey(const Key('child_card_c1')), findsNothing);
      expect(find.byKey(const Key('child_card_c2')), findsOneWidget);
    });

    testWidgets('should show only pending sent requests and hide identity', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Yêu cầu'), findsOneWidget);
      expect(find.text('pending@example.com'), findsOneWidget);
      expect(find.text('Tên Bị Che'), findsNothing);
      // Yêu cầu đã xử lý không còn hiện ở đây
      expect(find.text('an@example.com'), findsOneWidget);
      expect(find.byKey(const Key('sent_request_r2')), findsNothing);
      expect(find.text('Huỷ yêu cầu'), findsOneWidget);
    });

    testWidgets('should keep rejected request and resend it', (tester) async {
      const rejected = ParentLinkRequestModel(
        id: 'r3',
        status: 'rejected',
        relationship: 'guardian',
        studentEmail: 'ngoc@example.com',
        studentDateOfBirth: '2012-03-04',
        respondedAt: '2026-11-28T03:00:00Z',
        student: LinkUserModel(
          id: 's3',
          username: 'ngoc',
          fullName: 'Bảo Ngọc',
        ),
      );
      // Yêu cầu cũ hơn cùng email bị ẩn, chỉ giữ cái mới nhất
      const olderCancelled = ParentLinkRequestModel(
        id: 'r4',
        status: 'cancelled',
        studentEmail: 'ngoc@example.com',
      );
      when(() => linkRepo.getSentRequests()).thenAnswer(
        (_) async => const Result.success([rejected, olderCancelled]),
      );
      when(
        () => linkRepo.createRequest(
          studentEmail: 'ngoc@example.com',
          relationship: 'guardian',
          studentDateOfBirth: '2012-03-04',
        ),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);

      expect(find.text('Bảo Ngọc'), findsOneWidget);
      expect(find.text('Bị từ chối 28/11'), findsOneWidget);
      expect(find.byKey(const Key('sent_request_r4')), findsNothing);

      await tester.tap(find.byKey(const Key('sent_request_resend_r3')));
      await tester.pumpAndSettle();

      verify(
        () => linkRepo.createRequest(
          studentEmail: 'ngoc@example.com',
          relationship: 'guardian',
          studentDateOfBirth: '2012-03-04',
        ),
      ).called(1);
      expect(
        find.text('Đã gửi yêu cầu liên kết. Con cần đăng nhập và xác nhận.'),
        findsWidgets,
      );
    });

    testWidgets('should cancel pending request only after confirm', (
      tester,
    ) async {
      when(
        () => linkRepo.cancelRequest('r1'),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);

      await tester.tap(find.text('Huỷ yêu cầu'));
      await tester.pumpAndSettle();
      verifyNever(() => linkRepo.cancelRequest(any()));

      when(
        () => linkRepo.getSentRequests(),
      ).thenAnswer((_) async => const Result.success([_accepted]));
      await tester.tap(find.byKey(const Key('sent_request_cancel_confirm')));
      await tester.pumpAndSettle();

      verify(() => linkRepo.cancelRequest('r1')).called(1);
      expect(find.text('Đã huỷ yêu cầu liên kết.'), findsOneWidget);
      expect(find.text('pending@example.com'), findsNothing);
    });

    testWidgets('should show reload error and retry sent requests', (
      tester,
    ) async {
      when(() => linkRepo.getSentRequests()).thenAnswer(
        (_) async => const Result.failure(NetworkFailure('Mất kết nối')),
      );
      await pump(tester);
      expect(
        find.byKey(const Key('sent_requests_reload_error')),
        findsOneWidget,
      );

      when(
        () => linkRepo.getSentRequests(),
      ).thenAnswer((_) async => const Result.success([_pending]));
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('sent_requests_reload_error')),
          matching: find.text('Thử lại'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sent_requests_reload_error')), findsNothing);
      expect(find.text('pending@example.com'), findsOneWidget);
    });

    testWidgets('should show sent note after link screen returns', (
      tester,
    ) async {
      when(
        () => linkRepo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);
      expect(find.byKey(const Key('manage_children_sent_note')), findsNothing);

      await tester.tap(find.byKey(const Key('manage_children_add')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'new@example.com',
      );
      // Ngày sinh bắt buộc: mở date picker, bấm OK chọn ngày mặc định
      await tester.tap(find.byKey(const Key('link_child_dob')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(
          MaterialLocalizations.of(
            tester.element(find.byType(DatePickerDialog)),
          ).okButtonLabel,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pumpAndSettle();

      // Gửi xong về list: dòng báo xanh + reload yêu cầu đã gửi
      expect(find.byKey(const Key('link_child_email')), findsNothing);
      expect(
        find.byKey(const Key('manage_children_sent_note')),
        findsOneWidget,
      );
      verify(() => linkRepo.getSentRequests()).called(2);
    });
  });
}
