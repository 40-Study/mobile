import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/features/course/data/models/models.dart';
import 'package:study/features/course/repository/course_repository.dart';

class _Repository extends Mock implements CourseRepository {}

void main() {
  group('CourseLearningAccess', () {
    test(
      'findEnrollment should stop after 50 full pages with an error',
      () async {
        final repository = _Repository();
        var calls = 0;
        when(
          () => repository.getMyEnrollments(
            page: any(named: 'page'),
            pageSize: 100,
          ),
        ).thenAnswer((_) async {
          if (++calls > 50) throw StateError('Test circuit breaker');
          return List.filled(
            100,
            const EnrollmentModel(id: 'other', courseId: 'other'),
          );
        });
        await expectLater(
          repository.findEnrollment(courseId: 'target'),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'Enrollment lookup exceeded 50 pages',
            ),
          ),
        );
        expect(calls, 50);
      },
    );

    test(
      'findMyCertificate should stop after 50 full pages with an error',
      () async {
        final repository = _Repository();
        var calls = 0;
        when(
          () => repository.getMyCertificates(
            page: any(named: 'page'),
            pageSize: 20,
          ),
        ).thenAnswer((_) async {
          if (++calls > 50) throw StateError('Test circuit breaker');
          return List.filled(
            20,
            const CertificateModel(id: 'other', courseId: 'other'),
          );
        });
        await expectLater(
          repository.findMyCertificate('target'),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              'Certificate lookup exceeded 50 pages',
            ),
          ),
        );
        expect(calls, 50);
      },
    );

    test(
      'should still find enrollment and certificate beyond first page',
      () async {
        final repository = _Repository();
        when(
          () => repository.getMyEnrollments(page: 1, pageSize: 100),
        ).thenAnswer(
          (_) async => List.filled(
            100,
            const EnrollmentModel(id: 'other', courseId: 'other'),
          ),
        );
        when(
          () => repository.getMyEnrollments(page: 2, pageSize: 100),
        ).thenAnswer(
          (_) async => [
            const EnrollmentModel(id: 'target', courseId: 'target'),
          ],
        );
        when(
          () => repository.getMyCertificates(page: 1, pageSize: 20),
        ).thenAnswer(
          (_) async => List.filled(
            20,
            const CertificateModel(id: 'other', courseId: 'other'),
          ),
        );
        when(
          () => repository.getMyCertificates(page: 2, pageSize: 20),
        ).thenAnswer(
          (_) async => [
            const CertificateModel(id: 'target', courseId: 'target'),
          ],
        );
        expect(
          (await repository.findEnrollment(courseId: 'target'))?.id,
          'target',
        );
        expect((await repository.findMyCertificate('target'))?.id, 'target');
      },
    );
  });
}
