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

// Date picker mở sẵn ở ngày này (12 năm trước); bấm OK là chọn nó
String _pickedDob() {
  final now = DateTime.now();
  final d = DateTime(now.year - 12, now.month, now.day);
  String two(int v) => v.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

Future<void> _pickDob(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('link_child_dob')));
  await tester.pumpAndSettle();
  final ok = MaterialLocalizations.of(
    tester.element(find.byType(DatePickerDialog)),
  ).okButtonLabel;
  await tester.tap(find.text(ok));
  await tester.pumpAndSettle();
}

void main() {
  group('AddChildScreen', () {
    late _Repo repo;
    bool? popped;

    setUp(() {
      popped = null;
      repo = _Repo();
    });

    void stubCreate(
      Future<ApiResult<ParentLinkRequestModel?>> Function() answer,
    ) {
      when(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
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
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async =>
                    popped = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => AddChildScreen(repository: repo),
                      ),
                    ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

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
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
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
      await _pickDob(tester);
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

    testWidgets('should show rate limit note and stay on form', (tester) async {
      stubCreate(
        () async => const Result.failure(ServerFailure(statusCode: 429)),
      );
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'x@y.vn',
      );
      await _pickDob(tester);
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('link_child_error')),
          matching: find.text(
            'Bạn đã gửi quá nhiều yêu cầu liên kết. Vui lòng thử lại sau.',
          ),
        ),
        findsOneWidget,
      );
      expect(popped, isNull);
    });

    testWidgets('should send once on double tap and pop after success', (
      tester,
    ) async {
      final completer = Completer<ApiResult<ParentLinkRequestModel?>>();
      stubCreate(() => completer.future);
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'new@example.com',
      );
      await _pickDob(tester);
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
          studentDateOfBirth: _pickedDob(),
          message: '',
        ),
      ).called(1);
      // Gửi xong → về màn trước với kết quả true, không GET lại list
      expect(find.byKey(const Key('link_child_email')), findsNothing);
      expect(popped, isTrue);
      verifyNever(() => repo.getSentRequests());
    });

    testWidgets('should offer 3 relationships and send the selected one', (
      tester,
    ) async {
      stubCreate(() async => const Result.success(null));
      await pump(tester);

      for (final label in ['Bố/Mẹ', 'Người giám hộ', 'Ông/Bà']) {
        expect(find.widgetWithText(ChoiceChip, label), findsOneWidget);
      }
      expect(find.text('Người thân'), findsNothing);
      await tester.tap(
        find.byKey(const Key('link_child_relationship_guardian')),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        '  con@example.com ',
      );
      await _pickDob(tester);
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
          studentDateOfBirth: _pickedDob(),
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

    testWidgets('should require date of birth before calling API', (
      tester,
    ) async {
      await pump(tester);

      await tester.enterText(
        find.byKey(const Key('link_child_email')),
        'con@example.com',
      );
      await tester.tap(find.byKey(const Key('link_child_submit')));
      await tester.pump();

      expect(find.text('Vui lòng chọn ngày sinh của con.'), findsOneWidget);
      verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      );
    });
  });
}
