import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/contests/contest_certificate_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_detail_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_leaderboard_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_list_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_play_cubit.dart';
import 'package:study/features/student/bloc/contests/contest_result_cubit.dart';
import 'package:study/features/student/data/contests/contest_models.dart';

import 'student_contest_certificate_screen.dart';
import 'student_contest_detail_screen.dart';
import 'student_contest_leaderboard_screen.dart';
import 'student_contest_play_screen.dart';
import 'student_contest_result_screen.dart';
import 'student_contests_screen.dart';

/// Danh sách cuộc thi (tab theo phase + "của tôi").
Future<void> openContests(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => diContainer<ContestListCubit>()..load(),
        child: const StudentContestsScreen(),
      ),
    ),
  );
}

/// Chi tiết cuộc thi theo slug (backend `GET /contests/:slug` chỉ nhận slug).
Future<void> openContest(BuildContext context, String slugOrId) {
  final slug = slugOrId.trim();
  if (slug.isEmpty) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => diContainer<ContestDetailCubit>()..load(slug),
        child: const StudentContestDetailScreen(),
      ),
    ),
  );
}

/// Màn làm bài QUIZ; [resume] = đang làm dở → gọi start ngay (idempotent).
Future<void> openContestPlay(
  BuildContext context,
  ContestSummary contest, {
  required bool resume,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) {
          final cubit = diContainer<ContestPlayCubit>();
          if (resume) cubit.start(contest.id);
          return cubit;
        },
        child: StudentContestPlayScreen(contest: contest),
      ),
    ),
  );
}

Future<void> openContestResult(
  BuildContext context,
  ContestSummary contest, {
  bool replace = false,
}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => BlocProvider(
      create: (_) => diContainer<ContestResultCubit>()..load(contest.id),
      child: StudentContestResultScreen(contest: contest),
    ),
  );
  final navigator = Navigator.of(context);
  return replace ? navigator.pushReplacement(route) : navigator.push(route);
}

Future<void> openContestLeaderboard(
  BuildContext context,
  ContestSummary contest,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => diContainer<ContestLeaderboardCubit>()..load(contest.id),
        child: StudentContestLeaderboardScreen(contest: contest),
      ),
    ),
  );
}

Future<void> openContestCertificate(
  BuildContext context,
  ContestSummary contest,
) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => diContainer<ContestCertificateCubit>()..load(contest.id),
        child: StudentContestCertificateScreen(contest: contest),
      ),
    ),
  );
}
