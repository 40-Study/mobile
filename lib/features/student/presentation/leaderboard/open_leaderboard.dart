import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/leaderboard/leaderboard_cubit.dart';
import 'package:study/features/student/presentation/leaderboard/leaderboard_screen.dart';

Future<void> openLeaderboard(BuildContext context) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => diContainer<LeaderboardCubit>()..load(),
          child: const LeaderboardScreen(),
        ),
      ),
    );
