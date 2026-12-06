import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_conversation_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

class TeacherCourseMembersScreen extends StatefulWidget {
  const TeacherCourseMembersScreen({
    super.key,
    this.api,
    required this.courseId,
  });
  final TeacherApi? api;
  final String courseId;
  @override
  State<TeacherCourseMembersScreen> createState() =>
      _TeacherCourseMembersScreenState();
}

class _TeacherCourseMembersScreenState
    extends State<TeacherCourseMembersScreen> {
  // Màn trò chuyện cần TeacherApi; lấy từ DI/tham số
  late final api = teacherRepo<TeacherApi>(widget.api, (a) => a);
  late final _repo = teacherRepo<TeacherCourseRepository>(
    widget.api,
    TeacherCourseRepositoryImpl.new,
  );
  late final _cubit = TeacherLoadCubit<List<Map<String, dynamic>>>(
    () => _repo.enrollments(widget.courseId),
  )..load();
  int filter = 0;
  String search = '';
  bool messaging = false;

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  // Một hành động → gọi repository trực tiếp, khoá nút bằng cờ cục bộ
  Future<void> message(Map<String, dynamic> item) async {
    if (messaging) return;
    setState(() => messaging = true);
    final result = await teacherRepo<TeacherMessagingRepository>(
      widget.api,
      TeacherMessagingRepositoryImpl.new,
    ).directConversation(item['user_id']);
    if (!mounted) return;
    switch (result) {
      case Success(value: final id):
        await teacherPush<void>(
          context,
          TeacherConversationScreen(
            api: api,
            conversationId: id,
            title: '${item['user_name'] ?? ''}',
          ),
        );
      case FailureResult(error: final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              teacherFailureMessage(
                failure,
                l10n: AppLocalizations.of(context),
              ),
            ),
          ),
        );
    }
    if (mounted) setState(() => messaging = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherEnrollmentsTitle)),
      body:
          BlocBuilder<
            TeacherLoadCubit<List<Map<String, dynamic>>>,
            TeacherLoadState<List<Map<String, dynamic>>>
          >(
            bloc: _cubit,
            builder: (context, state) =>
                TeacherLoadView<List<Map<String, dynamic>>>(
                  state: state,
                  onRetry: _cubit.load,
                  builder: _body,
                ),
          ),
    );
  }

  Widget _body(BuildContext context, List<Map<String, dynamic>> all) {
    final l10n = AppLocalizations.of(context)!;
    final items = all.where((e) {
      final done = e['completed_at'] != null;
      return '${e['user_name'] ?? ''}'.toLowerCase().contains(
            search.toLowerCase(),
          ) &&
          (filter == 0 || (filter == 2 ? done : !done));
    }).toList();
    return ListView(
      children: [
        Padding(
          padding: AppSpacing.paddingScreenAll,
          child: TextField(
            decoration: InputDecoration(
              labelText: l10n.teacherCourseMembersSearch,
            ),
            onChanged: (v) => setState(() => search = v),
          ),
        ),
        TeacherFilterChips(
          labels: [
            l10n.teacherFilterAll,
            l10n.teacherCourseLearning,
            l10n.teacherCourseCompleted,
          ],
          selected: filter,
          onSelected: (v) => setState(() => filter = v),
        ),
        Padding(
          padding: AppSpacing.paddingScreenAll,
          child: Text(
            '${all.length}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (items.isEmpty)
          Padding(
            padding: AppSpacing.paddingScreenAll,
            child: Text(l10n.teacherEnrollmentsEmpty),
          ),
        ...teacherDivided(context, [
          for (final item in items)
            AppListRow(
              title: '${item['user_name'] ?? ''}',
              subtitle: l10n.teacherEnrollmentsSubtitle(
                '${item['progress_percentage'] ?? 0}',
                teacherDisplayDate(item['enrolled_at']).split(' · ').first,
              ),
              trailing: item['user_id'] == null
                  ? null
                  : IconButton(
                      tooltip: l10n.teacherAdvancedMessagesTitle,
                      icon: const Icon(Icons.chat_bubble_outline),
                      onPressed: messaging ? null : () => message(item),
                    ),
            ),
        ]),
      ],
    );
  }
}
