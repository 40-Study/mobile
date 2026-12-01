import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/data/parent_invitation_api_client.dart';
import 'package:study/features/parent/repository/parent_invitation_repository.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

import '../../../integration/student/support/student_it_harness.dart';

class _Auth extends Mock implements AuthRepository {}

void main() {
  group('ParentInvitationRepositoryImpl', () {
    late FakeBackend backend;
    late ParentInvitationRepository repo;

    setUp(() {
      backend = FakeBackend();
      repo = ParentInvitationRepositoryImpl(
        ParentInvitationApiClient(fakeDio(backend)),
      );
    });

    test('should parse pending invitations with student info', () async {
      backend.reply(
        'GET',
        '/api/invitations/pending',
        200,
        ok([
          {
            'id': 'i1',
            'relationship': 'guardian',
            'message': 'Bố ơi',
            'expires_at': '2026-12-05T00:00:00Z',
            'student': {'user_name': 'an', 'full_name': 'Nguyễn An'},
          },
          {'relationship': 'parent'},
        ]),
      );

      final list = (await repo.getPending()).valueOrNull!;
      expect(list, hasLength(1));
      expect(list.single.id, 'i1');
      expect(list.single.studentName, 'Nguyễn An');
      expect(list.single.message, 'Bố ơi');
      expect(list.single.expiresAt, DateTime.utc(2026, 12, 5));
    });

    // Backend hiện không preload student → fallback tên phía UI
    test('should parse invitation without student object', () async {
      backend.reply(
        'GET',
        '/api/invitations/pending',
        200,
        ok([
          {
            'id': 'i2',
            'student_user_id': 's1',
            'relationship': 'parent',
            'expires_at': '2026-12-05T00:00:00Z',
          },
        ]),
      );

      final list = (await repo.getPending()).valueOrNull!;
      expect(list.single.id, 'i2');
      expect(list.single.studentName, isNull);
      expect(list.single.studentAvatarUrl, isNull);
    });

    test('should send accept/reject action body', () async {
      backend.reply('POST', '/api/invitations/i1/respond', 200, ok(null));

      expect((await repo.respond('i1', accept: true)).errorOrNull, isNull);
      expect((await repo.respond('i1', accept: false)).errorOrNull, isNull);
      final calls = backend.callsTo('POST', '/api/invitations/i1/respond');
      expect(calls.map((c) => c.data), [
        {'action': 'accept'},
        {'action': 'reject'},
      ]);
    });

    test('should map 400 to ServerFailure', () async {
      backend.reply(
        'POST',
        '/api/invitations/i1/respond',
        400,
        err('BAD', 'expired'),
      );
      final failure = (await repo.respond('i1', accept: true)).errorOrNull;
      expect(failure, isA<ServerFailure>());
      expect((failure! as ServerFailure).statusCode, 400);
    });
  });

  group('ParentTeacherContactsRepositoryImpl', () {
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
    });

    test('should gather teachers from each child courses', () async {
      when(() => auth.getChildren()).thenAnswer(
        (_) async => const [
          UserModel(id: 'c1', email: 'a@x.vn', fullName: 'An'),
          UserModel(id: 'c2', email: 'b@x.vn', username: 'binh'),
        ],
      );
      backend
        ..reply(
          'GET',
          '/api/parent/children/c1/courses',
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
          '/api/parent/children/c2/courses',
          200,
          ok({
            'courses': [
              {
                'course_name': 'Anh',
                'instructor_id': 't2',
                'instructor_name': 'Thầy Nam',
              },
            ],
          }),
        );

      final result = (await repo.loadContacts()).valueOrNull!;
      expect(result.contacts.map((c) => c.name), ['Cô Hà', 'Thầy Nam']);
      expect(result.contacts.last.contexts.single.childName, 'binh');
      expect(
        backend
            .callsTo('GET', '/api/parent/children/c1/courses')
            .single
            .queryParameters['page_size'],
        50,
      );
    });

    test('should return failure when a child courses call fails', () async {
      when(
        () => auth.getChildren(),
      ).thenAnswer((_) async => const [UserModel(id: 'c1', email: 'a@x.vn')]);
      backend.reply(
        'GET',
        '/api/parent/children/c1/courses',
        403,
        err('ERR_CHILD_NOT_LINKED'),
      );

      final res = await repo.loadContacts();
      expect(res.errorOrNull, isA<Failure>());
    });
  });
}
