import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/auth/bloc/auth/auth_bloc.dart';
import 'package:study/features/student/bloc/discussions/discussion_detail_cubit.dart';
import 'package:study/features/student/bloc/discussions/discussion_list_cubit.dart';
import 'package:study/features/student/data/discussions/discussions_repository.dart';
import 'package:study/features/student/presentation/discussions/discussion_detail_screen.dart';
import 'package:study/features/student/presentation/discussions/discussion_forum_screen.dart';

/// Mở diễn đàn thảo luận (`/discussions`).
Future<void> openDiscussionForum(BuildContext context) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            DiscussionListCubit(diContainer<DiscussionsRepository>())..load(),
        child: const DiscussionForumScreen(),
      ),
    ),
  );
}

/// Mở chi tiết thảo luận theo slug; viewer lấy từ AuthBloc để hiện nút xoá.
Future<void> openDiscussion(BuildContext context, String slug) {
  if (slug.trim().isEmpty) return Future.value();
  final auth = context.read<AuthBloc?>()?.state;
  final viewerId = auth is AuthAuthenticated ? auth.user.id : null;
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            DiscussionDetailCubit(diContainer<DiscussionsRepository>(), slug)
              ..load(),
        child: DiscussionDetailScreen(viewerId: viewerId),
      ),
    ),
  );
}
