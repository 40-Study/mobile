import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/l10n/app_localizations.dart';

class _Learning extends Mock implements ParentLearningRepository {}

class _Absence extends Mock implements ChildAbsenceRepository {}

class _Messages extends Mock implements MessagesRepository {}

const _child = '11111111-1111-4111-8111-111111111111';
const _session = '22222222-2222-4222-8222-222222222222';
const _class = '33333333-3333-4333-8333-333333333333';
const _teacher = '44444444-4444-4444-8444-444444444444';

const _leaveKey = Key('session_request_leave');
const _chatKey = Key('session_message_teacher');

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

ParentScheduleSession _realSession({
  required DateTime start,
  ParentSessionStatus status = ParentSessionStatus.upcoming,
  String? instructorId,
  String instructorName = 'Cô Lan',
}) => ParentScheduleSession(
  id: _session,
  childId: _child,
  childName: 'An',
  childInitial: 'A',
  childBadgeColor: Colors.blue,
  subjectName: 'Toán',
  lessonTopic: 'Phương trình',
  startTime: start,
  endTime: start.add(const Duration(minutes: 90)),
  instructorId: instructorId,
  instructorName: instructorName,
  status: status,
  classId: _class,
);

ParentClassDetailModel _classDetail() => const ParentClassDetailModel(
  classId: _class,
  className: 'Toán',
  childName: '',
  childId: _child,
  semester: '',
  teacherName: 'Cô Lan',
  teacherTitle: '',
  teacherInitials: 'CL',
  scheduleFixed: '',
  roomOrPlatform: '',
  completedSessions: 0,
  totalSessions: 0,
  attendanceRatePercent: null,
  averageGrade: null,
  lessons: [],
  instructorId: _teacher,
);

