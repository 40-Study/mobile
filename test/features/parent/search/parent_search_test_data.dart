import 'package:flutter/material.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/models/parent_learning_hub_data.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';

class MockParentLearningRepository extends Mock
    implements ParentLearningRepository {}

class MockParentPaymentRepository extends Mock
    implements ParentPaymentRepository {}

final minh = FamilyScopeChild.sample(id: 'c1', name: 'Minh Anh');
final huy = FamilyScopeChild.sample(id: 'c2', name: 'Gia Huy');

ParentHomeworkItem homework(String id, String title, {String? subject}) =>
    ParentHomeworkItem(
      id: id,
      title: title,
      subjectCode: 'Σ',
      subjectName: subject,
      teacherName: null,
      dueTagTextColor: Colors.black,
      dueTagBgColor: Colors.white,
      status: ParentHomeworkStatus.notStarted,
    );

ParentRecommendedCourseItem course(String id, String title) =>
    ParentRecommendedCourseItem(
      id: id,
      title: title,
      reasonDescription: '',
      tagLabel: '',
      tagTextColor: Colors.black,
      tagBgColor: Colors.white,
      matchPercent: null,
      sessionInfo: null,
      teacherName: null,
      tuitionFee: 1200000,
      categoryFilter: 'all',
    );

ParentChildOrder order(String id, String number, String childId) =>
    ParentChildOrder(
      id: id,
      orderNumber: number,
      childId: childId,
      status: ParentOrderStatus.pending,
      paymentState: ParentPaymentState.pending,
      totalAmount: 1200000,
      createdAt: DateTime(2026, 12, 1),
      items: const [
        ParentOrderItem(
          id: 'i1',
          courseName: 'Luyện thi vào 10',
          finalPrice: 1,
        ),
      ],
    );

/// Minh: lớp "Toán 9A", bài "Hình học tuần 12", khoá "Luyện thi vào 10 – Toán",
/// đơn DH24120017. Huy: lớp "Tiếng Anh 6", cùng khoá gợi ý.
void stubParentData(
  MockParentLearningRepository learning,
  MockParentPaymentRepository payment,
) {
  when(learning.getAllLearningHubData).thenAnswer(
    (_) async => {
      'c1': const ParentLearningHubData(
        childId: 'c1',
        childName: 'Minh Anh',
        classes: [
          ParentChildClassSummary(
            id: 'k1',
            name: 'Toán 9A',
            teacherName: 'Thầy Minh',
          ),
        ],
      ),
      'c2': const ParentLearningHubData(
        childId: 'c2',
        childName: 'Gia Huy',
        classes: [ParentChildClassSummary(id: 'k2', name: 'Tiếng Anh 6')],
      ),
    },
  );
  when(() => learning.getHomeworkList('c1')).thenAnswer(
    (_) async => ParentHomeworkListData(
      items: [homework('h1', 'Hình học tuần 12', subject: 'Toán 9A')],
      totalCount: 1,
    ),
  );
  when(() => learning.getHomeworkList('c2')).thenAnswer(
    (_) async => const ParentHomeworkListData(items: [], totalCount: 0),
  );
  for (final id in ['c1', 'c2']) {
    when(
      () => learning.getRecommendedCourses(id),
    ).thenAnswer((_) async => [course('p1', 'Luyện thi vào 10 – Toán')]);
  }
  when(
    () => payment.getChildOrders('c1', childName: any(named: 'childName')),
  ).thenAnswer(
    (_) async => ApiResult.success(
      ParentOrderPage(orders: [order('o1', 'DH24120017', 'c1')]),
    ),
  );
  when(
    () => payment.getChildOrders('c2', childName: any(named: 'childName')),
  ).thenAnswer(
    (_) async => const ApiResult.success(ParentOrderPage(orders: [])),
  );
}
