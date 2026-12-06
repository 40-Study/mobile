import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/repository/student_repository.dart';

// Unread count cho badge của shell, luôn lấy từ server (data.unread_count)
class NotificationBadgeCubit extends Cubit<int> {
  NotificationBadgeCubit(
    this._repository, {
    Stream<Object?>? refreshSignals,
    Duration signalDebounce = defaultSignalDebounce,
  }) : super(0) {
    // Mutation đã được server xác nhận (kể cả sau khi rời NotificationScreen) → sync lại
    _mutationSub = _repository.notificationMutations.listen((_) => refresh());
    // Tín hiệu ngoài (vd push foreground) → server đã có thông báo mới.
    // Gom nhiều push liền nhau thành 1 lần gọi API.
    _signalSub = refreshSignals?.listen((_) {
      _signalDebounce?.cancel();
      _signalDebounce = Timer(signalDebounce, refresh);
    });
  }

  static const defaultSignalDebounce = Duration(milliseconds: 400);

  final StudentRepository _repository;
  late final StreamSubscription<void> _mutationSub;
  StreamSubscription<Object?>? _signalSub;
  Timer? _signalDebounce;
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
    await _signalSub?.cancel();
    _signalDebounce?.cancel();
    return super.close();
  }
}
