import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/features/teacher/repository/teacher_course_repository.dart';
import 'package:study/features/teacher/repository/teacher_course_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';

class CourseTagPicker extends StatefulWidget {
  const CourseTagPicker({super.key, required this.api, required this.initial});
  final TeacherApi api;
  final List<Map<String, dynamic>> initial;
  @override
  State<CourseTagPicker> createState() => _CourseTagPickerState();
}

class _CourseTagPickerState extends State<CourseTagPicker> {
  late final _selected = {
    for (final tag in widget.initial) '${tag['id']}': tag,
  };
  final _search = TextEditingController();
  int _page = 1;
  String _keyword = '';
  late final _cubit = TeacherLoadCubit<TeacherCoursePage>(
    () => teacherRepo<TeacherCourseRepository>(
      widget.api,
      TeacherCourseRepositoryImpl.new,
    ).tags(page: _page, keyword: _keyword),
  )..load();
  @override
  void dispose() {
    _cubit.close();
    _search.dispose();
    super.dispose();
  }

  // Trang/từ khoá đổi → tải lại (cubit bỏ response của trang cũ)
  void _go(int page) {
    _page = page;
    _keyword = _search.text.trim();
    _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherCourseTagPick),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _selected.values.toList()),
            child: Text(l10n.apply),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l10n.teacherTagSearch,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _go(1),
            ),
          ),
          Text(l10n.teacherTagSelectedCount(_selected.length)),
          Expanded(
            child:
                BlocBuilder<
                  TeacherLoadCubit<TeacherCoursePage>,
                  TeacherLoadState<TeacherCoursePage>
                >(
                  bloc: _cubit,
                  builder: (context, state) =>
                      TeacherLoadView<TeacherCoursePage>(
                        state: state,
                        onRetry: _cubit.load,
                        builder: _list,
                      ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, TeacherCoursePage page) {
    final l10n = AppLocalizations.of(context)!;
    final tags = page.items;
    final total = page.total;
    return ListView(
      children: [
        if (tags.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.teacherTagEmpty),
          ),
        for (final tag in tags)
          CheckboxListTile(
            title: Text('${tag['name']}'),
            value: _selected.containsKey('${tag['id']}'),
            onChanged: (value) => setState(() {
              if (value == true) {
                _selected['${tag['id']}'] = tag;
              } else {
                _selected.remove('${tag['id']}');
              }
            }),
          ),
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
