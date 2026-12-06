import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/students/teacher_absence_requests_cubit.dart';
import 'package:study/features/teacher/bloc/students/teacher_alert_thresholds_cubit.dart';
import 'package:study/features/teacher/bloc/students/teacher_student_insight_cubit.dart';
import 'package:study/features/teacher/bloc/students/teacher_students_cubit.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/teacher_requests_api.dart';
import 'package:study/features/teacher/data/teacher_student_insights_api.dart';
import 'package:study/features/teacher/repository/teacher_insights_repository.dart';
import 'package:study/features/teacher/repository/teacher_requests_repository.dart';

class _Insights extends Mock implements TeacherInsightsRepository {}

class _Requests extends Mock implements TeacherRequestsRepository {}

const _forbidden = ServerFailure(statusCode: 403, code: 'ERR_FORBIDDEN');
const _rateLimited = ServerFailure(statusCode: 429, code: 'ERR_RATE_LIMITED');
const _mine = '/teachers/me/alert-thresholds';

TeacherAlertList _alerts() => TeacherAlertList({
  'items': [
    {
      'id': 'a1',
      'signal': 'absent_streak',
      'student': {'id': 's1', 'name': 'An'},
      'class': {'id': 'c1', 'name': 'K12'},
    },
  ],
});

TeacherAlertThresholds _thresholds(int days, {String scope = 'teacher'}) =>
    TeacherAlertThresholds({
      'scope': scope,
      'values': {'inactive_days': days},
      'effective': {'inactive_days': days},
      'sources': {'inactive_days': scope},
    });

