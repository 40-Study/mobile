import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_bloc.dart';
import 'package:study/features/parent/bloc/home/parent_home_event.dart';
import 'package:study/features/parent/bloc/home/parent_home_state.dart';
import 'package:study/features/parent/data/attendance/child_attendance_models.dart';
import 'package:study/features/parent/data/models/models.dart';
import 'package:study/features/parent/presentation/home/parent_home_screen.dart';
import 'package:study/features/parent/presentation/learning/homework/parent_homework_detail_screen.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Repo extends Mock implements ParentHomeRepository {}

class _Attendance extends Mock implements ChildAttendanceRepository {}

class _Payment extends Mock implements ParentPaymentRepository {}

final _an = FamilyScopeChild.sample(id: 'c1', name: 'An');
final _binh = FamilyScopeChild.sample(id: 'c2', name: 'Bình');

ParentAlertItem _overdue(String childId, String title) => ParentAlertItem(
  type: ParentAlertType.overdue,
  childId: childId,
  targetId: 'hw-$childId',
  childName: '',
  subjectName: 'Toán',
  detail: '',
  metaText: '',
  tagLabel: '',
  overdueNotice: (title: title, dueDate: '2026-11-30'),
);

ParentScheduleItem _session(String id, DateTime start, {String? childId}) =>
    ParentScheduleItem(
      id: id,
      childId: childId ?? 'c1',
      startTime:
          '${start.hour.toString().padLeft(2, '0')}:'
          '${start.minute.toString().padLeft(2, '0')}',
      childName: '',
      subjectName: 'Toán $id',
      locationOrLink: '203',
      teacherOrRoom: '',
      mode: ParentScheduleMode.offline,
      statusLabel: '',
      startAt: start,
      endAt: start.add(const Duration(minutes: 90)),
    );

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

    Future<void> pump(
      WidgetTester tester, {
      VoidCallback? onNavigateToSchedule,
      String? selectChild,
      double width = 390,
      double textScale = 1,
      ParentHomeBloc Function()? build,
    }) async {
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      homeBloc = build?.call() ?? ParentHomeBloc(repo);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ParentHomeBloc>.value(value: homeBloc),
          ],
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(
                c,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: ParentHomeScreen(onNavigateToSchedule: onNavigateToSchedule),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (selectChild != null) {
        homeBloc.add(ParentHomeChildSelected(selectChild));
        await tester.pumpAndSettle();
      }
    }

    testWidgets(
      'should show unrequested absence, pending order and week attendance',
      (tester) async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
        final today = DateTime.now();
        final attendance = _Attendance();
        final payment = _Payment();
        when(() => attendance.getAttendance('c1')).thenAnswer(
          (_) async => Result.success(
            ChildAttendancePage(
              records: [
                ChildAttendanceRecord(
                  id: 'a1',
                  status: ChildAttendanceStatus.absent,
                  classId: 'k1',
                  className: 'Toán 6A',
                  date: DateTime(today.year, today.month, today.day),
                ),
              ],
              stats: const ChildAttendanceStats(),
              total: 1,
              page: 1,
              pageSize: 20,
            ),
          ),
        );
        when(() => payment.getChildOrders('c1', limit: 20)).thenAnswer(
          (_) async => Result.success(
            ParentOrderPage(
              orders: [
                ParentChildOrder(
                  id: 'o1',
                  orderNumber: 'ORD-1',
                  childId: 'c1',
                  status: ParentOrderStatus.pending,
                  paymentState: ParentPaymentState.pending,
                  totalAmount: 100000,
                  createdAt: today,
                ),
              ],
            ),
          ),
        );
        await pump(
          tester,
          selectChild: 'c1',
          build: () => ParentHomeBloc(
            repo,
            attendanceRepository: attendance,
            paymentRepository: payment,
          ),
        );
        // Không có repo đơn xin phép → không nhắc vắng (tránh báo sai)
        expect(find.byKey(const Key('home_absence_a1')), findsNothing);
        expect(find.byKey(const Key('home_order_o1')), findsOneWidget);
        expect(
          find.textContaining('Chờ thanh toán', findRichText: true),
          findsOneWidget,
        );
        expect(
          find.textContaining('chuyên cần', findRichText: true),
          findsOneWidget,
        );
        expect(find.textContaining('0%', findRichText: true), findsOneWidget);
      },
    );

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

    testWidgets('should show link-child empty state when no child', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => []);
      await pump(tester);

      expect(find.text('Chưa liên kết con'), findsOneWidget);
      expect(find.text('Liên kết con'), findsOneWidget);
      expect(find.text('Cần xử lý'), findsNothing);
    });

    testWidgets(
      'should merge alerts of all children with names and hide week',
      (tester) async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
        when(
          () => repo.getAlerts(childId: 'c1'),
        ).thenAnswer((_) async => [_overdue('c1', 'Hình học tuần 12')]);
        when(
          () => repo.getAlerts(childId: 'c2'),
        ).thenAnswer((_) async => [_overdue('c2', 'Từ vựng 5')]);
        when(
          () => repo.getAnalyticsList(childId: any(named: 'childId')),
        ).thenAnswer(
          (_) async => const [
            ParentAnalyticsData(
              childId: 'c1',
              childName: 'An',
              averageScore: 8,
            ),
          ],
        );
        await pump(tester);

        expect(find.text('Cần xử lý'), findsOneWidget);
        expect(find.text('An · Hình học tuần 12'), findsOneWidget);
        expect(find.text('Bình · Từ vựng 5'), findsOneWidget);
        expect(find.textContaining('Quá hạn'), findsNWidgets(2));
        expect(find.text('Tuần này'), findsNothing);
      },
    );

    testWidgets('should still show alerts when one child fails', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      when(
        () => repo.getAlerts(childId: 'c1'),
      ).thenAnswer((_) async => [_overdue('c1', 'Hình học tuần 12')]);
      when(
        () => repo.getAlerts(childId: 'c2'),
      ).thenThrow(const NetworkFailure('offline'));
      await pump(tester);

      expect(find.text('An · Hình học tuần 12'), findsOneWidget);
      expect(find.text('Không thể tải danh sách cần xử lý'), findsNothing);
    });

    testWidgets('should hide to-do section when nothing to handle', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      await pump(tester, selectChild: 'c1');

      expect(find.text('Cần xử lý'), findsNothing);
      expect(find.text('Hôm nay'), findsOneWidget);
      expect(find.text('Hôm nay không có buổi học'), findsOneWidget);
    });

    testWidgets('should open homework detail when tapping overdue alert', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getAlerts(childId: 'c1'),
      ).thenAnswer((_) async => [_overdue('c1', 'Hình học tuần 12')]);
      await pump(tester, selectChild: 'c1');

      // Một con: không lặp tên con trước dòng
      expect(find.text('Hình học tuần 12'), findsOneWidget);
      await tester.tap(find.text('Hình học tuần 12'));
      await tester.pumpAndSettle();

      final detail = tester.widget<ParentHomeworkDetailScreen>(
        find.byType(ParentHomeworkDetailScreen),
      );
      expect(detail.homeworkId, 'hw-c1');
      expect(detail.childId, 'c1');
    });

    testWidgets('should show only today sessions and switch to schedule tab', (
      tester,
    ) async {
      var openedSchedule = 0;
      final now = DateTime.now();
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getSchedules(childId: 'c1')).thenAnswer(
        (_) async => [
          _session('a', now.subtract(const Duration(minutes: 10))),
          _session('b', DateTime(2099, 1, 5, 19)),
        ],
      );
      await pump(
        tester,
        selectChild: 'c1',
        onNavigateToSchedule: () => openedSchedule++,
      );

      expect(find.text('Toán a'), findsOneWidget);
      expect(find.textContaining('Đang diễn ra'), findsOneWidget);
      expect(find.text('Phòng học 203'), findsOneWidget);
      expect(find.text('Toán b'), findsNothing);

      await tester.tap(find.text('Xem lịch'));
      expect(openedSchedule, 1);
    });

    testWidgets('should show real average and class grades this week', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(
            childId: 'c1',
            childName: 'An',
            averageScore: 7.5,
            gradedClassCount: 2,
            classGrades: [
              ParentClassGrade(
                className: 'Toán 6',
                score: 8.5,
                maxScore: 10,
                gradeCount: 2,
              ),
            ],
          ),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.text('Phân tích'), findsOneWidget);
      expect(find.textContaining('7,5'), findsOneWidget);
      expect(find.textContaining('điểm TB'), findsOneWidget);
      expect(find.text('Toán 6'), findsOneWidget);
      expect(find.text('8,5/10'), findsOneWidget);
    });

    testWidgets('should render 0 average as a value', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(childId: 'c1', childName: 'An', averageScore: 0),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.textContaining('điểm TB'), findsOneWidget);
    });

    testWidgets('should hide week section without real data', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      await pump(tester, selectChild: 'c1');

      expect(find.text('Tuần này'), findsNothing);
      expect(find.textContaining('Chưa'), findsNothing);
    });

    testWidgets('should show inline retry when week section fails', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getAnalyticsList(childId: 'c1'),
      ).thenThrow(const NetworkFailure('offline'));
      await pump(tester, selectChild: 'c1');

      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('should label preview analytics as demo', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(
            childId: 'c1',
            childName: 'An',
            averageScore: 8.4,
            isPreview: true,
          ),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('Dữ liệu demo'), findsOneWidget);
    });

    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('should not overflow at ${width.toInt()}px x$scale', (
          tester,
        ) async {
          final now = DateTime.now();
          when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
          when(() => repo.getAlerts(childId: any(named: 'childId'))).thenAnswer(
            (_) async => [_overdue('c1', 'Bài tập hình học tuần 12 rất dài')],
          );
          when(
            () => repo.getSchedules(childId: any(named: 'childId')),
          ).thenAnswer(
            (_) async => [_session('a', now.add(const Duration(minutes: 1)))],
          );
          await pump(tester, width: width, textScale: scale);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
