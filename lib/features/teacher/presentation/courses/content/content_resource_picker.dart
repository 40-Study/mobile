import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherContentResourcePicker extends StatefulWidget {
  const TeacherContentResourcePicker({
    required this.api,
    required this.type,
    required this.lessonId,
  });
  final TeacherApi api;
  final String type;
  final String lessonId;
  @override
  State<TeacherContentResourcePicker> createState() =>
      _TeacherContentResourcePickerState();
}

class _TeacherContentResourcePickerState
    extends State<TeacherContentResourcePicker> {
  int _page = 1;
  late final _cubit = TeacherLoadCubit<TeacherCoursePage>(
    () => teacherRepo<TeacherCourseContentRepository>(
      widget.api,
      TeacherCourseContentRepositoryImpl.new,
    ).resources(widget.type, lessonId: widget.lessonId, page: _page),
  )..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _go(int page) {
    _page = page;
    _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.type == 'quiz'
              ? l10n.teacherResourceQuizTitle
              : l10n.teacherResourceExerciseTitle,
        ),
      ),
      body:
          BlocBuilder<
            TeacherLoadCubit<TeacherCoursePage>,
            TeacherLoadState<TeacherCoursePage>
          >(
            bloc: _cubit,
            builder: (context, state) => TeacherLoadView<TeacherCoursePage>(
              state: state,
              onRetry: _cubit.load,
              builder: _list,
            ),
          ),
    );
  }

  Widget _list(BuildContext context, TeacherCoursePage page) {
    final l10n = AppLocalizations.of(context)!;
    final items = page.items;
    final total = page.total;
    return ListView(
      children: [
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.teacherResourceEmpty),
          ),
        for (final item in items)
          ListTile(
            title: Text('${item['title']}'),
            subtitle: Text(
              widget.type == 'quiz'
                  ? l10n.teacherResourceQuestionCount(
                      int.tryParse('${item['question_count']}') ?? 0,
                    )
                  : '${item['difficulty'] ?? ''}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pop(context, item),
          ),
        if (widget.type != 'quiz')
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: l10n.teacherPreviousPage,
                onPressed: _page > 1 ? () => _go(_page - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              Text(l10n.teacherPageNumber(_page)),
              IconButton(
                tooltip: l10n.teacherNextPage,
                onPressed: _page * TeacherCourseRepository.pageSize < total
                    ? () => _go(_page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
      ],
    );
  }
}
