import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/l10n/app_localizations.dart';

class _Repo extends Mock implements ParentLinkRepository {}

// State giữ enum/Failure; map sang chuỗi vi như UI để giữ assertion text
final _vi = lookupAppLocalizations(const Locale('vi'));
String? _submitError(ParentLinkState s) => _vi.parentLinkSubmitErrorMessage(s);
String? _noticeMessage(ParentLinkState s) =>
    s.notice == null ? null : _vi.parentLinkNoticeMessage(s.notice!);

const _dob = '2011-05-20';

const _pending = ParentLinkRequestModel(
  id: 'r1',
  studentEmail: 'con@example.com',
);
const _accepted = ParentLinkRequestModel(
  id: 'r1',
  status: 'accepted',
  studentEmail: 'con@example.com',
  student: LinkUserModel(id: 's1', username: 'con', fullName: 'Con'),
);

void main() {
  group('ParentLinkCubit', () {
    late _Repo repo;

    setUp(() {
      repo = _Repo();
      when(
        () => repo.getSentRequests(),
      ).thenAnswer((_) async => const Result.success([]));
    });

    void stubCreate(ApiResult<ParentLinkRequestModel?> result) {
      when(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ).thenAnswer((_) async => result);
    }

    test('initial state should be initial with empty list', () {
      expect(ParentLinkCubit(repo).state, const ParentLinkState());
    });

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should reject invalid email without calling API',
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: 'abc',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      ),
      expect: () => [
        isA<ParentLinkState>()
            .having(
              (s) => s.submitStatus,
              'submit',
              ParentLinkSubmitStatus.failure,
            )
            .having(_submitError, 'error', contains('đúng email')),
      ],
      verify: (_) => verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should reject relationship outside backend oneof',
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: 'a@b.vn',
        relationship: 'uncle',
        studentDateOfBirth: _dob,
      ),
      expect: () => [
        isA<ParentLinkState>().having(
          _submitError,
          'error',
          'Vui lòng chọn mối quan hệ với con.',
        ),
      ],
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should reject message longer than 500 chars',
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
        message: 'a' * 501,
      ),
      expect: () => [
        isA<ParentLinkState>().having(
          _submitError,
          'error',
          'Lời nhắn tối đa 500 ký tự.',
        ),
      ],
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit success should reload sent list from server',
      setUp: () {
        stubCreate(const Result.success(_pending));
        when(
          () => repo.getSentRequests(),
        ).thenAnswer((_) async => const Result.success([_pending]));
      },
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: ' con@example.com ',
        relationship: 'guardian',
        studentDateOfBirth: _dob,
      ),
      expect: () => [
        isA<ParentLinkState>().having(
          (s) => s.isSubmitting,
          'submitting',
          true,
        ),
        isA<ParentLinkState>()
            .having(
              (s) => s.submitStatus,
              'submit',
              ParentLinkSubmitStatus.success,
            )
            .having((s) => s.notice?.isError, 'notice', false),
        isA<ParentLinkState>().having(
          (s) => s.status,
          'status',
          ParentLinkStatus.loading,
        ),
        isA<ParentLinkState>()
            .having((s) => s.status, 'status', ParentLinkStatus.success)
            .having((s) => s.sentRequests, 'list', [_pending]),
      ],
      verify: (_) => verify(
        () => repo.createRequest(
          studentEmail: 'con@example.com',
          relationship: 'guardian',
          studentDateOfBirth: _dob,
          message: null,
        ),
      ).called(1),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should show duplicate pending message from backend 409',
      setUp: () => stubCreate(
        const Result.failure(
          ServerFailure(
            statusCode: 409,
            code: FamilyLinkErrorCode.pendingExists,
            message:
                'Bạn đã gửi yêu cầu tới email này, vui lòng chờ con xác nhận.',
          ),
        ),
      ),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      ),
      skip: 1,
      expect: () => [
        isA<ParentLinkState>()
            .having(
              (s) => s.submitStatus,
              'submit',
              ParentLinkSubmitStatus.failure,
            )
            .having(
              _submitError,
              'error',
              'Bạn đã gửi yêu cầu tới email này, vui lòng chờ con xác nhận.',
            ),
      ],
      verify: (_) => verifyNever(() => repo.getSentRequests()),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should show rate limit message on 429 without code',
      setUp: () => stubCreate(
        const Result.failure(
          ServerFailure(statusCode: 429, message: 'Too many'),
        ),
      ),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      ),
      skip: 1,
      expect: () => [
        isA<ParentLinkState>().having(
          _submitError,
          'error',
          _vi.parentLinkSendRateLimited,
        ),
      ],
    );

    test('submit should ignore second tap while request in flight', () async {
      final completer = Completer<ApiResult<ParentLinkRequestModel?>>();
      when(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ).thenAnswer((_) => completer.future);
      final cubit = ParentLinkCubit(repo);

      final first = cubit.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      );
      await cubit.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      );
      completer.complete(const Result.success(_pending));
      await first;

      verify(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ).called(1);
      await cubit.close();
    });

    blocTest<ParentLinkCubit, ParentLinkState>(
      'cancelRequest success should reload list from server',
      setUp: () {
        when(
          () => repo.cancelRequest('r1'),
        ).thenAnswer((_) async => const Result.success(null));
      },
      build: () => ParentLinkCubit(repo),
      seed: () => const ParentLinkState(
        status: ParentLinkStatus.success,
        sentRequests: [_pending],
      ),
      act: (c) => c.cancelRequest('r1'),
      expect: () => [
        isA<ParentLinkState>().having(
          (s) => s.cancellingRequestId,
          'cancelling',
          'r1',
        ),
        isA<ParentLinkState>()
            .having((s) => s.cancellingRequestId, 'cancelling', isNull)
            .having(_noticeMessage, 'notice', 'Đã huỷ yêu cầu liên kết.'),
        isA<ParentLinkState>().having((s) => s.sentRequests, 'list', isEmpty),
      ],
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'cancelRequest on already-handled request should show error and resync',
      setUp: () {
        when(() => repo.cancelRequest('r1')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(
              statusCode: 409,
              code: FamilyLinkErrorCode.requestNotPending,
              message: 'Yêu cầu này đã được xử lý trước đó.',
            ),
          ),
        );
        when(
          () => repo.getSentRequests(),
        ).thenAnswer((_) async => const Result.success([_accepted]));
      },
      build: () => ParentLinkCubit(repo),
      seed: () => const ParentLinkState(
        status: ParentLinkStatus.success,
        sentRequests: [_pending],
      ),
      act: (c) => c.cancelRequest('r1'),
      skip: 1,
      expect: () => [
        isA<ParentLinkState>()
            .having((s) => s.notice?.isError, 'error', true)
            .having(
              _noticeMessage,
              'msg',
              'Yêu cầu này đã được xử lý trước đó.',
            ),
        isA<ParentLinkState>().having((s) => s.sentRequests, 'list', [
          _accepted,
        ]),
      ],
    );

    test('cancelRequest should ignore second tap while cancelling', () async {
      final completer = Completer<ApiResult<void>>();
      when(() => repo.cancelRequest(any())).thenAnswer((_) => completer.future);
      final cubit = ParentLinkCubit(repo);

      final first = cubit.cancelRequest('r1');
      await cubit.cancelRequest('r1');
      await cubit.submit(
        studentEmail: 'a@b.vn',
        relationship: 'parent',
        studentDateOfBirth: _dob,
      );
      completer.complete(const Result.success(null));
      await first;

      verify(() => repo.cancelRequest(any())).called(1);
      verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      );
      await cubit.close();
    });
    blocTest<ParentLinkCubit, ParentLinkState>(
      'unlinkChild should bump childrenSyncSeq after server succeeds',
      setUp: () => when(
        () => repo.unlinkChild('c1'),
      ).thenAnswer((_) async => const Result.success(null)),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.unlinkChild('c1'),
      expect: () => [
        isA<ParentLinkState>()
            .having((s) => s.unlinkingChildId, 'unlinking', 'c1')
            .having((s) => s.childrenSyncSeq, 'seq', 0),
        isA<ParentLinkState>()
            .having((s) => s.unlinkingChildId, 'unlinking', isNull)
            .having((s) => s.childrenSyncSeq, 'seq', 1)
            .having((s) => s.notice?.isError, 'error', false),
      ],
      verify: (_) => verify(() => repo.unlinkChild('c1')).called(1),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'unlinkChild should keep children list on server error',
      setUp: () => when(() => repo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(ServerFailure(statusCode: 500)),
      ),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.unlinkChild('c1'),
      skip: 1,
      expect: () => [
        isA<ParentLinkState>()
            .having((s) => s.childrenSyncSeq, 'seq', 0)
            .having((s) => s.notice?.isError, 'error', true)
            .having(
              _noticeMessage,
              'msg',
              'Không huỷ được liên kết, vui lòng thử lại.',
            ),
      ],
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'unlinkChild should resync list when backend says LINK_NOT_FOUND',
      setUp: () => when(() => repo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(
            code: FamilyLinkErrorCode.linkNotFound,
            statusCode: 404,
          ),
        ),
      ),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.unlinkChild('c1'),
      skip: 1,
      expect: () => [
        isA<ParentLinkState>()
            .having((s) => s.childrenSyncSeq, 'seq', 1)
            .having(
              _noticeMessage,
              'msg',
              'Không tìm thấy liên kết đang hoạt động.',
            ),
      ],
    );

    test('unlinkChild should ignore second tap while unlinking', () async {
      final completer = Completer<ApiResult<void>>();
      when(() => repo.unlinkChild(any())).thenAnswer((_) => completer.future);
      final cubit = ParentLinkCubit(repo);

      final first = cubit.unlinkChild('c1');
      await cubit.unlinkChild('c1');
      await cubit.unlinkChild('c2');
      completer.complete(const Result.success(null));
      await first;

      verify(() => repo.unlinkChild('c1')).called(1);
      verifyNever(() => repo.unlinkChild('c2'));
      await cubit.close();
    });

    test('should not emit after close when unlink resolves late', () async {
      final pending = Completer<ApiResult<void>>();
      when(() => repo.unlinkChild('c1')).thenAnswer((_) => pending.future);
      final cubit = ParentLinkCubit(repo);

      final unlink = cubit.unlinkChild('c1');
      await cubit.close();
      pending.complete(const Result.success(null));

      // Emit sau close sẽ ném StateError
      await expectLater(unlink, completes);
    });

    test('should not emit after close when cancel resolves late', () async {
      final pending = Completer<ApiResult<void>>();
      when(() => repo.cancelRequest('r1')).thenAnswer((_) => pending.future);
      final cubit = ParentLinkCubit(repo);

      final cancel = cubit.cancelRequest('r1');
      await cubit.close();
      pending.complete(const Result.success(null));

      await expectLater(cancel, completes);
      verifyNever(() => repo.getSentRequests());
    });

    test('should drop stale sent-requests response', () async {
      final first = Completer<ApiResult<List<ParentLinkRequestModel>>>();
      final second = Completer<ApiResult<List<ParentLinkRequestModel>>>();
      final calls = [first, second];
      when(
        () => repo.getSentRequests(),
      ).thenAnswer((_) => calls.removeAt(0).future);
      final cubit = ParentLinkCubit(repo);

      final a = cubit.loadSentRequests();
      final b = cubit.loadSentRequests();
      second.complete(const Result.success([_accepted]));
      await b;
      first.complete(const Result.success([_pending]));
      await a;

      expect(cubit.state.sentRequests, [_accepted]);
      await cubit.close();
    });

    blocTest<ParentLinkCubit, ParentLinkState>(
      'submit should reject missing date of birth without calling API',
      build: () => ParentLinkCubit(repo),
      act: (c) => c.submit(studentEmail: 'a@b.vn', relationship: 'parent'),
      expect: () => [
        isA<ParentLinkState>().having(
          _submitError,
          'error',
          'Vui lòng chọn ngày sinh của con.',
        ),
      ],
      verify: (_) => verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'resendRequest should reuse the date of birth from the old request',
      setUp: () => stubCreate(const Result.success(_pending)),
      build: () => ParentLinkCubit(repo),
      act: (c) => c.resendRequest(
        const ParentLinkRequestModel(
          id: 'r9',
          status: 'rejected',
          studentEmail: 'con@example.com',
          studentDateOfBirth: _dob,
        ),
      ),
      verify: (_) => verify(
        () => repo.createRequest(
          studentEmail: 'con@example.com',
          relationship: 'parent',
          studentDateOfBirth: _dob,
          message: any(named: 'message'),
        ),
      ).called(1),
    );

    blocTest<ParentLinkCubit, ParentLinkState>(
      'resendRequest without date of birth should ask for a new request',
      build: () => ParentLinkCubit(repo),
      act: (c) => c.resendRequest(
        const ParentLinkRequestModel(
          id: 'r9',
          status: 'rejected',
          studentEmail: 'con@example.com',
        ),
      ),
      expect: () => [
        isA<ParentLinkState>()
            .having((s) => s.notice?.isError, 'error', true)
            .having(
              _noticeMessage,
              'msg',
              'Yêu cầu cũ chưa có ngày sinh của con. Hãy gửi yêu cầu mới và nhập ngày sinh.',
            ),
      ],
      verify: (_) => verifyNever(
        () => repo.createRequest(
          studentEmail: any(named: 'studentEmail'),
          relationship: any(named: 'relationship'),
          studentDateOfBirth: any(named: 'studentDateOfBirth'),
          message: any(named: 'message'),
        ),
      ),
    );
  });
}
