import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:network_image_mock/network_image_mock.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/data/models/parent_course_progress_model.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/data/models/parent_tone.dart';
import 'package:study/features/parent/presentation/learning/course_detail/parent_course_detail_screen.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/repository/student_repository.dart';

class _Courses extends Mock implements StudentRepository {}

class _Learning extends Mock implements ParentLearningRepository {}

class _Payment extends Mock implements ParentPaymentRepository {}

const _course = CourseModel(
  id: 'c1',
  title: 'Luyện thi vào 10 – Toán',
  description: 'Ôn trọn chương trình Toán 9.',
  instructorName: 'ThS. Đỗ Văn Long',
  price: 1500000,
  discountPrice: 1200000,
  averageRating: 4.8,
  totalRatings: 312,
  totalStudents: 1240,
  totalLessons: 2,
  objectives: ['Hàm số và đồ thị'],
  sections: [
    SectionModel(
      id: 's1',
      title: 'Chương 1 · Căn thức',
      lessons: [
        LessonModel(
          id: 'l1',
          title: 'Bài 1 · Căn bậc hai',
          durationMinutes: 12,
          isPreview: true,
        ),
        LessonModel(id: 'l2', title: 'Bài 2 · Rút gọn', durationMinutes: 15),
      ],
    ),
  ],
);

ParentChildOrder _order({
  String course = 'Luyện thi vào 10 – Toán',
  String courseId = 'c1',
}) => ParentChildOrder(
  id: 'o1',
  orderNumber: 'ORD-1',
  childId: 'kid',
  status: ParentOrderStatus.pending,
  paymentState: ParentPaymentState.pending,
  totalAmount: 1200000,
  createdAt: DateTime(2026, 12),
  items: [
    ParentOrderItem(
      id: 'i1',
      courseId: courseId,
      courseName: course,
      finalPrice: 1,
    ),
  ],
);

ParentCourseProgressItem _progress(double percent) => ParentCourseProgressItem(
  courseId: 'c1',
  courseName: 'Luyện thi vào 10 – Toán',
  subjectCode: 'T',
  subjectTone: ParentItemTone.blue,
  teacherName: '',
  locationText: '',
  statusLabel: '',
  statusTextTone: ParentItemTone.blue,
  statusBgTone: ParentItemTone.blue,
  progressPercent: percent,
);

