import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/data/models/parent_class_detail_model.dart';
import 'package:study/features/parent/data/models/parent_schedule_session.dart';
import 'package:study/features/parent/presentation/absence/child_absence_form_screen.dart';
import 'package:study/features/parent/presentation/schedule/parent_session_detail_screen.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

class _Learning extends Mock implements ParentLearningRepository {}

class _Absence extends Mock implements ChildAbsenceRepository {}

const _child = '11111111-1111-4111-8111-111111111111';
const _session = '22222222-2222-4222-8222-222222222222';
const _class = '33333333-3333-4333-8333-333333333333';
const _teacher = '44444444-4444-4444-8444-444444444444';

// *.icon tạo subclass riêng → match theo ButtonStyleButton
Finder _button(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
);

ButtonStyleButton _buttonWidget(WidgetTester tester, String label) =>
    tester.widget<ButtonStyleButton>(_button(label));

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

ParentScheduleSession _realSession({
  required DateTime start,
  ParentSessionStatus status = ParentSessionStatus.upcoming,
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
  instructorName: 'Cô Lan',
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
    testWidgets('should disable menu actions that have no backend', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: ParentSessionDetailScreen(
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

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();

      for (final label in [
        'Thêm vào lịch (Chưa khả dụng)',
        'Chi tiết giáo trình (Chưa khả dụng)',
        'Báo cáo thắc mắc (Chưa khả dụng)',
      ]) {
        final item = tester.widget<PopupMenuItem<String>>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(PopupMenuItem<String>),
          ),
        );
        expect(item.enabled, isFalse);
      }

      await tester.tap(
        find.text('Báo cáo thắc mắc (Chưa khả dụng)'),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Đã gửi'), findsNothing);
      expect(find.textContaining('Đã thêm ca học'), findsNothing);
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

        final absenceButton = _button('Xin vắng / Muộn');
        expect(
          tester.widget<ButtonStyleButton>(absenceButton).onPressed,
          isNotNull,
        );
        await tester.tap(absenceButton);
        await tester.pumpAndSettle();

        expect(find.byType(ChildAbsenceFormScreen), findsOneWidget);
        final form = tester.widget<ChildAbsenceFormScreen>(
          find.byType(ChildAbsenceFormScreen),
        );
        expect(form.initialSessionId, _session);
        expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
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

        await tester.tap(_button('Nhắn tin giáo viên'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Trò chuyện'));
        await tester.pumpAndSettle();

        expect(messaged, _teacher);
      });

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

        final absenceButton = _buttonWidget(tester, 'Xin vắng / Muộn');
        expect(absenceButton.onPressed, isNull);
        final chat = _buttonWidget(tester, 'Nhắn tin giáo viên');
        expect(chat.onPressed, isNotNull);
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

        expect(_buttonWidget(tester, 'Xin vắng / Muộn').onPressed, isNull);
        expect(_buttonWidget(tester, 'Nhắn tin giáo viên').onPressed, isNull);
      });
    });
  });
}
