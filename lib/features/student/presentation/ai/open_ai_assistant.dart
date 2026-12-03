import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/ai/ai_assistant_cubit.dart';
import 'package:study/features/student/data/ai/ai_repository.dart';
import 'package:study/features/student/data/messages/messages_repository.dart';
import 'package:study/features/student/presentation/ai/ai_assistant_screen.dart';

/// Mở trợ lý AI. Truyền [lessonTitle] (và [lessonContext] dạng chữ thường,
/// đã tóm tắt) để hỏi kèm ngữ cảnh bài; [lessonId] được gửi làm `page` +
/// `attachments` để backend kiểm quyền. Cubit đóng khi pop → huỷ stream.
Future<void> openAiAssistant(
  BuildContext context, {
  String? lessonId,
  String? lessonTitle,
  String? lessonContext,
}) {
  final title = lessonTitle?.trim();
  final lesson = title == null || title.isEmpty
      ? null
      : AiLessonContext(
          lessonId: lessonId,
          title: title,
          summary: lessonContext,
        );
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => AiAssistantCubit(
          diContainer<AiRepository>(),
          lesson: lesson,
          messages: diContainer<MessagesRepository>(),
        )..checkHealth(),
        child: const AiAssistantScreen(),
      ),
    ),
  );
}