void main() {
  group('ParentCourseDetailScreen', () {
    late _Courses courses;
    late _Learning learning;
    late _Payment payment;

    setUp(() {
      courses = _Courses();
      learning = _Learning();
      payment = _Payment();
      when(
        () => courses.getCourseById('c1'),
      ).thenAnswer((_) async => const Result.success(_course));
      when(() => learning.getProgressOverview(any())).thenAnswer(
        (_) async => const ParentProgressScreenData(
          overview: ParentProgressOverviewModel(
            activeCourseCount: 0,
            studyingCourseCount: 0,
            completedCourseCount: 0,
            averageProgressPercent: null,
          ),
          courses: [],
        ),
      );
      when(
        () => payment.getChildOrders(any(), childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => const Result.success(ParentOrderPage(orders: [])),
      );
    });

    tearDown(diContainer.reset);

    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await mockNetworkImagesFor(() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ParentCourseDetailScreen(
              courseId: 'c1',
              childId: 'kid',
              childName: 'An',
              courseSource: courses,
              learningRepository: learning,
              paymentRepository: payment,
            ),
          ),
        );
        await tester.pumpAndSettle();
      });
    }

    testWidgets('should render header, tabs and price only', (tester) async {
      await pump(tester);

      expect(find.text('Luyện thi vào 10 – Toán'), findsOneWidget);
      expect(find.text('ThS. Đỗ Văn Long'), findsOneWidget);
      expect(find.text('Tổng quan'), findsOneWidget);
      expect(find.text('Hàm số và đồ thị'), findsOneWidget);
      expect(find.text('1.200.000đ'), findsOneWidget);
      expect(find.text('1.500.000đ'), findsOneWidget);
      // Chưa có backend gợi ý / mua hộ → không có nút
      expect(find.textContaining('Gợi ý con'), findsNothing);
      expect(find.text('Thanh toán hộ'), findsNothing);
      expect(find.textContaining('Chưa khả dụng'), findsNothing);
    });

    testWidgets('should open buy-for-child checkout without pending order', (
      tester,
    ) async {
      diContainer.registerSingleton<StudentRepository>(courses);
      await pump(tester);

      await tester.tap(find.byKey(const Key('parent_course_buy_for_child')));
      await tester.pumpAndSettle();

      expect(find.text('Mua khoá cho con'), findsOneWidget);
      expect(find.text('Luyện thi vào 10 – Toán'), findsOneWidget);
    });

    testWidgets('should list chapters and lessons in lessons tab', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(TabBar),
          matching: find.text('Bài học'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chương 1 · Căn thức'), findsOneWidget);
      expect(find.text('Bài 2 · Rút gọn'), findsWidgets);
      expect(find.text('Học thử'), findsOneWidget);
    });

    testWidgets('should offer pay on behalf for child pending order', (
      tester,
    ) async {
      when(
        () => payment.getChildOrders(any(), childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => Result.success(
          ParentOrderPage(
            orders: [
              _order(course: 'Khoá khác', courseId: 'c9'),
              _order(),
            ],
          ),
        ),
      );
      await pump(tester);

      expect(find.text('An đã tạo đơn, chờ thanh toán.'), findsOneWidget);
      expect(
        find.byKey(const Key('parent_course_pay_on_behalf')),
        findsOneWidget,
      );
    });

    testWidgets('should not match pending order by course name only', (
      tester,
    ) async {
      when(
        () => payment.getChildOrders(any(), childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => Result.success(
          // Cùng tên khoá nhưng khác course_id
          ParentOrderPage(orders: [_order(courseId: 'c9')]),
        ),
      );
      await pump(tester);

      expect(
        find.byKey(const Key('parent_course_pay_on_behalf')),
        findsNothing,
      );
    });

    testWidgets('should open QR screen when paying on behalf', (tester) async {
      when(
        () => payment.getChildOrders(any(), childName: any(named: 'childName')),
      ).thenAnswer(
        (_) async => Result.success(ParentOrderPage(orders: [_order()])),
      );
      // QR chỉ cần mở được; lỗi tạo mã do màn QR tự xử lý
      when(
        () => payment.createPaymentIntent(
          any(),
          any(),
          idempotencyKey: any(named: 'idempotencyKey'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      await pump(tester);
      await tester.tap(find.byKey(const Key('parent_course_pay_on_behalf')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ParentPaymentQrScreen), findsOneWidget);
    });

    testWidgets('should show child progress and hide price when owned', (
      tester,
    ) async {
      when(() => learning.getProgressOverview(any())).thenAnswer(
        (_) async => ParentProgressScreenData(
          overview: const ParentProgressOverviewModel(
            activeCourseCount: 1,
            studyingCourseCount: 1,
            completedCourseCount: 0,
            averageProgressPercent: 0.5,
          ),
          courses: [_progress(0.5)],
        ),
      );
      await pump(tester);

      expect(find.text('An đang học · 50%'), findsOneWidget);
      expect(find.text('1.200.000đ'), findsNothing);
    });

    testWidgets('should show error and retry', (tester) async {
      var calls = 0;
      when(() => courses.getCourseById('c1')).thenAnswer(
        (_) async => ++calls == 1
            ? const Result.failure(NetworkFailure())
            : const Result.success(_course),
      );
      await pump(tester);
      expect(find.text('Thử lại'), findsOneWidget);

      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Luyện thi vào 10 – Toán'), findsOneWidget);
    });
  });
}
