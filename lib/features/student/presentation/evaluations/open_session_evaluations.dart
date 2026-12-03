import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluation_detail_cubit.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluations_cubit.dart';
import 'package:study/features/student/data/evaluations/session_evaluation_repository.dart';

import 'session_evaluation_detail_screen.dart';
import 'session_evaluations_screen.dart';

// Repo nhẹ (chỉ bọc Dio) nên tạo tại chỗ, không cần đăng ký DI
SessionEvaluationRepository _repository() =>
    SessionEvaluationRepository(diContainer<Dio>());

Future<void> openSessionEvaluations(BuildContext context) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => SessionEvaluationsCubit(_repository())..load(),
          child: const SessionEvaluationsScreen(),
        ),
      ),
    );

Future<void> openSessionEvaluationDetail(BuildContext context, String id) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) =>
              SessionEvaluationDetailCubit(_repository(), id)..load(),
          child: const SessionEvaluationDetailScreen(),
        ),
      ),
    );
