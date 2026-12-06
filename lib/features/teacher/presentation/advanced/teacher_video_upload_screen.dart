import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/teacher/bloc/video/video_upload_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository_impl.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/app_list_row.dart';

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
  // Repo màn tự tạo (có api, hoặc DI chưa đăng ký) thì màn dispose; bản
  // lazySingleton trong DI dùng chung nên không đóng.
  late final bool _ownsRepo;
  late final _repo = teacherRepo<TeacherVideoUploadRepository>(
    widget.api,
    TeacherVideoUploadRepositoryImpl.new,
  );
  // Đóng cubit khi đang tải = huỷ request đang chạy
  late final _cubit = VideoUploadCubit(uploads: _repo);
  // Trường form (khoá đích, file chọn) giữ cục bộ
  String? courseId;
  PlatformFile? file;
  int revision = 0;
  @override
  void initState() {
    super.initState();
    _ownsRepo =
        widget.api != null ||
        !diContainer.isRegistered<TeacherVideoUploadRepository>();
    courseId = widget.courseId;
  }

  @override
  void dispose() {
    // Đóng cubit trước (huỷ request đang chạy) rồi mới đóng client kho
    _cubit.close();
    final repo = _repo;
    if (_ownsRepo && repo is TeacherVideoUploadRepositoryImpl) repo.dispose();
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

  void _snackFailure(Failure? failure) {
    if (failure == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          teacherFailureMessage(failure, l10n: AppLocalizations.of(context)),
        ),
      ),
    );
  }

  Future<void> _upload() async {
    await _cubit.upload(
      file: File(file!.path!),
      fileName: file!.name,
      resourceId: courseId!,
    );
    // Tải lại danh sách phiên dở
    if (mounted) setState(() => revision++);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<VideoUploadCubit, VideoUploadState>(
        bloc: _cubit,
        builder: _scaffold,
      );

  Widget _scaffold(BuildContext context, VideoUploadState upload) {
    final l10n = AppLocalizations.of(context)!;
    final result = upload.result;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.teacherVideoTitle)),
      bottomNavigationBar: result != null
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
                          if (mounted && file != null) _cubit.reset();
                        },
                      ),
                    ),
                  )
          : SafeArea(
              child: Padding(
                padding: AppSpacing.paddingScreenAll,
                child: FilledButton(
                  onPressed:
                      upload.busy || file?.path == null || courseId == null
                      ? null
                      : _upload,
                  child: Text(
                    upload.resumeId != null || upload.session != null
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
            TeacherFetchView<List<Map<String, dynamic>>>(
              fetch: _repo.myCourses,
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
                onChanged: upload.busy
                    ? null
                    : (v) => setState(() => courseId = v),
              ),
            ),
          const SizedBox(height: 20),
          AppListRow(
            leading: const Icon(Icons.play_circle_outline, size: 20),
            title: file?.name ?? l10n.teacherVideoPick,
            onTap: upload.busy ? null : pick,
          ),
          if (upload.busy || upload.session != null) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(value: upload.progress),
            Text(
              l10n.teacherVideoProgress('${(upload.progress * 100).round()}'),
            ),
          ],
          if (upload.failure != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                teacherFailureMessage(upload.failure!, l10n: l10n),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (result != null) ...[
            const SizedBox(height: 16),
            TeacherStatus(switch (result['status']) {
              'ready' => l10n.teacherVideoReady,
              'failed' => l10n.teacherVideoFailed,
              _ => l10n.teacherVideoProcessing,
            }),
            OutlinedButton(
              onPressed: () async => _snackFailure(await _cubit.checkStatus()),
              child: Text(l10n.teacherVideoCheckStatus),
            ),
            if (widget.onUploaded != null)
              FilledButton(
                onPressed: result['status'] != 'ready'
                    ? null
                    : () {
                        widget.onUploaded!(result);
                        Navigator.pop(context);
                      },
                child: Text(l10n.teacherVideoUseThis),
              ),
            if (result['status'] == 'failed')
              OutlinedButton(
                onPressed: () async => _snackFailure(await _cubit.reprocess()),
                child: Text(l10n.teacherVideoReprocess),
              ),
          ],
          if (upload.busy)
            TextButton(
              onPressed: _cubit.pause,
              child: Text(l10n.teacherVideoPause),
            ),
          if (!upload.busy && upload.session != null && result == null)
            TextButton(
              onPressed: () async => _snackFailure(await _cubit.abort()),
              child: Text(l10n.teacherVideoCancelSession),
            ),
          TeacherSectionTitle(title: l10n.teacherVideoIncomplete),
          TeacherFetchView<List<Map<String, dynamic>>>(
            key: ValueKey(revision),
            fetch: _repo.incomplete,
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
                        onTap: upload.busy
                            ? null
                            : () {
                                _cubit.selectIncomplete(e);
                                // Phiên còn dở → chọn lại file để tải tiếp
                                if (_cubit.state.result == null) pick();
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
