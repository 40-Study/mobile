import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/evaluations/session_evaluation_detail_cubit.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

import 'widgets/session_evaluation_body.dart';
import 'widgets/session_evaluation_labels.dart';

/// Chi tiết 1 đánh giá buổi học (GET /me/session-evaluations/:evalId).
class SessionEvaluationDetailScreen extends StatelessWidget {
  const SessionEvaluationDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentEvalDetailTitle)),
      body:
          BlocBuilder<
            SessionEvaluationDetailCubit,
            SessionEvaluationDetailState
          >(
            builder: (context, state) {
              final cubit = context.read<SessionEvaluationDetailCubit>();
              if (state.detail case final detail?) {
                return RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(
                      top: AppSpacing.md,
                      bottom: AppSpacing.xxl,
                    ),
                    children: [SessionEvaluationBody(detail: detail)],
                  ),
                );
              }
              if (state.failure case final failure?) {
                return AppStateView(
                  icon: Icons.cloud_off_rounded,
                  isError: true,
                  title: sessionEvaluationFailureText(l10n, failure),
                  actionLabel: l10n.tryAgainButton,
                  onAction: cubit.load,
                );
              }
              return const Center(child: CircularProgressIndicator());
            },
          ),
    );
  }
}
