import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';
import 'package:study/features/student/data/contests/contest_repository.dart';
import 'package:study/features/student/presentation/contests/open_contests.dart';
import 'package:study/features/student/presentation/contests/student_contest_certificate_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_leaderboard_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_play_screen.dart';
import 'package:study/features/student/presentation/contests/student_contest_result_screen.dart';

import '../../bloc/contests/fake_contest_repository.dart';
import '../../fixtures/contest_fixture.dart';

Widget _app(Widget home, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  supportedLocales: appSupportedLocales,
  localizationsDelegates: appLocalizationsDelegates,
  home: home,
);

/// Nút mở màn qua hàm open* để test đúng luồng điều hướng thật.
Widget _launcher(Future<void> Function(BuildContext) open) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(onPressed: () => open(context), child: const Text('go')),
  ),
);

ContestPage<ContestSummary> _page(List<Map<String, dynamic>> items) =>
    ContestPage.tryParse(pageJson(items), ContestSummary.tryParse)!;

final _summary = ContestSummary.tryParse(contestSummaryJson())!;

void main() {
  group('Student contest screens', () {
    late FakeContestRepository repo;

    setUp(() {
      repo = FakeContestRepository();
      GetIt.instance
        ..registerSingleton<ContestRepository>(repo)
        ..registerFactory(() => ContestListCubit(repo))
        ..registerFactory(() => ContestDetailCubit(repo))
        ..registerFactory(() => ContestPlayCubit(repo))
        ..registerFactory(() => ContestResultCubit(repo))
        ..registerFactory(() => ContestLeaderboardCubit(repo))
        ..registerFactory(() => ContestCertificateCubit(repo));
    });
    tearDown(() => GetIt.instance.reset());

    Future<void> openList(WidgetTester tester, Locale locale) async {
      await tester.pumpWidget(_app(_launcher(openContests), locale: locale));
      await tester.tap(find.text('go'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('should render list in Vietnamese', (tester) async {
      await openList(tester, const Locale('vi'));
      repo.listResponses.single.complete(
        Result.success(_page([contestSummaryJson()])),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cuộc thi'), findsOneWidget);
      expect(find.text('Cuộc thi của tôi'), findsOneWidget);
      expect(find.text('Thử thách JavaScript ES6+'), findsOneWidget);
      expect(find.text('Trắc nghiệm'), findsOneWidget);
      expect(find.textContaining('30 phút'), findsOneWidget);
      expect(find.textContaining('2/100 người tham gia'), findsOneWidget);
    });

    testWidgets('should render empty mine tab in English', (tester) async {
      await openList(tester, const Locale('en'));
      repo.listResponses.single.complete(Result.success(_page([])));
      await tester.pumpAndSettle();
      expect(find.text('No contests yet'), findsOneWidget);

      await tester.tap(find.text('My contests'));
      await tester.pump();
      expect(repo.listCalls.last.$1, ContestListTab.mine);
      repo.listResponses.last.complete(Result.success(_page([])));
      await tester.pumpAndSettle();
      expect(find.text('You have not joined any contest yet'), findsOneWidget);
    });

    testWidgets('should switch filter on horizontal swipe', (tester) async {
      await openList(tester, const Locale('vi'));
      repo.listResponses.single.complete(
        Result.success(_page([contestSummaryJson()])),
      );
      await tester.pumpAndSettle();

      final list = find.byKey(const Key('contest_list_swipe'));
      // Vuốt trái → tab kế tiếp
      await tester.fling(list, const Offset(-300, 0), 1000);
      await tester.pump();
      expect(repo.listCalls.last.$1, ContestListTab.active);
      repo.listResponses.last.complete(Result.success(_page([])));
      await tester.pumpAndSettle();

      // Vuốt phải → quay lại tab trước
      await tester.fling(list, const Offset(300, 0), 1000);
      await tester.pump();
      expect(repo.listCalls.last.$1, ContestListTab.all);
      repo.listResponses.last.complete(Result.success(_page([])));
      await tester.pumpAndSettle();

      // Tab đầu vuốt phải → không gọi thêm
      final calls = repo.listCalls.length;
      await tester.fling(list, const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(repo.listCalls, hasLength(calls));
    });

    testWidgets('should show error and retry', (tester) async {
      await openList(tester, const Locale('vi'));
      repo.listResponses.single.complete(
        const Result.failure(NetworkFailure()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Không tải được cuộc thi'), findsOneWidget);

      await tester.tap(find.byKey(const Key('contest_retry')));
      await tester.pump();
      expect(repo.listCalls, hasLength(2));
      repo.listResponses.last.complete(
        Result.success(_page([contestSummaryJson()])),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thử thách JavaScript ES6+'), findsOneWidget);
    });

    Future<void> openDetail(WidgetTester tester, {Locale? locale}) async {
      await tester.pumpWidget(
        _app(
          _launcher((c) => openContest(c, contestSlug)),
          locale: locale ?? const Locale('vi'),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
    }

    testWidgets('should allow joining CODING contest without web notice', (
      tester,
    ) async {
      repo.detailResult = Result.success(
        ContestDetail.tryParse(
          contestDetailJson(type: 'CODING', canJoin: true),
        )!,
      );
      await openDetail(tester);

      // Coding làm trên app: đăng ký như quiz, không còn ghi chú "làm trên web"
      expect(
        find.text('Cuộc thi lập trình làm trên web 40Study.'),
        findsNothing,
      );
      expect(find.byKey(const Key('contest_join')), findsOneWidget);
      expect(find.byKey(const Key('contest_start')), findsNothing);
    });

    testWidgets('should join quiz contest then show start', (tester) async {
      repo
        ..detailResult = Result.success(
          ContestDetail.tryParse(contestDetailJson(canJoin: true))!,
        )
        ..joinCompleter = Completer();
      await openDetail(tester, locale: const Locale('en'));

      expect(
        find.text('Rank 1 · Certificate · Voucher: Giảm 50%'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('contest_join')));
      await tester.pump();
      repo.detailResult = Result.success(
        ContestDetail.tryParse(
          contestDetailJson(participation: participationJson()),
        )!,
      );
      repo.joinCompleter!.complete(const Result.success(null));
      await tester.pumpAndSettle();

      expect(repo.joinCalls, 1);
      expect(find.byKey(const Key('contest_start')), findsOneWidget);
    });

    testWidgets('should show join block reason from server', (tester) async {
      repo.detailResult = Result.success(
        ContestDetail.tryParse(
          contestDetailJson(blockReason: 'COURSE_REQUIRED'),
        )!,
      );
      await openDetail(tester);
      expect(
        find.text('Cuộc thi chỉ dành cho học viên của khoá học liên kết.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('contest_join')), findsNothing);
    });

    testWidgets('should not show retry for not found detail', (tester) async {
      repo.detailResult = const Result.failure(
        ServerFailure(statusCode: 404, code: 'CONTEST_NOT_FOUND'),
      );
      await openDetail(tester);
      expect(find.text('Không tìm thấy cuộc thi.'), findsOneWidget);
      expect(find.byKey(const Key('contest_retry')), findsNothing);
    });

    testWidgets('should play, block double submit and show server score', (
      tester,
    ) async {
      repo.startResult = Result.success(
        ContestSession.tryParse(
          startJson(
            serverTime: DateTime.now().toUtc().toIso8601String(),
            deadline: DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 29, seconds: 30))
                .toIso8601String(),
          ),
        )!,
      );
      final cubit = ContestPlayCubit(repo);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestPlayScreen(contest: _summary),
          ),
        ),
      );
      expect(find.text('Bắt đầu làm bài'), findsOneWidget);
      await tester.tap(find.byKey(const Key('contest_ready_start')));
      await tester.pump();

      expect(find.text('let có hoisting không?'), findsOneWidget);
      expect(find.textContaining('29:'), findsOneWidget);
      await tester.tap(find.byKey(const Key('contest_option_$o1a')));
      await tester.pump();
      expect(find.text('Đã trả lời 1/3 câu'), findsOneWidget);

      await tester.tap(find.byKey(const Key('contest_submit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('contest_submit_confirm')));
      await tester.pump();
      expect(repo.submitCompleters, hasLength(1));
      // Đang nộp: nút bị khoá
      final button = tester.widget<FilledButton>(
        find.byKey(const Key('contest_submit')),
      );
      expect(button.onPressed, isNull);

      repo.submitCompleters.single.complete(
        const Result.success(ContestSubmitResult(score: 10, totalPoints: 30)),
      );
      await tester.pump();
      expect(find.textContaining('Điểm máy chủ chấm: 10/30'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('should show submit error and keep answers', (tester) async {
      repo.startResult = Result.success(
        ContestSession.tryParse(
          startJson(
            serverTime: DateTime.now().toUtc().toIso8601String(),
            deadline: DateTime.now()
                .toUtc()
                .add(const Duration(minutes: 30))
                .toIso8601String(),
          ),
        )!,
      );
      final cubit = ContestPlayCubit(repo);
      await cubit.start(contestId);
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestPlayScreen(contest: _summary),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.tap(find.byKey(const Key('contest_option_$o1b')));
      await tester.pump();
      final f = cubit.submit();
      repo.submitCompleters.single.complete(
        const Result.failure(NetworkFailure()),
      );
      await f;
      await tester.pump();

      expect(find.byKey(const Key('contest_submit_error')), findsOneWidget);
      expect(find.text('Submit again'), findsOneWidget);
      expect(find.text('Answered 1/3'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('should show pending rank and answers time on result', (
      tester,
    ) async {
      repo.myResultValue = Result.success(
        ContestMyResult.tryParse(myResultJson())!,
      );
      final cubit = ContestResultCubit(repo);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestResultScreen(contest: _summary),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kết quả của bạn'), findsOneWidget);
      expect(find.text('20/30'), findsOneWidget);
      expect(find.text('Chưa chốt'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('Đáp án công bố lúc'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Đáp án công bố lúc'), findsOneWidget);
      expect(find.byKey(const Key('contest_result_certificate')), findsNothing);
      await cubit.close();
    });

    testWidgets('should show award and review once answers open', (
      tester,
    ) async {
      repo.myResultValue = Result.success(
        ContestMyResult.tryParse(myResultJson(answersOpen: true))!,
      );
      final cubit = ContestResultCubit(repo);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestResultScreen(contest: _summary),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Certificate no. CT-2026-0001'), findsOneWidget);
      expect(find.text('Code: WIN50'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Explanation: TDZ'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Correct'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('should list leaderboard and mark me', (tester) async {
      repo.leaderboardValue = Result.success(
        ContestLeaderboardPage(
          page: ContestPage.tryParse(
            leaderboardJson(),
            ContestLeaderboardEntry.tryParse,
          )!,
          finalized: true,
        ),
      );
      final cubit = ContestLeaderboardCubit(repo);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestLeaderboardScreen(contest: _summary),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Học viên A'), findsOneWidget);
      expect(find.text('Học viên B (Bạn)'), findsOneWidget);
      expect(find.textContaining('Xếp hạng chính thức'), findsOneWidget);
      await cubit.close();
    });

    testWidgets('should explain hidden leaderboard without retry', (
      tester,
    ) async {
      repo.leaderboardValue = const Result.failure(
        ServerFailure(statusCode: 403, code: 'CONTEST_LEADERBOARD_HIDDEN'),
      );
      final cubit = ContestLeaderboardCubit(repo);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestLeaderboardScreen(contest: _summary),
          ),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('The leaderboard is shown after the contest ends.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('contest_retry')), findsNothing);
      await cubit.close();
    });

    testWidgets('should render certificate from API', (tester) async {
      repo.certificateValue = Result.success(
        ContestCertificate.tryParse(certificateJson())!,
      );
      final cubit = ContestCertificateCubit(repo);
      unawaited(cubit.load(contestId));
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: StudentContestCertificateScreen(contest: _summary),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Học viên B'), findsOneWidget);
      expect(find.text('Số chứng nhận: CT-2026-0001'), findsOneWidget);
      expect(find.text('Đạt hạng 1'), findsOneWidget);
      await cubit.close();
    });
  });
}