void main() {
  late _Insights insights;

  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  setUp(() {
    insights = _Insights();
    when(() => insights.managedClasses()).thenAnswer(
      (_) async => Result.success([
        TeacherClassData({'id': 'c1', 'name': 'K12'}),
      ]),
    );
    when(
      () => insights.studentAlerts(classId: any(named: 'classId')),
    ).thenAnswer((_) async => Result.success(_alerts()));
    when(
      () => insights.studentInsights(classId: any(named: 'classId')),
    ).thenAnswer((_) async => const Result.success([]));
  });

  group('TeacherStudentsCubit', () {
    test('load should group alerts and keep classes', () async {
      final cubit = TeacherStudentsCubit(insights: insights);
      await cubit.load();
      final data = cubit.state.load.data!;
      expect(data.classes.single.id, 'c1');
      expect(data.groups.single.first.id, 'a1');
      await cubit.close();
    });

    test('selectClass should refetch with class_id and keep data', () async {
      final cubit = TeacherStudentsCubit(insights: insights);
      await cubit.load();
      final pending = cubit.selectClass('c1');
      // Đang tải lại vẫn giữ dữ liệu cũ
      expect(cubit.state.load.isRefreshing, isTrue);
      await pending;
      expect(cubit.state.classId, 'c1');
      expect(cubit.state.load.status, TeacherLoadStatus.success);
      verify(() => insights.studentAlerts(classId: 'c1')).called(1);
      await cubit.close();
    });

    test(
      'refresh should swallow 429 but report other recompute errors',
      () async {
        final cubit = TeacherStudentsCubit(insights: insights);
        await cubit.load();
        await cubit.selectClass('c1');
        when(
          () => insights.recomputeAlerts('c1'),
        ).thenAnswer((_) async => const Result.failure(_rateLimited));
        expect(await cubit.refresh(recompute: true), isNull);
        when(
          () => insights.recomputeAlerts('c1'),
        ).thenAnswer((_) async => const Result.failure(_forbidden));
        expect(await cubit.refresh(recompute: true), _forbidden);
        // Không chọn lớp → không tính lại
        await cubit.selectClass(null);
        clearInteractions(insights);
        await cubit.refresh(recompute: true);
        verifyNever(() => insights.recomputeAlerts(any()));
        await cubit.close();
      },
    );

    test('alert failure should surface as load failure', () async {
      when(
        () => insights.studentAlerts(classId: any(named: 'classId')),
      ).thenAnswer((_) async => const Result.failure(_forbidden));
      final cubit = TeacherStudentsCubit(insights: insights);
      await cubit.load();
      expect(cubit.state.load.failure, _forbidden);
      await cubit.close();
    });
  });

  group('TeacherStudentInsightCubit', () {
    TeacherStudentInsightCubit build() =>
        TeacherStudentInsightCubit(insights: insights, studentId: 's1');

    test('dismiss success should hide the alert', () async {
      when(() => insights.dismissAlert('a1')).thenAnswer(
        (_) async => Result.success(TeacherStudentAlert({'id': 'a1'})),
      );
      final cubit = build();
      final result = await cubit.dismiss('a1');
      expect(result!.isSuccess, isTrue);
      expect(cubit.state.closed, {'a1'});
      expect(cubit.state.busyAlert, isNull);
      await cubit.close();
    });

    test('409 STUDENT_ALERT_NOT_OPEN should hide, other errors keep', () async {
      final cubit = build();
      when(() => insights.dismissAlert('a1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(statusCode: 409, code: teacherAlertNotOpenCode),
        ),
      );
      await cubit.dismiss('a1');
      when(
        () => insights.dismissAlert('a2'),
      ).thenAnswer((_) async => const Result.failure(_forbidden));
      await cubit.dismiss('a2');
      expect(cubit.state.closed, {'a1'});
      await cubit.close();
    });
  });

  group('TeacherAlertThresholdsCubit', () {
    test('start should load classes and teacher level', () async {
      when(
        () => insights.thresholds(_mine),
      ).thenAnswer((_) async => Result.success(_thresholds(7)));
      final cubit = TeacherAlertThresholdsCubit(insights: insights);
      await cubit.start();
      expect(cubit.state.classes!.single.id, 'c1');
      expect(cubit.state.data!.number('inactive_days'), 7);
      await cubit.close();
    });

    test('class scope without class should not call BE', () async {
      when(
        () => insights.thresholds(_mine),
      ).thenAnswer((_) async => Result.success(_thresholds(7)));
      final cubit = TeacherAlertThresholdsCubit(insights: insights);
      await cubit.start();
      await cubit.setScope(TeacherThresholdScope.classScope);
      expect(cubit.state.data, isNull);
      verify(() => insights.thresholds(any())).called(1);
      await cubit.close();
    });

    test('apply failure should roll back and return the failure', () async {
      when(
        () => insights.thresholds(_mine),
      ).thenAnswer((_) async => Result.success(_thresholds(7)));
      final invalid = teacherInvalidThresholdFailure(('inactive_days', 2, 60));
      when(
        () => insights.saveThresholds(_mine, any()),
      ).thenAnswer((_) async => Result.failure(invalid));
      final cubit = TeacherAlertThresholdsCubit(insights: insights);
      await cubit.start();
      final failure = await cubit.apply({'inactive_days': 99});
      expect(failure, invalid);
      expect(cubit.state.data!.number('inactive_days'), 7);
      expect(cubit.state.saving, isFalse);
      final sent =
          verify(
                () => insights.saveThresholds(_mine, captureAny()),
              ).captured.single
              as Map;
      expect(sent['inactive_days'], 99);
      await cubit.close();
    });

    test('reset should take the DELETE result', () async {
      when(
        () => insights.thresholds('$_mine/classes/c1'),
      ).thenAnswer((_) async => Result.success(_thresholds(5, scope: 'class')));
      when(
        () => insights.resetThresholds('$_mine/classes/c1'),
      ).thenAnswer((_) async => Result.success(_thresholds(7, scope: 'class')));
      final cubit = TeacherAlertThresholdsCubit(
        insights: insights,
        classId: 'c1',
      );
      await cubit.setScope(TeacherThresholdScope.classScope);
      expect(await cubit.reset(), isNull);
      expect(cubit.state.data!.number('inactive_days'), 7);
      await cubit.close();
    });

    test('students should be cached per class and retried on error', () async {
      final cubit = TeacherAlertThresholdsCubit(insights: insights);
      await cubit.students('c1');
      await cubit.students('c1');
      verify(() => insights.studentInsights(classId: 'c1')).called(1);
      when(
        () => insights.studentInsights(classId: 'c2'),
      ).thenAnswer((_) async => const Result.failure(_forbidden));
      await cubit.students('c2');
      await cubit.students('c2');
      verify(() => insights.studentInsights(classId: 'c2')).called(2);
      await cubit.close();
    });
  });

  group('TeacherAbsenceRequestsCubit', () {
    test('load should fetch every absence request', () async {
      final requests = _Requests();
      // ignore: unnecessary_lambdas
      when(() => requests.absenceRequests()).thenAnswer(
        (_) async => Result.success([
          TeacherAbsenceRequest({'id': 'r1', 'status': 'pending'}),
        ]),
      );
      final cubit = TeacherAbsenceRequestsCubit(requests: requests);
      await cubit.load();
      expect(cubit.state.data!.single.id, 'r1');
      await cubit.close();
    });
  });
}
