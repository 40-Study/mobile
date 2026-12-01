import 'package:flutter/material.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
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
  int _revision = 0;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
              onSubmitted: (_) => setState(() {
                _page = 1;
                _revision++;
              }),
            ),
          ),
          Text(l10n.teacherTagSelectedCount(_selected.length)),
          Expanded(
            child: TeacherAsyncView<dynamic>(
              key: ValueKey(_revision),
              load: () => widget.api.get(
                '/tags/',
                query: {
                  'page': _page,
                  'page_size': 20,
                  'keyword': _search.text.trim(),
                },
              ),
              builder: (context, raw) {
                final tags = teacherList(raw, keys: const ['tags']);
                final total =
                    int.tryParse('${teacherMap(raw)['total']}') ?? tags.length;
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
                          onPressed: _page > 1
                              ? () => setState(() {
                                  _page--;
                                  _revision++;
                                })
                              : null,
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Text(l10n.teacherPageNumber(_page)),
                        IconButton(
                          tooltip: l10n.teacherNextPage,
                          onPressed: _page * 20 < total
                              ? () => setState(() {
                                  _page++;
                                  _revision++;
                                })
                              : null,
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
