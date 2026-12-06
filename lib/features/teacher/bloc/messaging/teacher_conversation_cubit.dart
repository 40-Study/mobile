import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/data/teacher_realtime.dart';
import 'package:study/features/teacher/repository/teacher_messaging_repository.dart';

export '../common/teacher_load_state.dart';

/// Tạo kết nối realtime cho hội thoại (service `TeacherRealtime`).
typedef TeacherRealtimeFactory =
    TeacherRealtime Function({
      required void Function() onEvent,
      required void Function(bool connected) onStatus,
    });

@immutable
class TeacherConversationState extends Equatable {
  const TeacherConversationState({
    this.page = 1,
    this.load = const TeacherLoadState(),
    this.sending = false,
    this.connected = false,
  });

  /// Trang tin (1 = mới nhất).
  final int page;
  final TeacherLoadState<TeacherConversationPage> load;
  final bool sending;

  /// Kết nối realtime đang mở.
  final bool connected;

  bool get blocked => load.data?.blocked ?? false;

  TeacherConversationState copyWith({
    int? page,
    TeacherLoadState<TeacherConversationPage>? load,
    bool? sending,
    bool? connected,
  }) => TeacherConversationState(
    page: page ?? this.page,
    load: load ?? this.load,
    sending: sending ?? this.sending,
    connected: connected ?? this.connected,
  );

  @override
  List<Object?> get props => [page, load, sending, connected];
}

/// Một hội thoại: tải trang tin (trang 1 thì đánh dấu đã đọc), xem tin cũ
/// hơn/mới hơn, gửi tin (chặn gửi trùng), nhận tin realtime → tải lại.
/// Kết nối realtime thuộc cubit và đóng cùng cubit.
class TeacherConversationCubit extends Cubit<TeacherConversationState> {
  TeacherConversationCubit({
    required TeacherMessagingRepository messaging,
    required this.conversationId,
  }) : _repo = messaging,
       super(const TeacherConversationState());

  final TeacherMessagingRepository _repo;
  final String conversationId;
  TeacherRealtime? _socket;
  int _seq = 0;

  /// Tải trang hiện tại, giữ tin đang hiện.
  Future<void> load() async {
    if (isClosed) return;
    final seq = ++_seq;
    emit(state.copyWith(load: state.load.loading(keepData: true)));
    final result = await _repo.conversation(conversationId, page: state.page);
    // Bỏ response cũ khi đã có request mới hơn
    if (isClosed || seq != _seq) return;
    emit(state.copyWith(load: state.load.loaded(result)));
  }

  /// Sang trang [page] (≥ 1) rồi tải.
  Future<void> goTo(int page) async {
    if (isClosed || page < 1) return;
    emit(state.copyWith(page: page));
    await load();
  }

  /// Mở realtime (một lần): có tin/sửa/xoá/chặn → tải lại trang hiện tại.
  void connectRealtime(TeacherRealtimeFactory create) {
    if (isClosed || _socket != null) return;
    _socket = create(
      onEvent: () {
        if (!isClosed) load();
      },
      onStatus: (connected) {
        if (!isClosed) emit(state.copyWith(connected: connected));
      },
    )..connect();
  }

  /// Gửi [text] (đã trim). Bỏ qua (trả null) khi đang gửi, bị chặn hoặc rỗng.
  /// Thành công → về trang 1 và tải lại; lỗi → vẫn tải lại để đồng bộ.
  Future<ApiResult<void>?> send(String text) async {
    final content = text.trim();
    if (isClosed || state.sending || state.blocked || content.isEmpty) {
      return null;
    }
    emit(state.copyWith(sending: true));
    final result = await _repo.sendMessage(conversationId, content);
    if (isClosed) return result;
    emit(
      state.copyWith(sending: false, page: result.isSuccess ? 1 : state.page),
    );
    await load();

    return result;
  }

  @override
  Future<void> close() {
    _socket?.dispose();
    _socket = null;

    return super.close();
  }
}
