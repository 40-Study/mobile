import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_teacher_contact.dart';
import 'package:study/features/parent/repository/parent_teacher_contacts_repository.dart';

enum ParentTeacherContactsStatus { initial, loading, success, failure }

@immutable
class ParentTeacherContactsState extends Equatable {
  const ParentTeacherContactsState({
    this.status = ParentTeacherContactsStatus.initial,
    this.result = const ParentTeacherContactsResult(),
    this.failure,
  });

  final ParentTeacherContactsStatus status;
  final ParentTeacherContactsResult result;
  final Failure? failure;

  @override
  List<Object?> get props => [status, result, failure];
}

/// Danh bạ giáo viên của con cho "Nhắn giáo viên".
class ParentTeacherContactsCubit extends Cubit<ParentTeacherContactsState> {
  ParentTeacherContactsCubit(this._repository)
    : super(const ParentTeacherContactsState());

  final ParentTeacherContactsRepository _repository;
  // Bỏ response cũ khi load chồng nhau
  int _seq = 0;

  Future<void> load() async {
    final seq = ++_seq;
    final hadData = state.status == ParentTeacherContactsStatus.success;
    // Kéo làm mới khi đã có data → không loading toàn màn
    if (!hadData) {
      emit(
        ParentTeacherContactsState(
          status: ParentTeacherContactsStatus.loading,
          result: state.result,
        ),
      );
    }
    final res = await _repository.loadContacts();
    if (isClosed || seq != _seq) return;
    res.when(
      success: (r) => emit(
        ParentTeacherContactsState(
          status: ParentTeacherContactsStatus.success,
          result: r,
        ),
      ),
      // Refresh lỗi → giữ list cũ, chỉ lưu failure
      failure: (f) => emit(
        ParentTeacherContactsState(
          status: hadData
              ? ParentTeacherContactsStatus.success
              : ParentTeacherContactsStatus.failure,
          result: hadData ? state.result : const ParentTeacherContactsResult(),
          failure: f,
        ),
      ),
    );
  }
}
