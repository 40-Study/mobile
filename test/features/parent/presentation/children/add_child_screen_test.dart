import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/presentation/children/add_child_screen.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';

class _Repo extends Mock implements ParentLinkRepository {}

const _pending = ParentLinkRequestModel(
  id: 'r1',
  studentEmail: 'pending@example.com',
  createdAt: '2026-11-20T10:00:00+07:00',
  // Dù payload lỡ có student, pending vẫn phải che
  student: LinkUserModel(id: 's1', username: 'hidden', fullName: 'Tên Bị Che'),
);
const _accepted = ParentLinkRequestModel(
  id: 'r2',
  status: 'accepted',
  studentEmail: 'an@example.com',
  respondedAt: '2026-11-21T10:00:00+07:00',
  student: LinkUserModel(id: 's2', username: 'an', fullName: 'Nguyễn An'),
);

void main() {
  group('AddChildScreen', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getSentRequests(),
      ).thenAnswer((_) async => const Result.success([_pending, _accepted]));
    });

    void stubCreate(
      Future<ApiResult<ParentLinkRequestModel?>> Function() answer,
    ) {
      when(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          message: any(named: 'message'),
        ),
      ).thenAnswer((_) => answer());
    }

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: AddChildScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('should hide pending student identity and show accepted name', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('pending@example.com'), findsOneWidget);
      expect(find.text('Tên Bị Che'), findsNothing);
      expect(find.text('Đang chờ con xác nhận'), findsOneWidget);
      expect(find.text('Nguyễn An'), findsOneWidget);
      expect(find.textContaining('Con đã xác nhận ngày'), findsOneWidget);
      // Chỉ pending mới có nút hủy
      expect(find.text('Huỷ yêu cầu'), findsOneWidget);
    });

    testWidgets('should block invalid email before calling API', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'not-an-email',
      );
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pump();

      expect(
        find.text('Vui lòng nhập đúng email tài khoản học sinh của con.'),
        findsOneWidget,
      );
      verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          message: any(named: 'message'),
        ),
      );
    });

    testWidgets('should show l10n 404 code message inline', (tester) async {
      stubCreate(
        () async => const Result.failure(
          ServerFailure(
            statusCode: 404,
            code: FamilyLinkErrorCode.studentNotFound,
            message: 'Không tìm thấy tài khoản học sinh với email này.',
          ),
        ),
      );
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'x@y.vn',
      );
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pumpAndSettle();

      // Code đã biết → câu l10n, không dùng message backend
      expect(
        find.text(
          'Không tìm thấy tài khoản học sinh với email này. Hãy kiểm tra lại email hoặc nhờ con đăng ký trước.',
        ),
        findsOneWidget,
      );
      // Giữ email để phụ huynh sửa lại
      expect(find.text('x@y.vn'), findsOneWidget);
    });

    testWidgets('should send once on double tap and clear form after success', (
      tester,
    ) async {
      final completer = Completer<ApiResult<ParentLinkRequestModel?>>();
      stubCreate(() => completer.future);
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'new@example.com',
      );
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pump();
      await tester.tap(
        find.byKey(const Key('link_child_submit')),
        warnIfMissed: false,
      );
      await tester.pump();

      completer.complete(const Result.success(null));
      await tester.pumpAndSettle();

      verify(
        () => repo.createRequest(
          studentEmail: 'new@example.com',
          relationship: 'parent',
          message: '',
        ),
      ).called(1);
      expect(find.text('new@example.com'), findsNothing);
      // Reload list từ server sau khi gửi
      verify(() => repo.getSentRequests()).called(2);
    });

    testWidgets('should cancel pending request only after confirm', (
      tester,
    ) async {
      when(
        () => repo.cancelRequest('r1'),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);

      await tester.tap(find.text('Huỷ yêu cầu'));
      await tester.pumpAndSettle();
      verifyNever(() => repo.cancelRequest(any()));

      await tester.tap(find.widgetWithText(FilledButton, 'Huỷ yêu cầu'));
      await tester.pumpAndSettle();

      verify(() => repo.cancelRequest('r1')).called(1);
      expect(find.text('Đã huỷ yêu cầu liên kết.'), findsOneWidget);
    });

    testWidgets(
      'should show reload error when list reload fails after cancel',
      (tester) async {
        when(
          () => repo.cancelRequest('r1'),
        ).thenAnswer((_) async => const Result.success(null));
        await pump(tester);
        expect(
          find.byKey(const Key('sent_requests_reload_error')),
          findsNothing,
        );

        when(() => repo.getSentRequests()).thenAnswer(
          (_) async => const Result.failure(NetworkFailure('Mất kết nối')),
        );
        await tester.tap(find.text('Huỷ yêu cầu'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Huỷ yêu cầu'));
        await tester.pumpAndSettle();

        // List cũ còn hiện nhưng phải báo lỗi tải lại + nút thử lại
        expect(
          find.byKey(const Key('sent_requests_reload_error')),
          findsOneWidget,
        );

        when(
          () => repo.getSentRequests(),
        ).thenAnswer((_) async => const Result.success([_accepted]));
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('sent_requests_reload_error')),
            matching: find.text('Thử lại'),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('sent_requests_reload_error')),
          findsNothing,
        );
        expect(find.text('Đang chờ con xác nhận'), findsNothing);
      },
    );
    testWidgets('should offer 3 relationships and send the selected one', (
      tester,
    ) async {
      stubCreate(() async => const Result.success(null));
      await pump(tester);

      await tester.tap(find.byKey(const Key('link_child_relationship')));
      await tester.pumpAndSettle();
      for (final label in ['Bố/Mẹ', 'Người giám hộ', 'Ông/Bà']) {
        expect(find.text(label), findsWidgets);
      }
      expect(find.text('Người thân'), findsNothing);
      await tester.tap(find.text('Người giám hộ').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        '  con@example.com ',
      );
      await tester.enterText(
        find.byKey(const Key('link_child_message')),
        'Mẹ đây',
      );
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pumpAndSettle();

      verify(
        () => repo.createRequest(
          studentEmail: 'con@example.com',
          relationship: 'guardian',
          message: 'Mẹ đây',
        ),
      ).called(1);
    });

    testWidgets('should cap message input at 500 characters', (tester) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_message')),
        'a' * 650,
      );
      await tester.pump();

      final field = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const Key('link_child_message')),
          matching: find.byType(EditableText),
        ),
      );
      expect(field.controller.text.length, kFamilyLinkMessageMaxLength);
      expect(find.text('500/500'), findsOneWidget);
    });
  });
}
