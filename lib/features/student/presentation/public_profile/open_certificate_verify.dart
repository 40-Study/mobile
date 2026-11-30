import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/student/bloc/public_profile/public_profile_cubit.dart';
import 'package:study/features/student/presentation/public_profile/certificate_verify_screen.dart';

Future<void> openCertificateVerify(BuildContext context, {String? number}) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) {
            final cubit = diContainer<CertificateVerifyCubit>();
            if (number != null) cubit.verify(number);
            return cubit;
          },
          child: CertificateVerifyScreen(number: number),
        ),
      ),
    );
