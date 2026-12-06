import 'package:flutter/material.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';

/// Hiển thị [TeacherLoadState]: loading → lỗi (có nút thử lại) → nội dung.
/// Refresh khi đã có dữ liệu: giữ nội dung + thanh tiến độ ở trên
/// (thanh tiến độ trên nội dung cũ). Nội dung luôn nằm trong cùng
/// một `Stack` nên refresh không dựng lại cây con (giữ tab, vị trí cuộn,
/// state widget con).
class TeacherLoadView<T> extends StatelessWidget {
  const TeacherLoadView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.builder,
    this.loading,
  });

  final TeacherLoadState<T> state;
  final VoidCallback onRetry;
  final Widget Function(BuildContext context, T data) builder;

  /// Widget chờ lần tải đầu; mặc định spinner giữa màn.
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    final failure = state.failure;
    if (state.status == TeacherLoadStatus.failure && failure != null) {
      return TeacherErrorView(failure: failure, onRetry: onRetry);
    }
    if (!state.hasData) {
      return loading ?? const Center(child: CircularProgressIndicator());
    }
    return Stack(
      fit: StackFit.passthrough,
      children: [
        builder(context, state.data as T),
        if (state.isRefreshing)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
