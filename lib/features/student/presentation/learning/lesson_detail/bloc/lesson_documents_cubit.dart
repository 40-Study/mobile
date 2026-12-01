import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/course/data/models/lesson_attachment.dart';
import 'package:study/features/course/repository/course_repository.dart';
import 'package:url_launcher/url_launcher.dart';

enum LessonDocumentsStatus { loading, success, failure }

@immutable
class LessonDocumentsState extends Equatable {
  const LessonDocumentsState({
    this.status = LessonDocumentsStatus.loading,
    this.items = const [],
    this.failure,
    this.openingId,
  });

  final LessonDocumentsStatus status;
  final List<LessonAttachment> items;
  final Failure? failure;
  final String? openingId;

  @override
  List<Object?> get props => [status, List.of(items), failure, openingId];
}

class LessonDocumentsCubit extends Cubit<LessonDocumentsState> {
  LessonDocumentsCubit(
    this._repository,
    this._lessonId, {
    Future<bool> Function(Uri)? openUrl,
  }) : _openUrl = openUrl ?? _launch,
       super(const LessonDocumentsState());

  final CourseRepository? _repository;
  final String _lessonId;
  final Future<bool> Function(Uri) _openUrl;
  int _revision = 0;

  static Future<bool> _launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  Future<void> load() async {
    final revision = ++_revision;
    emit(const LessonDocumentsState());
    await _fetch(revision);
  }

  Future<bool> _fetch(int revision) async {
    if (_lessonId.isEmpty) {
      emit(const LessonDocumentsState(status: LessonDocumentsStatus.success));
      return true;
    }
    final repository = _repository;
    if (repository == null) {
      emit(
        const LessonDocumentsState(
          status: LessonDocumentsStatus.failure,
          failure: UnknownFailure(),
        ),
      );
      return false;
    }
    final result = await repository.getLessonAttachments(_lessonId);
    if (isClosed || revision != _revision) return false;
    return result.when(
      success: (items) {
        emit(
          LessonDocumentsState(
            status: LessonDocumentsStatus.success,
            items: List.unmodifiable(items),
          ),
        );
        return true;
      },
      failure: (failure) {
        // Reload lỗi khi đã có list thì giữ list cũ, chỉ gắn failure
        final kept = state.items;
        emit(
          LessonDocumentsState(
            status: kept.isEmpty
                ? LessonDocumentsStatus.failure
                : LessonDocumentsStatus.success,
            items: kept,
            failure: failure,
          ),
        );
        return false;
      },
    );
  }

  Future<void> open(String id) async {
    if (state.openingId != null ||
        state.status != LessonDocumentsStatus.success) {
      return;
    }
    final revision = _revision;
    emit(
      LessonDocumentsState(
        status: state.status,
        items: state.items,
        openingId: id,
      ),
    );
    var item = state.items.where((item) => item.id == id).firstOrNull;
    if (item == null || item.isExpired) {
      if (!await _fetch(revision)) return;
      if (isClosed || revision != _revision) return;
      item = state.items.where((item) => item.id == id).firstOrNull;
    }
    // Retry một lần với URL mới nếu launcher báo lỗi.
    for (var attempt = 0; attempt < 2; attempt++) {
      if (isClosed || revision != _revision) return;
      emit(
        LessonDocumentsState(
          status: state.status,
          items: state.items,
          openingId: id,
        ),
      );
      final uri = Uri.tryParse(item?.url ?? '');
      // Không chặn theo isExpired ở đây: đồng hồ máy lệch vẫn mở được,
      // chữ ký URL do server kiểm
      if (item == null ||
          uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty) {
        break;
      }
      try {
        if (await _openUrl(uri)) {
          if (!isClosed && revision == _revision) {
            emit(
              LessonDocumentsState(status: state.status, items: state.items),
            );
          }
          return;
        }
      } catch (_) {
        // Platform failure không chứa URL trong state.
      }
      if (isClosed || revision != _revision) return;
      if (attempt == 0) {
        if (!await _fetch(revision)) return;
        if (isClosed || revision != _revision) return;
        item = state.items.where((item) => item.id == id).firstOrNull;
      }
    }
    if (!isClosed && revision == _revision) {
      emit(
        LessonDocumentsState(
          status: LessonDocumentsStatus.success,
          items: state.items,
          failure: const ServerFailure(code: 'ATTACHMENT_OPEN_FAILED'),
        ),
      );
    }
  }
}
