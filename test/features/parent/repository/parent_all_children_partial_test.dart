import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/repository/parent_home_repository_impl.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

import '../../../integration/student/support/student_it_harness.dart';
import '../support/fake_parent_api.dart' as parent_fake;

class _Auth extends Mock implements AuthRepository {}

void main() {
  group('ParentHomeRepositoryImpl.getAnalyticsList (all children)', () {
    parent_fake.FakeParentAdapter adapter({required bool bothHidden}) =>
        parent_fake.FakeParentAdapter((o) {
          if (o.path == '/api/me/children') {
            return parent_fake.ok([
              {'id': 'c1', 'username': 'an', 'full_name': 'An'},
              {'id': 'c2', 'username': 'binh', 'full_name': 'Bình'},
            ]);
          }
          if (o.path.contains('/c1/') || bothHidden) {
            return parent_fake.error(403, 'ERR_CHILD_PERMISSION_DENIED');
          }
          return parent_fake.ok({
            'grades': [
              {'score': 80, 'max_score': 100},
            ],
            'final_grades': [
              {'class_name': 'Toán', 'weighted_average': 8.0},
            ],
          });
        });

    test('should skip a 403 child and keep the others', () async {
      final repo = ParentHomeRepositoryImpl(
        apiClient: parent_fake.fakeParentApi(adapter(bothHidden: false)),
        enablePreviewFallback: false,
      );

      final list = await repo.getAnalyticsList();

      expect(list, hasLength(1));
      expect(list.single.averageScore, 8.0);
    });

    test('should fail only when every child fails', () async {
      final repo = ParentHomeRepositoryImpl(
        apiClient: parent_fake.fakeParentApi(adapter(bothHidden: true)),
        enablePreviewFallback: false,
      );

      await expectLater(repo.getAnalyticsList(), throwsA(anything));
    });
  });

  group('ParentTeacherContactsRepositoryImpl (all children)', () {
    late FakeBackend backend;
    late _Auth auth;
    late ParentTeacherContactsRepository repo;

    setUp(() {
      backend = FakeBackend();
      auth = _Auth();
      repo = ParentTeacherContactsRepositoryImpl(
        auth,
        ParentHomeApiClient(fakeDio(backend)),
      );
      when(() => auth.getChildren()).thenAnswer(
        (_) async => const [
          UserModel(id: 'c1', email: 'a@x.vn', fullName: 'An'),
          UserModel(id: 'c2', email: 'b@x.vn', fullName: 'Bình'),
        ],
      );
    });

    test('should skip a 403 child and add class teachers deduped', () async {
      backend
        ..reply(
          'GET',
          '/api/parent/children/c1/courses',
          403,
          err('ERR_CHILD_PERMISSION_DENIED'),
        )
        ..reply(
          'GET',
          '/api/parent/children/c2/courses',
          200,
          ok({
            'courses': [
              {
                'course_name': 'Toán',
                'instructor_id': 't1',
                'instructor_name': 'Cô Hà',
              },
            ],
          }),
        )
        ..reply(
          'GET',
          '/api/parent/children/c2/classes',
          200,
          ok({
            'items': [
              // GV lớp trùng GV khoá → gộp 1 liên hệ
              {
                'id': 'k1',
                'name': 'Toán 6A',
                'teacher_name': 'Cô Hà',
                'instructor_id': 't1',
                'status': 'active',
              },
              {
                'id': 'k2',
                'name': 'Anh 6B',
                'teacher_name': 'Thầy Nam',
                'instructor_id': 't2',
                'status': 'active',
              },
              // Lớp lưu trữ: backend không cho nhắn qua lớp này
              {
                'id': 'k3',
                'name': 'Lý cũ',
                'teacher_name': 'Cô Mai',
                'instructor_id': 't3',
                'status': 'archived',
              },
            ],
            'total': 3,
          }),
        );

      final result = (await repo.loadContacts()).valueOrNull!;

      expect(result.contacts.map((c) => c.id), ['t1', 't2']);
      expect(result.contacts.first.contexts.map((c) => c.courseName), [
        'Toán',
        'Toán 6A',
      ]);
      expect(result.contacts.last.contexts.single.childName, 'Bình');
    });

    test('should fail when every child fails', () async {
      for (final id in ['c1', 'c2']) {
        backend.reply(
          'GET',
          '/api/parent/children/$id/courses',
          403,
          err('ERR_CHILD_PERMISSION_DENIED'),
        );
      }

      final res = await repo.loadContacts();

      expect(res.errorOrNull, isA<ServerFailure>());
    });
  });
}
