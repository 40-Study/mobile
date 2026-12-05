import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/live/student_live_assignments_cubit.dart';
import 'package:study/features/student/presentation/assignments/student_assignment_detail_screen.dart';
import 'package:study/l10n/app_localizations.dart';

class StudentLiveAssignmentsPanel extends StatelessWidget {
  const StudentLiveAssignmentsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<StudentLiveAssignmentsCubit>();
    return BlocBuilder<
      StudentLiveAssignmentsCubit,
      StudentLiveAssignmentsState
    >(
      builder: (context, state) => RefreshIndicator(
        onRefresh: cubit.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (state.loading) const LinearProgressIndicator(),
            if (state.failed)
              ListTile(
                title: Text(l10n.studentAssignmentsLoadFailed),
                trailing: TextButton(
                  onPressed: state.loading ? null : cubit.refresh,
                  child: Text(l10n.retry),
                ),
              ),
            if (!state.loading && !state.failed && state.items.isEmpty)
              ListTile(title: Text(l10n.studentAssignmentsEmptyTab)),
            for (final assignment in state.items)
              ListTile(
                key: ValueKey('live_assignment_${assignment.id}'),
                leading: const Icon(Icons.assignment_outlined),
                title: Text(assignment.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) =>
                          StudentAssignmentDetailScreen(assignment: assignment),
                    ),
                  );
                  if (context.mounted) await cubit.refresh();
                },
              ),
            if (state.hasMore)
              TextButton(
                onPressed: state.loading ? null : cubit.loadMore,
                child: Text(l10n.studentLiveAssignmentsMore),
              ),
          ],
        ),
      ),
    );
  }
}
