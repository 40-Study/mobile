import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/reports/my_reports_cubit.dart';
import 'package:study/features/student/bloc/reports/report_sheet_cubit.dart';
import 'package:study/features/student/data/reports/report_models.dart';
import 'package:study/features/student/data/reports/reports_repository.dart';

class _Repo extends Mock implements ReportsRepository {}

StudentReport _report(String id) => StudentReport(
  id: id,
  type: null,
  reason: null,
  status: ReportStatus.pending,
);

void main() {
  setUpAll(() {
    registerFallbackValue(ReportTargetType.course);
    registerFallbackValue(ReportReason.spam);
  });

  group('ReportSheetCubit', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    void stubCreate(ApiResult<void> result) => when(
      () => repo.create(
        type: any(named: 'type'),
        id: any(named: 'id'),
        reason: any(named: 'reason'),
        description: any(named: 'description'),
      ),
    ).thenAnswer((_) async => result);

    blocTest<ReportSheetCubit, ReportSheetState>(
      'should not submit without a reason',
      build: () => ReportSheetCubit(repo, type: ReportTargetType.user, id: 'u'),
      act: (c) => c.submit('x'),
      expect: () => <ReportSheetState>[],
      verify: (_) => verifyNever(
        () => repo.create(
          type: any(named: 'type'),
          id: any(named: 'id'),
          reason: any(named: 'reason'),
          description: any(named: 'description'),
        ),
      ),
    );

    blocTest<ReportSheetCubit, ReportSheetState>(
      'should emit success and send chosen reason once',
      setUp: () => stubCreate(const Result.success(null)),
      build: () => ReportSheetCubit(repo, type: ReportTargetType.user, id: 'u'),
      act: (c) async {
        c.selectReason(ReportReason.harassment);
        final first = c.submit('note');
        await c.submit('note');
        await first;
      },
      expect: () => const [
        ReportSheetState(reason: ReportReason.harassment),
        ReportSheetState(
          status: ReportSheetStatus.submitting,
          reason: ReportReason.harassment,
        ),
        ReportSheetState(
          status: ReportSheetStatus.success,
          reason: ReportReason.harassment,
        ),
      ],
      verify: (_) => verify(
        () => repo.create(
          type: ReportTargetType.user,
          id: 'u',
          reason: ReportReason.harassment,
          description: 'note',
        ),
      ).called(1),
    );

    blocTest<ReportSheetCubit, ReportSheetState>(
      'should map duplicate code to duplicate status',
      setUp: () => stubCreate(
        const Result.failure(
          ServerFailure(code: reportDuplicateCode, statusCode: 400),
        ),
      ),
      build: () =>
          ReportSheetCubit(repo, type: ReportTargetType.course, id: 'c'),
      act: (c) {
        c.selectReason(ReportReason.spam);
        return c.submit('');
      },
      skip: 2,
      expect: () => [
        isA<ReportSheetState>()
            .having((s) => s.status, 'status', ReportSheetStatus.duplicate)
            .having((s) => s.canSubmit, 'canSubmit', isFalse),
      ],
    );

    blocTest<ReportSheetCubit, ReportSheetState>(
      'should keep form editable after generic failure',
      setUp: () => stubCreate(const Result.failure(NetworkFailure())),
      build: () =>
          ReportSheetCubit(repo, type: ReportTargetType.course, id: 'c'),
      act: (c) {
        c.selectReason(ReportReason.spam);
        return c.submit('');
      },
      skip: 2,
      expect: () => [
        isA<ReportSheetState>()
            .having((s) => s.status, 'status', ReportSheetStatus.failure)
            .having((s) => s.canSubmit, 'canSubmit', isTrue),
      ],
    );
  });

  group('MyReportsCubit', () {
    late _Repo repo;
    setUp(() => repo = _Repo());

    blocTest<MyReportsCubit, MyReportsState>(
      'should load first page then append next page without duplicates',
      setUp: () {
        when(() => repo.myReports()).thenAnswer(
          (_) async => Result.success(
            StudentReportPage(
              items: [_report('a'), _report('b')],
              total: 3,
              page: 1,
            ),
          ),
        );
        when(() => repo.myReports(page: 2)).thenAnswer(
          (_) async => Result.success(
            StudentReportPage(
              items: [_report('b'), _report('c')],
              total: 3,
              page: 2,
            ),
          ),
        );
      },
      build: () => MyReportsCubit(repo),
      act: (c) async {
        await c.load();
        await c.loadMore();
        await c.loadMore();
      },
      verify: (c) {
        expect(c.state.items.map((r) => r.id), ['a', 'b', 'c']);
        expect(c.state.hasMore, isFalse);
        verify(() => repo.myReports(page: 2)).called(1);
      },
    );

    blocTest<MyReportsCubit, MyReportsState>(
      'should emit failure on error',
      setUp: () => when(
        () => repo.myReports(),
      ).thenAnswer((_) async => const Result.failure(UnknownFailure())),
      build: () => MyReportsCubit(repo),
      act: (c) => c.load(),
      expect: () => [
        const MyReportsState(status: MyReportsStatus.loading),
        const MyReportsState(
          status: MyReportsStatus.failure,
          failure: UnknownFailure(),
        ),
      ],
    );
  });
}
