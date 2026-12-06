import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';

/// Khối tải một lần từ repository:
/// tạo [TeacherLoadCubit] riêng, hiện qua [TeacherLoadView]. Đổi tham số thì
/// đổi `key` để tạo cubit mới.
class TeacherFetchView<T> extends StatelessWidget {
  const TeacherFetchView({
    super.key,
    required this.fetch,
    required this.builder,
    this.loading,
  });

  final Future<ApiResult<T>> Function() fetch;
  final Widget Function(BuildContext context, T data) builder;

  /// Widget chờ lần tải đầu; mặc định spinner giữa màn.
  final Widget? loading;

  @override
  Widget build(BuildContext context) => BlocProvider<TeacherLoadCubit<T>>(
    create: (_) => TeacherLoadCubit<T>(fetch)..load(),
    child: BlocBuilder<TeacherLoadCubit<T>, TeacherLoadState<T>>(
      builder: (context, state) => TeacherLoadView<T>(
        state: state,
        onRetry: context.read<TeacherLoadCubit<T>>().load,
        loading: loading,
        builder: builder,
      ),
    ),
  );
}
