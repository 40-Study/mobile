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
import 'package:study/features/parent/presentation/widgets/parent_theme.dart';
import 'package:study/features/parent/repository/attendance/child_attendance_repository.dart';
import 'package:study/features/parent/repository/parent_home_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/theme/theme.dart';
import 'package:study/widgets/widgets.dart';

class _AuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Repo extends Mock implements ParentHomeRepository {}

class _Attendance extends Mock implements ChildAttendanceRepository {}

class _Payment extends Mock implements ParentPaymentRepository {}

class _Learning extends Mock implements ParentLearningRepository {}

ParentLearningHubData _hub(String childId, String name, int count) =>
    ParentLearningHubData(
      childId: childId,
      childName: name,
      classes: [
        for (var i = 1; i <= count; i++)
          ParentChildClassSummary(
            id: 'k$i',
            name: 'Lớp $i',
            teacherName: 'Cô Hạnh',
            scheduleSummary: 'T2, T4',
          ),
      ],
    );

ApiResult<ChildAttendancePage> _attendancePage(
  List<ChildAttendanceRecord> records,
) => Result.success(
  ChildAttendancePage(
    records: records,
    stats: const ChildAttendanceStats(),
    total: records.length,
    page: 1,
    pageSize: 20,
  ),
);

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

DateTime _maxTime(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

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
      VoidCallback? onNavigateToLearning,
      String? selectChild,
      double width = 390,
      double textScale = 1,
      ParentHomeBloc Function()? build,
      ThemeData? theme,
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
            theme: theme,
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c).copyWith(
                textScaler: TextScaler.linear(textScale),
                // Cảnh mùa đứng yên để pumpAndSettle không chờ mãi
                disableAnimations: theme != null,
              ),
              child: child!,
            ),
            home: ParentHomeScreen(
              onNavigateToSchedule: onNavigateToSchedule,
              onNavigateToLearning: onNavigateToLearning,
            ),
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
      'should show unrequested absence, pending order and attendance rate',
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
        expect(find.text('Học phí 100.000 đ'), findsOneWidget);
        expect(find.text('Chờ thanh toán'), findsOneWidget);
        // Thẻ tổng quan: chuyên cần tính từ record khi thiếu stats
        expect(find.byKey(const Key('home_overview_card')), findsOneWidget);
        // "Chuyên cần" còn ở lối tắt → tìm trong ô số
        expect(
          find.descendant(
            of: find.byKey(const Key('home_stat_attendance')),
            matching: find.text('Chuyên cần'),
          ),
          findsOneWidget,
        );
        expect(find.text('0%'), findsOneWidget);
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

    testWidgets('should show season scene when no child in seasonal theme', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => []);
      await pump(
        tester,
        theme: const MaterialTheme(
          TextTheme(),
          variant: AppThemeVariant.winter,
        ).light(),
      );

      expect(find.text('Chưa liên kết con'), findsOneWidget);
      expect(find.byType(SeasonScene), findsOneWidget);
    });

    testWidgets('should show no season scene when no child in classic', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => []);
      await pump(tester, theme: const MaterialTheme(TextTheme()).light());

      expect(find.text('Chưa liên kết con'), findsOneWidget);
      expect(find.byType(SeasonScene), findsNothing);
    });

    testWidgets(
      'should merge alerts of all children with names and hide overview',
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
        // "Cả nhà": thẻ việc gấp nhất có tên con + môn
        expect(find.text('LÀM TRƯỚC · QUÁ HẠN'), findsOneWidget);
        expect(find.text('An · Toán'), findsOneWidget);
        expect(find.text('Hình học tuần 12 · Hạn 30/11'), findsOneWidget);
        // Việc còn lại gộp một dòng, ghi tên con
        expect(find.text('Còn 1 việc: Từ vựng 5 của Bình'), findsOneWidget);
        expect(find.byKey(const Key('home_overview_card')), findsNothing);

        // Sheet đủ danh sách giữ tên con ở dòng phụ
        await tester.tap(find.byKey(const Key('urgent_task_rest')));
        await tester.pumpAndSettle();
        expect(find.text('Cần xử lý (2)'), findsOneWidget);
        expect(find.text('An · Hạn 30/11'), findsOneWidget);
        expect(find.text('Bình · Hạn 30/11'), findsOneWidget);
        expect(find.textContaining('Quá hạn'), findsNWidgets(2));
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

      expect(find.text('Hình học tuần 12 · Hạn 30/11'), findsOneWidget);
      expect(find.text('Không thể tải danh sách cần xử lý'), findsNothing);
    });

    testWidgets('should show all-clear row when nothing to handle', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      await pump(tester, selectChild: 'c1');

      // v7 ít việc: giữ tiêu đề + dòng xanh "Mọi thứ ổn"
      expect(find.text('Cần xử lý'), findsOneWidget);
      expect(find.text('Mọi thứ ổn, không có việc cần làm'), findsOneWidget);
      expect(find.byKey(const Key('home_next_session')), findsNothing);
      // Không có nguồn điểm danh/lớp → ẩn Tuần này + Lớp đang học
      expect(find.byKey(const Key('home_week_section')), findsNothing);
      expect(find.byKey(const Key('home_class_section')), findsNothing);
      // Thiếu nguồn số liệu → "—", không bịa số
      expect(find.text('—'), findsNWidgets(2));
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('should open homework detail when tapping overdue alert', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getAlerts(childId: 'c1'),
      ).thenAnswer((_) async => [_overdue('c1', 'Hình học tuần 12')]);
      await pump(tester, selectChild: 'c1');

      // Một con: không lặp tên con trên thẻ
      expect(find.text('Toán'), findsOneWidget);
      expect(find.text('Hình học tuần 12 · Hạn 30/11'), findsOneWidget);
      expect(find.byKey(const Key('urgent_task_rest')), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Xem'));
      await tester.pumpAndSettle();

      final detail = tester.widget<ParentHomeworkDetailScreen>(
        find.byType(ParentHomeworkDetailScreen),
      );
      expect(detail.homeworkId, 'hw-c1');
      expect(detail.childId, 'c1');
    });

    testWidgets('should count overdue alerts in danger tone on hero', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAlerts(childId: 'c1')).thenAnswer(
        (_) async => [_overdue('c1', 'Bài 1'), _overdue('c1', 'Bài 2')],
      );
      await pump(tester, selectChild: 'c1');

      // Trên vùng đầu teal, số cảnh báo dùng màu đỏ nhạt của hero
      final count = tester.widget<Text>(find.text('2'));
      expect(
        count.style?.color,
        ParentHeroColors.of(tester.element(find.text('2'))).danger,
      );
    });

    testWidgets(
      'should put overdue first on urgent card and open full list from rest',
      (tester) async {
        when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
        when(() => repo.getAlerts(childId: 'c1')).thenAnswer(
          (_) async => [
            // Đổi lịch đứng đầu nguồn nhưng kém gấp hơn bài quá hạn
            const ParentAlertItem(
              type: ParentAlertType.scheduleChange,
              childName: '',
              subjectName: 'Anh văn',
              detail: 'Đổi sang 18:00',
              metaText: 'Thứ Năm',
              tagLabel: 'Thay đổi',
            ),
            for (var i = 1; i <= 4; i++)
              ParentAlertItem(
                type: ParentAlertType.overdue,
                childId: 'c1',
                targetId: 'hw$i',
                childName: '',
                subjectName: 'Toán',
                detail: '',
                metaText: '',
                tagLabel: '',
                overdueNotice: (title: 'Bài $i', dueDate: '2026-11-30'),
              ),
          ],
        );
        await pump(tester, selectChild: 'c1');

        expect(find.text('LÀM TRƯỚC · QUÁ HẠN'), findsOneWidget);
        expect(find.text('Bài 1 · Hạn 30/11'), findsOneWidget);
        // Tối đa 3 cụm trong dòng tóm tắt, dư thành "…"
        expect(find.text('Còn 4 việc: Bài 2, Bài 3, Bài 4…'), findsOneWidget);
        expect(find.text('Đổi sang 18:00'), findsNothing);

        await tester.tap(find.byKey(const Key('urgent_task_rest')));
        await tester.pumpAndSettle();

        expect(find.text('Cần xử lý (5)'), findsOneWidget);
        expect(find.text('Bài 4'), findsOneWidget);
        expect(find.text('Đổi sang 18:00'), findsOneWidget);
      },
    );

    testWidgets('should label due-today alert on urgent card', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAlerts(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAlertItem(
            type: ParentAlertType.dueToday,
            childName: '',
            subjectName: 'Ngữ văn',
            detail: 'Bài luận số 3',
            metaText: '23:59',
            tagLabel: 'Hôm nay',
          ),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('LÀM TRƯỚC · HẠN HÔM NAY'), findsOneWidget);
      expect(find.text('Ngữ văn'), findsOneWidget);
      // Meta ngắn ghép vào mô tả
      expect(find.text('Bài luận số 3 · 23:59'), findsOneWidget);
    });

    testWidgets('should show ongoing session today on the timeline', (
      tester,
    ) async {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getSchedules(childId: 'c1')).thenAnswer(
        (_) async => [
          _session('b', DateTime(2099, 1, 5, 19)),
          // Không lùi qua nửa đêm để buổi vẫn thuộc hôm nay
          _session(
            'a',
            _maxTime(midnight, now.subtract(const Duration(minutes: 10))),
          ),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.byKey(const Key('home_today_timeline')), findsOneWidget);
      expect(find.text('Hôm nay các con học 1 buổi'), findsOneWidget);
      // Còn buổi hôm nay → không hiện thẻ buổi kế tiếp
      expect(find.byKey(const Key('home_next_session')), findsNothing);
      expect(find.byType(DayTimelineLiveCard), findsOneWidget);
      expect(find.textContaining('AN ĐANG HỌC · đến '), findsOneWidget);
      expect(find.text('Toán a'), findsOneWidget);
      expect(find.text('Phòng 203'), findsOneWidget);
      expect(find.text('Toán b'), findsNothing);
      // Live card không có nút hành động
      expect(find.byKey(const Key('day_timeline_live_action')), findsNothing);
    });

    testWidgets('should name the child on live session for all children', (
      tester,
    ) async {
      final now = DateTime.now();
      final midnight = DateTime(now.year, now.month, now.day);
      final start = _maxTime(
        midnight,
        now.subtract(const Duration(minutes: 5)),
      );
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      when(
        () => repo.getSchedules(childId: any(named: 'childId')),
      ).thenAnswer((_) async => [_session('a', start, childId: 'c2')]);
      await pump(tester);

      final end = start.add(const Duration(minutes: 90));
      final hm =
          '${end.hour.toString().padLeft(2, '0')}:'
          '${end.minute.toString().padLeft(2, '0')}';
      expect(find.text('BÌNH ĐANG HỌC · đến $hm'), findsOneWidget);
      // Thứ tự: Cần xử lý → dòng thời gian → lối tắt
      final todoY = tester.getTopLeft(find.text('Cần xử lý')).dy;
      final timelineY = tester
          .getTopLeft(find.byKey(const Key('home_today_timeline')))
          .dy;
      expect(todoY, lessThan(timelineY));
      expect(
        timelineY,
        lessThan(
          tester.getTopLeft(find.byKey(const Key('home_shortcut_absence'))).dy,
        ),
      );
    });

    testWidgets('should show next day session when today has none left', (
      tester,
    ) async {
      final now = DateTime.now();
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getSchedules(childId: 'c1')).thenAnswer(
        (_) async => [
          // Buổi hôm nay đã xong → bỏ
          _session('a', now.subtract(const Duration(hours: 3))),
          _session('b', DateTime(2099, 1, 5, 19)),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('Toán b'), findsOneWidget);
      expect(find.text('05/01'), findsOneWidget);
      expect(find.text('Thứ Hai'), findsOneWidget);
      expect(find.text('19:00–20:30 · Phòng 203'), findsOneWidget);
      expect(find.text('Hôm nay'), findsNothing);
    });

    testWidgets('should show inline retry when schedules fail', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getSchedules(childId: 'c1'),
      ).thenThrow(const NetworkFailure('offline'));
      await pump(tester, selectChild: 'c1');

      expect(find.byKey(const Key('home_next_session')), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('should show real average score on overview', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(
            childId: 'c1',
            childName: 'An',
            averageScore: 7.5,
            gradedClassCount: 2,
          ),
        ],
      );
      await pump(tester, selectChild: 'c1');

      expect(find.text('Điểm TB'), findsOneWidget);
      expect(find.text('7,5'), findsOneWidget);
    });

    testWidgets('should render 0 average as a value', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(childId: 'c1', childName: 'An', averageScore: 0),
        ],
      );
      await pump(tester, selectChild: 'c1');

      // 0 điểm TB + 0 bài quá hạn; chỉ chuyên cần là "—"
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('should show dash for score when analytics fails', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getAnalyticsList(childId: 'c1'),
      ).thenThrow(const NetworkFailure('offline'));
      await pump(tester, selectChild: 'c1');

      expect(find.byKey(const Key('home_overview_card')), findsOneWidget);
      expect(find.text('—'), findsNWidgets(2));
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

    testWidgets('should not show all-clear while alerts fail', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(
        () => repo.getAlerts(childId: 'c1'),
      ).thenThrow(const NetworkFailure('offline'));
      await pump(tester, selectChild: 'c1');

      expect(find.byKey(const Key('home_todo_all_clear')), findsNothing);
      expect(find.text('Thử lại'), findsOneWidget);
    });

    testWidgets('should show 4 shortcuts after the to-do section', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      await pump(tester);

      // "Cả 2 con" vẫn giữ lối tắt
      for (final key in [
        'home_shortcut_absence',
        'home_shortcut_attendance',
        'home_shortcut_homework',
        'home_shortcut_message',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget);
      }
      expect(find.text('Xin phép'), findsOneWidget);
      expect(find.text('Nhắn GV'), findsOneWidget);
      final shortcutsY = tester
          .getTopLeft(find.byKey(const Key('home_shortcut_absence')))
          .dy;
      expect(
        shortcutsY,
        greaterThan(tester.getTopLeft(find.text('Cần xử lý')).dy),
      );
    });

    testWidgets('should show this week strip for one child', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final attendance = _Attendance();
      when(() => attendance.getAttendance('c1')).thenAnswer(
        (_) async => _attendancePage([
          ChildAttendanceRecord(
            id: 'a1',
            status: ChildAttendanceStatus.present,
            classId: 'k1',
            date: today,
          ),
        ]),
      );
      await pump(
        tester,
        selectChild: 'c1',
        build: () => ParentHomeBloc(repo, attendanceRepository: attendance),
      );

      expect(find.byKey(const Key('home_week_section')), findsOneWidget);
      expect(find.text('Tuần này'), findsOneWidget);
      expect(find.text('1/1 buổi'), findsOneWidget);
      expect(find.text('T2'), findsOneWidget);
      expect(find.text('CN'), findsOneWidget);
    });

    testWidgets('should hide this week strip in family scope', (tester) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an, _binh]);
      final attendance = _Attendance();
      when(
        () => attendance.getAttendance(any()),
      ).thenAnswer((_) async => _attendancePage(const []));
      await pump(
        tester,
        build: () => ParentHomeBloc(repo, attendanceRepository: attendance),
      );

      expect(find.byKey(const Key('home_week_section')), findsNothing);
    });

    testWidgets('should list up to 4 classes with colored average', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      when(() => repo.getAnalyticsList(childId: 'c1')).thenAnswer(
        (_) async => const [
          ParentAnalyticsData(
            childId: 'c1',
            childName: 'An',
            classGrades: [
              ParentClassGrade(
                className: 'Lớp 1',
                score: 81,
                maxScore: 100,
                gradeCount: 3,
              ),
              ParentClassGrade(
                className: 'Lớp 2',
                score: 4,
                maxScore: 10,
                gradeCount: 1,
              ),
            ],
          ),
        ],
      );
      final learning = _Learning();
      when(
        learning.getAllLearningHubData,
      ).thenAnswer((_) async => {'c1': _hub('c1', 'An', 5)});
      var openedLearning = 0;
      await pump(
        tester,
        selectChild: 'c1',
        onNavigateToLearning: () => openedLearning++,
        build: () => ParentHomeBloc(repo, learningRepository: learning),
      );

      expect(find.text('Lớp đang học'), findsOneWidget);
      expect(find.text('Lớp 4'), findsOneWidget);
      expect(find.text('Lớp 5'), findsNothing);
      expect(find.text('Cô Hạnh · T2, T4'), findsNWidgets(4));
      final ctx = tester.element(find.text('8,1'));
      expect(
        tester.widget<Text>(find.text('8,1')).style?.color,
        ParentTone.success.textColor(ctx),
      );
      expect(
        tester.widget<Text>(find.text('4')).style?.color,
        ParentTone.danger.textColor(ctx),
      );
      await tester.ensureVisible(find.text('Học tập'));
      await tester.tap(find.text('Học tập'));
      expect(openedLearning, 1);
    });

    testWidgets('should hide classes when learning source fails', (
      tester,
    ) async {
      when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
      final learning = _Learning();
      when(
        learning.getAllLearningHubData,
      ).thenThrow(const NetworkFailure('offline'));
      await pump(
        tester,
        selectChild: 'c1',
        build: () => ParentHomeBloc(repo, learningRepository: learning),
      );

      expect(find.byKey(const Key('home_class_section')), findsNothing);
      expect(find.byKey(const Key('home_todo_all_clear')), findsOneWidget);
    });

    for (final width in [360.0, 390.0]) {
      testWidgets('should fit sparse home at ${width.toInt()}px x2', (
        tester,
      ) async {
        final now = DateTime.now();
        when(() => repo.getChildren()).thenAnswer((_) async => [_an]);
        when(
          () => repo.getSchedules(childId: any(named: 'childId')),
        ).thenAnswer(
          (_) async => [_session('a', now.add(const Duration(minutes: 1)))],
        );
        final attendance = _Attendance();
        when(() => attendance.getAttendance('c1')).thenAnswer(
          (_) async => _attendancePage([
            ChildAttendanceRecord(
              id: 'a1',
              status: ChildAttendanceStatus.late,
              classId: 'k1',
              date: DateTime(now.year, now.month, now.day),
            ),
          ]),
        );
        final learning = _Learning();
        when(
          learning.getAllLearningHubData,
        ).thenAnswer((_) async => {'c1': _hub('c1', 'An', 4)});
        await pump(
          tester,
          width: width,
          textScale: 2,
          selectChild: 'c1',
          build: () => ParentHomeBloc(
            repo,
            attendanceRepository: attendance,
            learningRepository: learning,
          ),
        );
        expect(find.byKey(const Key('home_week_section')), findsOneWidget);
        expect(find.byKey(const Key('home_class_section')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    for (final width in [320.0, 360.0, 390.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        for (final all in [false, true]) {
          testWidgets('should not overflow at ${width.toInt()}px x$scale'
              '${all ? ' all children' : ''}', (tester) async {
            final now = DateTime.now();
            when(
              () => repo.getChildren(),
            ).thenAnswer((_) async => [_an, _binh]);
            when(
              () => repo.getAlerts(childId: any(named: 'childId')),
            ).thenAnswer(
              (_) async => [
                _overdue('c1', 'Bài tập hình học tuần 12 rất dài'),
                _overdue('c2', 'Từ vựng'),
                _overdue('c1', 'Đại số'),
                _overdue('c2', 'Ngữ pháp'),
              ],
            );
            when(
              () => repo.getAnalyticsList(childId: any(named: 'childId')),
            ).thenAnswer(
              (_) async => const [
                ParentAnalyticsData(
                  childId: 'c1',
                  childName: 'An',
                  averageScore: 8.1,
                ),
              ],
            );
            when(
              () => repo.getSchedules(childId: any(named: 'childId')),
            ).thenAnswer(
              (_) async => [_session('a', now.add(const Duration(minutes: 1)))],
            );
            await pump(
              tester,
              width: width,
              textScale: scale,
              selectChild: all ? null : 'c1',
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }
  });
}
