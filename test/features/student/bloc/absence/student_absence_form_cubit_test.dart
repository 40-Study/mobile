import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/student/bloc/absence/student_absence_form_cubit.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';

class _Repo extends Mock implements StudentAbsenceRepository {}

const _warnStats = AbsenceStats(
  month: '2026-12',
  monthAbsences: 3,
  classSessions: 8,
  classAbsences: 2,
  warnings: [AbsenceWarning(code: AbsenceWarningCode.monthly)],
);

const _created = AbsenceRequest(
  id: 'r1',
  sessionId: 's1',
  status: AbsenceRequestStatus.pending,
  requesterRole: AbsenceRequesterRole.student,
);

AbsencePreview _preview(AbsenceStats stats) =>
    AbsencePreview(sessionId: 's1', stats: stats);

void main() {
  group('StudentAbsenceFormCubit', () {
    late _Repo repo;

    setUp(() => repo = _Repo());

    StudentAbsenceFormCubit build() =>
        StudentAbsenceFormCubit(repo, sessionId: 's1');

    void stubCreate(bool confirm, AbsenceSubmitResult result) => when(
      () => repo.createRequest(
        sessionId: 's1',
        reason: 'Ốm',
        confirmWarnings: confirm,
      ),
    ).thenAnswer((_) async => result);

    test('should submit confirm_warnings=false without warnings', () async {
      when(
        () => repo.preview('s1'),
      ).thenAnswer((_) async => Result.success(_preview(const AbsenceStats())));
      stubCreate(false, const Result.success(_created));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadPreview();
      expect(cubit.state.previewStatus, StudentAbsencePreviewStatus.ready);
      expect(cubit.state.showsWarnings, isFalse);
      await cubit.submit('  Ốm  ');
      expect(cubit.state.submitStatus, StudentAbsenceSubmitStatus.success);
      expect(cubit.state.created, _created);
      verify(
        () => repo.createRequest(
          sessionId: 's1',
          reason: 'Ốm',
          confirmWarnings: false,
        ),
      ).called(1);
    });

    test('should show warnings and confirm when preview warns', () async {
      when(
        () => repo.preview('s1'),
      ).thenAnswer((_) async => Result.success(_preview(_warnStats)));
      stubCreate(true, const Result.success(_created));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadPreview();
      // Nút đổi thành "Vẫn gửi đơn" (showsWarnings)
      expect(cubit.state.showsWarnings, isTrue);
      expect(cubit.state.stats, _warnStats);
      await cubit.submit('Ốm');
      expect(cubit.state.submitStatus, StudentAbsenceSubmitStatus.success);
    });

    test('should show 409 warnings and not resend automatically', () async {
      when(
        () => repo.preview('s1'),
      ).thenAnswer((_) async => Result.success(_preview(const AbsenceStats())));
      stubCreate(
        false,
        const Result.failure(
          AbsenceSubmitError(
            ServerFailure(code: kErrAbsenceConfirmRequired, statusCode: 409),
            stats: _warnStats,
          ),
        ),
      );
      stubCreate(true, const Result.success(_created));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadPreview();
      await cubit.submit('Ốm');
      expect(cubit.state.submitStatus, StudentAbsenceSubmitStatus.failure);
      expect(cubit.state.submitFailure?.code, kErrAbsenceConfirmRequired);
      expect(cubit.state.stats, _warnStats);
      expect(cubit.state.showsWarnings, isTrue);
      expect(cubit.state.canSubmit, isTrue);
      verifyNever(
        () => repo.createRequest(
          sessionId: 's1',
          reason: 'Ốm',
          confirmWarnings: true,
        ),
      );
      // Người dùng bấm "Vẫn gửi đơn" → lần này mới gửi kèm xác nhận
      await cubit.submit('Ốm');
      expect(cubit.state.submitStatus, StudentAbsenceSubmitStatus.success);
    });

    test('should block form after 422 session already started', () async {
      when(
        () => repo.preview('s1'),
      ).thenAnswer((_) async => Result.success(_preview(const AbsenceStats())));
      stubCreate(
        false,
        const Result.failure(
          AbsenceSubmitError(
            ServerFailure(code: kErrSessionAlreadyStarted, statusCode: 422),
          ),
        ),
      );
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadPreview();
      await cubit.submit('Ốm');
      expect(cubit.state.previewStatus, StudentAbsencePreviewStatus.blocked);
      expect(cubit.state.blockFailure?.code, kErrSessionAlreadyStarted);
      expect(cubit.state.canSubmit, isFalse);
      await cubit.submit('Ốm');
      verify(
        () => repo.createRequest(
          sessionId: 's1',
          reason: 'Ốm',
          confirmWarnings: false,
        ),
      ).called(1);
    });

    test(
      'should block on preview 422 but allow submit after network error',
      () async {
        when(() => repo.preview('s1')).thenAnswer(
          (_) async => const Result.failure(
            ServerFailure(code: kErrSessionAlreadyStarted, statusCode: 422),
          ),
        );
        final blocked = build();
        addTearDown(blocked.close);
        await blocked.loadPreview();
        expect(
          blocked.state.previewStatus,
          StudentAbsencePreviewStatus.blocked,
        );
        expect(blocked.state.canSubmit, isFalse);

        when(
          () => repo.preview('s1'),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        final offline = build();
        addTearDown(offline.close);
        await offline.loadPreview();
        expect(offline.state.previewStatus, StudentAbsencePreviewStatus.ready);
        expect(offline.state.canSubmit, isTrue);
        expect(offline.state.showsWarnings, isFalse);
      },
    );

    test('should not submit blank or too long reason', () async {
      when(
        () => repo.preview('s1'),
      ).thenAnswer((_) async => Result.success(_preview(const AbsenceStats())));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.loadPreview();
      await cubit.submit('   ');
      await cubit.submit('a' * (kAbsenceReasonMaxLength + 1));
      verifyNever(
        () => repo.createRequest(
          sessionId: any(named: 'sessionId'),
          reason: any(named: 'reason'),
          confirmWarnings: any(named: 'confirmWarnings'),
        ),
      );
    });
  });
}