void main() {
  group('ParentSessionDetailScreen', () {
    testWidgets(
      'should name session child when shell has another child selected',
      (tester) async {
        const otherChild = '66666666-6666-4666-8666-666666666666';
        final scope = ParentChildScopeCubit()
          ..childrenLoaded([
            FamilyScopeChild.sample(id: _child, name: 'An'),
            FamilyScopeChild.sample(id: otherChild, name: 'Bình'),
          ])
          ..childSelected(otherChild);
        addTearDown(scope.close);
        await tester.pumpWidget(
          _app(
            BlocProvider.value(
              value: scope,
              child: ParentSessionDetailScreen(
                session: _realSession(
                  start: DateTime.now().add(const Duration(days: 2)),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('An'), findsOneWidget);
        expect(scope.state.selectedChildId, otherChild);
      },
    );

    testWidgets('should not show unavailable placeholder actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          ParentSessionDetailScreen(
            session: ParentScheduleSession(
              id: 's1',
              childId: 'c1',
              childName: 'An',
              childInitial: 'A',
              childBadgeColor: Colors.blue,
              subjectName: 'Toán',
              lessonTopic: 'Phương trình',
              startTime: DateTime(2026, 11, 28, 18),
              endTime: DateTime(2026, 11, 28, 19, 30),
              instructorName: 'Cô Lan',
              status: ParentSessionStatus.upcoming,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phương trình'), findsOneWidget);
      expect(find.text('Sắp học'), findsOneWidget);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
    });

    testWidgets('should not show demo results for real child named Minh', (
      tester,
    ) async {
      final start = DateTime.now().subtract(const Duration(days: 1));
      await tester.pumpWidget(
        _app(
          ParentSessionDetailScreen(
            session: ParentScheduleSession(
              id: _session,
              childId: _child,
              childName: 'Minh',
              childInitial: 'M',
              childBadgeColor: Colors.blue,
              subjectName: 'Toán',
              lessonTopic: 'Phương trình',
              startTime: start,
              endTime: start.add(const Duration(minutes: 90)),
              instructorName: 'Cô Lan',
              status: ParentSessionStatus.completed,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tab kết quả mở sẵn với buổi đã xong
      expect(find.textContaining('HS-10294'), findsNothing);
      expect(find.text('3/5'), findsNothing);
      expect(find.textContaining('Bộ môn Toán'), findsNothing);
      expect(find.textContaining('Rút gọn phân số'), findsNothing);
      expect(find.textContaining('Hạn chót'), findsNothing);
    });

    group('session actions', () {
      late _Learning learning;
      late _Absence absence;

      setUp(() {
        learning = _Learning();
        absence = _Absence();
        when(
          () => learning.getClassDetail(_class, childId: _child),
        ).thenAnswer((_) async => _classDetail());
        for (final status in const [
          AbsenceRequestStatus.pending,
          AbsenceRequestStatus.approved,
        ]) {
          when(
            () => absence.getRequests(_child, pageSize: 50, status: status),
          ).thenAnswer(
            (_) async => Result.success(
              AbsenceRequestPage(
                items: const [],
                total: 0,
                page: 1,
                pageSize: 50,
              ),
            ),
          );
        }
      });

      testWidgets('should open absence form with this session preselected', (
        tester,
      ) async {
        final start = DateTime.now().add(const Duration(days: 2));
        when(() => absence.getSessionOptions(_child)).thenAnswer(
          (_) async => Result.success([
            AbsenceSessionOption(
              id: _session,
              date: DateTime(start.year, start.month, start.day),
              startTime: '23:59',
              className: 'Toán',
            ),
          ]),
        );
        // Form chọn sẵn buổi → gọi preview cảnh báo nghỉ nhiều
        when(
          () => absence.preview(_child, _session),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        await tester.pumpWidget(
          _app(
            ParentSessionDetailScreen(
              session: _realSession(start: start),
              learningRepository: learning,
              absenceRepository: absence,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Xin nghỉ buổi này'), findsOneWidget);
        await tester.tap(find.byKey(_leaveKey));
        await tester.pumpAndSettle();

        expect(find.byType(ChildAbsenceFormScreen), findsOneWidget);
        final form = tester.widget<ChildAbsenceFormScreen>(
          find.byType(ChildAbsenceFormScreen),
        );
        expect(form.initialSessionId, _session);
        // Buổi chọn sẵn hiện trong ô "Buổi nghỉ"
        expect(
          find.descendant(
            of: find.byKey(const Key('absence_session_field')),
            matching: find.textContaining('Toán'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('should message teacher by instructor id of the class', (
        tester,
      ) async {
        String? messaged;
        await tester.pumpWidget(
          _app(
            ParentSessionDetailScreen(
              session: _realSession(
                start: DateTime.now().add(const Duration(days: 2)),
              ),
              learningRepository: learning,
              absenceRepository: absence,
              onMessageTeacher: (_, id) => messaged = id,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(_chatKey));
        await tester.pumpAndSettle();

        expect(messaged, _teacher);
      });

      testWidgets(
        'should label and message substitute rather than primary teacher',
        (tester) async {
          const substitute = '55555555-5555-4555-8555-555555555555';
          String? messaged;
          await tester.pumpWidget(
            _app(
              ParentSessionDetailScreen(
                session: _realSession(
                  start: DateTime.now().add(const Duration(days: 2)),
                  instructorId: substitute,
                  instructorName: 'Thầy Bình',
                ),
                learningRepository: learning,
                absenceRepository: absence,
                onMessageTeacher: (_, id) => messaged = id,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byTooltip(
              lookupAppLocalizations(
                const Locale('vi'),
              ).parentSessionMessageNamed('Thầy Bình'),
            ),
            findsOneWidget,
          );
          await tester.tap(find.byKey(_chatKey));
          expect(messaged, substitute);
          verifyNever(
            () =>
                learning.getClassDetail(any(), childId: any(named: 'childId')),
          );
        },
      );

      testWidgets(
        'should name class fallback contact and not make substitute row redirect',
        (tester) async {
          String? messaged;
          await tester.pumpWidget(
            _app(
              ParentSessionDetailScreen(
                session: _realSession(
                  start: DateTime.now().add(const Duration(days: 2)),
                  instructorName: 'Thầy Bình',
                ),
                learningRepository: learning,
                absenceRepository: absence,
                onMessageTeacher: (_, id) => messaged = id,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byTooltip(
              lookupAppLocalizations(
                const Locale('vi'),
              ).parentSessionMessageNamed('Cô Lan'),
            ),
            findsOneWidget,
          );
          expect(
            find.byTooltip(
              lookupAppLocalizations(
                const Locale('vi'),
              ).parentSessionMessageNamed('Thầy Bình'),
            ),
            findsNothing,
          );
          await tester.tap(find.text('Thầy Bình'));
          expect(messaged, isNull);
          await tester.tap(find.byKey(_chatKey));
          expect(messaged, _teacher);
        },
      );

      testWidgets(
        'should show substitute chat denial without retargeting primary teacher',
        (tester) async {
          const substitute = '55555555-5555-4555-8555-555555555555';
          final messages = _Messages();
          diContainer.registerSingleton<MessagesRepository>(messages);
          addTearDown(() => diContainer.unregister<MessagesRepository>());
          when(() => messages.openDirect(substitute)).thenAnswer(
            (_) async => const Result.failure(
              ServerFailure(code: conversationNotAllowedCode, statusCode: 403),
            ),
          );
          await tester.pumpWidget(
            _app(
              ParentSessionDetailScreen(
                session: _realSession(
                  start: DateTime.now().add(const Duration(days: 2)),
                  instructorId: substitute,
                  instructorName: 'Thầy Bình',
                ),
                learningRepository: learning,
                absenceRepository: absence,
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(_chatKey));
          await tester.pumpAndSettle();
          final vi = lookupAppLocalizations(const Locale('vi'));
          expect(find.text(vi.parentP5MsgNotAllowed), findsOneWidget);
          expect(find.byType(ParentSessionDetailScreen), findsOneWidget);
          expect(
            find.byTooltip(
              lookupAppLocalizations(
                const Locale('vi'),
              ).parentSessionMessageNamed('Thầy Bình'),
            ),
            findsOneWidget,
          );
          verify(() => messages.openDirect(substitute)).called(1);
          verifyNever(() => messages.openDirect(_teacher));
          verifyNever(
            () =>
                learning.getClassDetail(any(), childId: any(named: 'childId')),
          );
        },
      );

      testWidgets('should disable absence for session that already started', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            ParentSessionDetailScreen(
              session: _realSession(
                start: DateTime.now().subtract(const Duration(minutes: 10)),
                status: ParentSessionStatus.inProgress,
              ),
              learningRepository: learning,
              absenceRepository: absence,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(_leaveKey), findsNothing);
        expect(find.text('Nhắn Cô Lan'), findsOneWidget);
      });

      testWidgets('should show pending leave and view request button', (
        tester,
      ) async {
        when(
          () => absence.getRequests(
            _child,
            pageSize: 50,
            status: AbsenceRequestStatus.pending,
          ),
        ).thenAnswer(
          (_) async => Result.success(
            AbsenceRequestPage(
              items: const [
                AbsenceRequest(
                  id: 'r1',
                  sessionId: _session,
                  status: AbsenceRequestStatus.pending,
                  reason: 'Ốm',
                ),
              ],
              total: 1,
              page: 1,
              pageSize: 50,
            ),
          ),
        );
        await tester.pumpWidget(
          _app(
            ParentSessionDetailScreen(
              session: _realSession(
                start: DateTime.now().add(const Duration(days: 2)),
              ),
              learningRepository: learning,
              absenceRepository: absence,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Chờ duyệt nghỉ'), findsOneWidget);
        expect(find.text('Ốm'), findsOneWidget);
        expect(find.byKey(_leaveKey), findsNothing);
        expect(find.text('Xem đơn'), findsOneWidget);
      });

      testWidgets('should disable both actions without real ids', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            ParentSessionDetailScreen(
              session: ParentScheduleSession(
                id: 'mock_1_minh_1',
                childId: 'c1',
                childName: 'An',
                childInitial: 'A',
                childBadgeColor: Colors.blue,
                subjectName: 'Toán',
                lessonTopic: 'Phương trình',
                startTime: DateTime.now().add(const Duration(days: 2)),
                endTime: DateTime.now().add(const Duration(days: 2, hours: 1)),
                instructorName: 'Cô Lan',
                status: ParentSessionStatus.upcoming,
              ),
              learningRepository: learning,
              absenceRepository: absence,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(_leaveKey), findsNothing);
        expect(find.byKey(_chatKey), findsNothing);
      });
    });
  });
}
