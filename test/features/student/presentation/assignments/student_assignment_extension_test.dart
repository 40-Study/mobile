import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/data/assignment_extension/assignment_extension_repository.dart';
import 'package:study/features/student/data/models/models.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/features/student/presentation/code_editor/code_editor_screen.dart';

class _Repo extends Mock implements AssignmentExtensionRepository {}

class _CodeRepo extends Mock implements CodeSubmissionRepository {}

final _now = DateTime(2026, 12, 4, 9);
final _due = DateTime(2026, 12, 5, 23, 59);

final _todo = StudentAssignment(
  id: 'a1',
  title: 'Vòng lặp lồng',
  dueDate: _due,
  endTime: _due,
);

StudentExtensionRequest _req(
  ExtensionRequestStatus status, {
  String? note,
  DateTime? approvedUntil,
}) => StudentExtensionRequest(
  id: 'e1',
  status: status,
  reason: 'Em bị sốt',
  createdAt: DateTime(2026, 12, 4, 21, 30),
  requestedUntil: DateTime(2026, 12, 7, 23, 59),
  reviewNote: note,
  approvedUntil: approvedUntil,
);

void main() {
  late _Repo repo;

  setUpAll(() => registerFallbackValue(DateTime(2000)));

  setUp(() {
    repo = _Repo();
    when(
      () => repo.list(any()),
    ).thenAnswer((_) async => const Result.success([]));
  });

  Future<void> pump(
    WidgetTester tester,
    StudentAssignment a, {
    Locale locale = const Locale('vi'),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: StudentAssignmentDetailScreen(
          assignment: a,
          now: _now,
          extensionRepository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final button = find.byKey(const Key('assignment_detail_request_extension'));
  final status = find.byKey(const Key('assignment_detail_extension_status'));

  group('StudentAssignmentDetailScreen extension', () {
    testWidgets('should offer the button when no request was sent', (
      tester,
    ) async {
      await pump(tester, _todo);

      verify(() => repo.list('a1')).called(1);
      expect(button, findsOneWidget);
      expect(find.text('Xin gia hạn'), findsOneWidget);
      expect(status, findsNothing);
    });

    testWidgets('should not ask the server once the work is submitted', (
      tester,
    ) async {
      await pump(
        tester,
        StudentAssignment(
          id: 'a1',
          title: 'Đã nộp',
          dueDate: _due,
          endTime: _due,
          submission: const StudentAssignmentSubmission(
            id: 's1',
            isGraded: false,
          ),
        ),
      );

      verifyNever(() => repo.list(any()));
      expect(button, findsNothing);
    });

    testWidgets('should hide the button after the 30-day window', (
      tester,
    ) async {
      final old = _now.subtract(const Duration(days: 31));
      await pump(
        tester,
        StudentAssignment(id: 'a1', title: 'Cũ', dueDate: old, endTime: old),
      );

      verifyNever(() => repo.list(any()));
      expect(button, findsNothing);
    });

    testWidgets('should show a pending request and hide the button', (
      tester,
    ) async {
      when(() => repo.list(any())).thenAnswer(
        (_) async => Result.success([_req(ExtensionRequestStatus.pending)]),
      );
      await pump(tester, _todo);

      expect(button, findsNothing);
      expect(find.text('Đang chờ duyệt gia hạn'), findsOneWidget);
      expect(
        find.text('Xin đến 23:59 07/12/2026 · gửi lúc 21:30 04/12/2026'),
        findsOneWidget,
      );
    });

    testWidgets('should show the approved due date with the chip', (
      tester,
    ) async {
      final until = DateTime(2026, 12, 7, 23, 59);
      when(() => repo.list(any())).thenAnswer(
        (_) async => Result.success([
          _req(ExtensionRequestStatus.approved, approvedUntil: until),
        ]),
      );
      await pump(tester, _todo);

      expect(button, findsNothing);
      expect(find.text('Hạn nộp: 23:59 07/12/2026'), findsOneWidget);
      expect(
        find.byKey(const Key('assignment_detail_extended')),
        findsOneWidget,
      );
      expect(find.text('Đã được gia hạn'), findsOneWidget);
    });

    testWidgets('closed code hides solve despite a future deadline', (
      tester,
    ) async {
      await pump(
        tester,
        StudentAssignment(
          id: 'a1',
          title: 'Closed code',
          dueDate: _due,
          endTime: _due,
          closedAt: _now,
          languages: const ['python'],
        ),
      );
      expect(find.byKey(const Key('assignment_detail_solve')), findsNothing);
      expect(find.text('Đã đóng'), findsOneWidget);
    });

    testWidgets(
      'fresh active approval reopens closed work without shortening future deadline',
      (tester) async {
        when(() => repo.list(any())).thenAnswer(
          (_) async => Result.success([
            _req(
              ExtensionRequestStatus.approved,
              approvedUntil: _now.add(const Duration(hours: 2)),
            ),
          ]),
        );
        await pump(
          tester,
          StudentAssignment(
            id: 'a1',
            title: 'Closed code',
            dueDate: _due,
            endTime: _due,
            closedAt: _now,
            languages: const ['python'],
          ),
        );
        expect(
          find.byKey(const Key('assignment_detail_solve')),
          findsOneWidget,
        );
        expect(find.text('Hạn nộp: 23:59 05/12/2026'), findsOneWidget);
      },
    );

    testWidgets(
      'approved extension reopens stale code with the new editor deadline',
      (tester) async {
        final codeRepo = _CodeRepo();
        when(
          () => codeRepo.loadDraft(const AssignmentCodeTarget('a1')),
        ).thenAnswer((_) async => null);
        when(
          () => codeRepo.assignmentSamples('a1'),
        ).thenAnswer((_) async => const Result.success([]));
        diContainer.registerSingleton<CodeSubmissionRepository>(codeRepo);
        addTearDown(() => diContainer.unregister<CodeSubmissionRepository>());
        final original = _now.subtract(const Duration(days: 1));
        final until = _now.add(const Duration(days: 2));
        when(() => repo.list(any())).thenAnswer(
          (_) async => Result.success([
            _req(ExtensionRequestStatus.approved, approvedUntil: until),
          ]),
        );
        await pump(
          tester,
          StudentAssignment(
            id: 'a1',
            title: 'Expired code',
            dueDate: original,
            endTime: original,
            languages: const ['python3'],
          ),
        );
        final solve = find.byKey(const Key('assignment_detail_solve'));
        expect(solve, findsOneWidget);
        final chip = find.byKey(const Key('assignment_detail_status'));
        expect(
          find.descendant(of: chip, matching: find.text('Cần làm')),
          findsOneWidget,
        );
        await tester.tap(solve);
        await tester.pumpAndSettle();
        expect(
          tester.widget<CodeEditorScreen>(find.byType(CodeEditorScreen)).dueAt,
          until,
        );
      },
    );

    testWidgets('should show the teacher note and allow a new request', (
      tester,
    ) async {
      when(() => repo.list(any())).thenAnswer(
        (_) async => Result.success([
          _req(ExtensionRequestStatus.rejected, note: 'Cố nộp đúng hạn nhé.'),
        ]),
      );
      await pump(tester, _todo);

      expect(find.text('Không được gia hạn'), findsOneWidget);
      expect(
        find.text('"Cố nộp đúng hạn nhé." · Bạn có thể gửi lại.'),
        findsOneWidget,
      );
      expect(button, findsOneWidget);
    });

    testWidgets('should hide the button when loading requests fails', (
      tester,
    ) async {
      when(() => repo.list(any())).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 500)),
      );
      await pump(tester, _todo);

      expect(button, findsNothing);
    });
  });

  group('Extension sheet', () {
    Future<void> openSheet(WidgetTester tester) async {
      await pump(tester, _todo);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    testWidgets('should require a reason before sending', (tester) async {
      await openSheet(tester);

      expect(find.text('Hạn hiện tại: 23:59 05/12/2026'), findsOneWidget);
      await tester.tap(find.byKey(const Key('extension_send')));
      await tester.pumpAndSettle();

      expect(find.text('Nhập lý do xin gia hạn'), findsOneWidget);
      verifyNever(
        () => repo.create(
          any(),
          reason: any(named: 'reason'),
          until: any(named: 'until'),
        ),
      );
    });

    testWidgets('should send reason and default date then show pending', (
      tester,
    ) async {
      when(
        () => repo.create(
          any(),
          reason: any(named: 'reason'),
          until: any(named: 'until'),
        ),
      ).thenAnswer(
        (_) async => Result.success(_req(ExtensionRequestStatus.pending)),
      );
      await openSheet(tester);

      // Mặc định: một ngày sau hạn hiện tại
      expect(find.text('23:59 06/12/2026'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('extension_reason_field')),
        'Em bị sốt',
      );
      await tester.tap(find.byKey(const Key('extension_send')));
      await tester.pumpAndSettle();

      verify(
        () => repo.create(
          'a1',
          reason: 'Em bị sốt',
          until: DateTime(2026, 12, 6, 23, 59),
        ),
      ).called(1);
      expect(find.text('Đã gửi yêu cầu gia hạn'), findsOneWidget);
      expect(find.text('Đang chờ duyệt gia hạn'), findsOneWidget);
      expect(button, findsNothing);
    });

    testWidgets('should show server limit errors under the date', (
      tester,
    ) async {
      when(
        () => repo.create(
          any(),
          reason: any(named: 'reason'),
          until: any(named: 'until'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: ExtensionErrorCode.tooLong, statusCode: 400),
        ),
      );
      await openSheet(tester);
      await tester.enterText(
        find.byKey(const Key('extension_reason_field')),
        'Lý do',
      );
      await tester.tap(find.byKey(const Key('extension_send')));
      await tester.pumpAndSettle();

      expect(
        find.text('Chỉ được gia hạn tối đa 30 ngày sau hạn hiện tại'),
        findsOneWidget,
      );
      // Sheet vẫn mở để sửa
      expect(find.byKey(const Key('extension_send')), findsOneWidget);
    });

    testWidgets('should reload status when a pending request exists', (
      tester,
    ) async {
      when(
        () => repo.create(
          any(),
          reason: any(named: 'reason'),
          until: any(named: 'until'),
        ),
      ).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(code: ExtensionErrorCode.exists, statusCode: 409),
        ),
      );
      await openSheet(tester);
      when(() => repo.list(any())).thenAnswer(
        (_) async => Result.success([_req(ExtensionRequestStatus.pending)]),
      );
      await tester.enterText(
        find.byKey(const Key('extension_reason_field')),
        'Lý do',
      );
      await tester.tap(find.byKey(const Key('extension_send')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('extension_submit_error')), findsOneWidget);
      expect(
        find.text('Bạn đã có một yêu cầu đang chờ duyệt cho bài này'),
        findsOneWidget,
      );
      verify(() => repo.list('a1')).called(2);
    });

    testWidgets('should render English on en', (tester) async {
      await pump(tester, _todo, locale: const Locale('en'));
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text('Request an extension'), findsOneWidget);
      expect(
        find.text('Up to 30 days after the current due date'),
        findsOneWidget,
      );
    });
  });
}
