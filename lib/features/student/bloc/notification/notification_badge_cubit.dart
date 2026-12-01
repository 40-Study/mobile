import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/repository/student_repository.dart';

// Unread count cho badge của shell, luôn lấy từ server (data.unread_count)
class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit(this._repository) : super(0) {
    // Mutation đã được server xác nhận (kể cả sau khi rời NotificationScreen) → sync lại
    _mutationSub = _repository.notificationMutations.listen((_) => refresh());
  }

  final StudentRepository _repository;
  late final StreamSubscription<void> _mutationSub;
  int _requestSeq = 0;

  // Gọi khi mở shell, app resumed, hoặc quay lại từ NotificationScreen
  Future<void> refresh() async {
    final seq = ++_requestSeq;
    final result = await _repository.getUnreadNotificationCount();
    // Bỏ response cũ khi đã có refresh mới hơn
    if (isClosed || seq != _requestSeq) return;
    // Lỗi mạng/401 → giữ count cũ thay vì reset về 0
    final count = result.valueOrNull;
    if (count != null) emit(count < 0 ? 0 : count);
  }

  @override
  Future<void> close() async {
    await _mutationSub.cancel();
    return super.close();
  }
}
