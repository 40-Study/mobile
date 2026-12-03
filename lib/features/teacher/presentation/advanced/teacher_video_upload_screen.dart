import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:study/ui/components/app_list_row.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/theme/theme.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/video_upload_controller.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';

class TeacherVideoUploadScreen extends StatefulWidget {
  const TeacherVideoUploadScreen({
    super.key,
    this.api,
    this.courseId,
    this.onUploaded,
  });
  final TeacherApi? api;
  final String? courseId;
  final ValueChanged<Map<String, dynamic>>? onUploaded;
  @override
  State<TeacherVideoUploadScreen> createState() =>
      _TeacherVideoUploadScreenState();
}

class _TeacherVideoUploadScreenState extends State<TeacherVideoUploadScreen> {
  late final api = widget.api ?? TeacherApi();
  late final controller = TeacherVideoUploadController(api: api);
  String? courseId;
  PlatformFile? file;
  String? resumeId;
  int revision = 0;
  @override
  void initState() {
    super.initState();
    courseId = widget.courseId;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final selected = await FilePicker.pickFiles(type: FileType.video);
      if (mounted && selected != null) {
        setState(() => file = selected.files.single);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(teacherErrorMessage(e, l10n: l10n))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.teacherVideoTitle)),
        bottomNavigationBar: controller.result != null
            ? widget.onUploaded != null
                  ? null
                  : SafeArea(
                      child: Padding(
                        padding: AppSpacing.paddingScreenAll,
                        child: FilledButton.icon(
                          icon: const Icon(Icons.upload),
                          label: Text(l10n.teacherVideoPick),
                          onPressed: () async {
                            await pick();
                            if (mounted && file != null)
                              setState(() {
                                controller.result = null;
                                controller.session = null;
                                resumeId = null;
                              });
                          },
                        ),
                      ),
                    )
            : SafeArea(
                child: Padding(
                  padding: AppSpacing.paddingScreenAll,
                  child: FilledButton(
                    onPressed:
                        controller.busy ||
                            file?.path == null ||
                            courseId == null
                        ? null
                        : () async {
                            await controller.upload(
                              file: File(file!.path!),
                              fileName: file!.name,
                              resourceId: courseId!,
                              resumeId:
                                  resumeId ??
                                  TeacherVideoUploadController.uploadIdOf(
                                    controller.session,
                                  ),
                            );
                            if (mounted) setState(() => revision++);
                          },
                    child: Text(
                      resumeId != null || controller.session != null
                          ? l10n.teacherVideoResume
                          : l10n.teacherVideoStart,
                    ),
                  ),
                ),
              ),
        body: ListView(
          padding: AppSpacing.paddingScreenAll,
          children: [
            if (widget.courseId == null)
              TeacherAsyncView<List<Map<String, dynamic>>>(
                load: () async => teacherList(
                  await api.get('/courses/mine', query: {'page_size': 100}),
                  keys: const ['courses'],
                ),
                builder: (context, courses) => DropdownButtonFormField<String>(
                  initialValue: courseId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.teacherVideoCourseLabel,
                  ),
                  items: courses
                      .map(
                        (e) => DropdownMenuItem(
                          value: '${e['id']}',
                          child: Text('${e['title']}'),
                        ),
                      )
                      .toList(),
                  onChanged: controller.busy
                      ? null
                      : (v) => setState(() => courseId = v),
                ),
              ),
            const SizedBox(height: 20),
            AppListRow(
              leading: const Icon(Icons.play_circle_outline, size: 20),
              title: file?.name ?? l10n.teacherVideoPick,
              onTap: controller.busy ? null : pick,
            ),
            if (controller.busy || controller.session != null) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(value: controller.progress),
              Text(
                l10n.teacherVideoProgress(
                  '${(controller.progress * 100).round()}',
                ),
              ),
            ],
            if (controller.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  teacherErrorMessage(controller.error!, l10n: l10n),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (controller.result != null) ...[
              const SizedBox(height: 16),
              TeacherStatus(switch (controller.result!['status']) {
                'ready' => l10n.teacherVideoReady,
                'failed' => l10n.teacherVideoFailed,
                _ => l10n.teacherVideoProcessing,
              }),
              OutlinedButton(
                onPressed: () async {
                  try {
                    final status = teacherMap(
                      await api.get(
                        '/videos/upload/${TeacherVideoUploadController.uploadIdOf(controller.result)}/status',
                      ),
                    );
                    if (mounted) {
                      setState(
                        () => controller.result = {
                          ...controller.result!,
                          ...status,
                        },
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(teacherErrorMessage(e, l10n: l10n)),
                        ),
                      );
                    }
                  }
                },
                child: Text(l10n.teacherVideoCheckStatus),
              ),
              if (widget.onUploaded != null)
                FilledButton(
                  onPressed: controller.result!['status'] != 'ready'
                      ? null
                      : () {
                          widget.onUploaded!(controller.result!);
                          Navigator.pop(context);
                        },
                  child: Text(l10n.teacherVideoUseThis),
                ),
              if (controller.result!['status'] == 'failed')
                OutlinedButton(
                  onPressed: () async {
                    try {
                      await api.post(
                        '/videos/upload/${TeacherVideoUploadController.uploadIdOf(controller.result)}/reprocess',
                      );
                      if (mounted) {
                        setState(
                          () => controller.result!['status'] = 'processing',
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(teacherErrorMessage(e, l10n: l10n)),
                          ),
                        );
                      }
                    }
                  },
                  child: Text(l10n.teacherVideoReprocess),
                ),
            ],
            if (controller.busy)
              TextButton(
                onPressed: controller.pause,
                child: Text(l10n.teacherVideoPause),
              ),
            if (!controller.busy &&
                controller.session != null &&
                controller.result == null)
              TextButton(
                onPressed: () async {
                  try {
                    await controller.abort();
                    if (mounted) setState(() => resumeId = null);
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(teacherErrorMessage(e, l10n: l10n)),
                        ),
                      );
                    }
                  }
                },
                child: Text(l10n.teacherVideoCancelSession),
              ),
            TeacherSectionTitle(title: l10n.teacherVideoIncomplete),
            TeacherAsyncView<List<Map<String, dynamic>>>(
              key: ValueKey(revision),
              load: () async =>
                  teacherList(await api.get('/videos/upload/incomplete')),
              builder: (context, items) => Column(
                children: [
                  if (items.isEmpty) Text(l10n.teacherVideoNoIncomplete),
                  ...items.map(
                    (e) => Column(
                      children: [
                        AppListRow(
                          leading: const Icon(
                            Icons.play_circle_outline,
                            size: 20,
                          ),
                          title:
                              '${e['original_file_name'] ?? e['file_name'] ?? l10n.teacherVideoTitle}',
                          trailing: SizedBox(
                            width: 104,
                            child: TeacherStatus(
                              teacherVideoUploadStatusLabel(e, l10n),
                              tone: e['status'] == 'failed'
                                  ? TeacherTone.danger
                                  : TeacherTone.neutral,
                            ),
                          ),
                          onTap: controller.busy
                              ? null
                              : () {
                                  if ([
                                    'uploaded',
                                    'processing',
                                    'ready',
                                    'failed',
                                  ].contains(e['status'])) {
                                    setState(() {
                                      controller.result = e;
                                      resumeId = null;
                                    });
                                  } else {
                                    setState(() {
                                      resumeId =
                                          TeacherVideoUploadController.uploadIdOf(
                                            e,
                                          );
                                      controller.result = null;
                                    });
                                    pick();
                                  }
                                },
                        ),
                        const Divider(height: 1),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label theo status thật của upload session (không gom hết thành "processing")
String teacherVideoUploadStatusLabel(
  Map<String, dynamic> upload,
  AppLocalizations l10n,
) => switch (upload['status']) {
  'initialized' => l10n.teacherVideoStatusInitialized,
  'uploading' => l10n.teacherVideoStatusUploading(
    '${((upload['progress'] as num?) ?? 0).round()}',
  ),
  'aborted' => l10n.teacherVideoStatusAborted,
  'ready' => l10n.teacherVideoReady,
  'failed' => l10n.teacherVideoFailed,
  _ => l10n.teacherVideoProcessing,
};
