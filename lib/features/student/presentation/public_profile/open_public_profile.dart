import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/presentation/public_profile/public_profile_screen.dart';

Future<void> openPublicProfile(BuildContext context, String userId) {
  if (userId.trim().isEmpty) return Future.value();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) => diContainer<PublicProfileCubit>()..load(userId),
        child: PublicProfileScreen(userId: userId),
      ),
    ),
  );
}
