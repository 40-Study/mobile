import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/groups/group_models.dart';
import 'package:study/features/student/data/groups/groups_repository.dart';

enum GroupFormStatus { idle, submitting, success, failure }

/// Lỗi validate phía client (backend vẫn quyết định cuối).
enum GroupFormError { nameLength, maxMembersRange, maxMembersBelowCount }

/// Validate theo `CreateGroupRequest` + web `validateGroupSettings`.
Set<GroupFormError> validateGroupDraft(
  GroupDraft draft, {
  int memberCount = 0,
}) {
  final errors = <GroupFormError>{};
  final name = draft.name.trim().runes.length;
  if (name < groupNameMin || name > groupNameMax) {
    errors.add(GroupFormError.nameLength);
  }
  if (draft.maxMembers < groupMaxMembersMin ||
      draft.maxMembers > groupMaxMembersMax) {
    errors.add(GroupFormError.maxMembersRange);
  } else if (draft.maxMembers < memberCount) {
    // Thấp hơn số thành viên → nhóm "đầy" ngay
    errors.add(GroupFormError.maxMembersBelowCount);
  }
  return errors;
}

@immutable
class GroupFormState extends Equatable {
  const GroupFormState({
    this.status = GroupFormStatus.idle,
    this.result,
    this.failure,
    this.errors = const {},
    this.failureSeq = 0,
  });

  final GroupFormStatus status;

  /// Nhóm sau khi tạo / sửa thành công.
  final StudyGroup? result;
  final Failure? failure;
  final Set<GroupFormError> errors;
  final int failureSeq;

  bool get isSubmitting => status == GroupFormStatus.submitting;

  GroupFormState copyWith({
    GroupFormStatus? status,
    StudyGroup? result,
    Failure? Function()? failure,
    Set<GroupFormError>? errors,
    int? failureSeq,
  }) => GroupFormState(
    status: status ?? this.status,
    result: result ?? this.result,
    failure: failure != null ? failure() : this.failure,
    errors: errors != null ? Set.unmodifiable(errors) : this.errors,
    failureSeq: failureSeq ?? this.failureSeq,
  );

  @override
  List<Object?> get props => [
    status,
    result,
    failure,
    Set.of(errors),
    failureSeq,
  ];
}

/// G4: tạo nhóm ([editing] == null) hoặc sửa nhóm.
class GroupFormCubit extends Cubit<GroupFormState> {
  GroupFormCubit(this._repository, {this.editing})
    : super(const GroupFormState());

  final GroupsRepository _repository;
  final StudyGroup? editing;

  Future<void> submit(GroupDraft draft) async {
    // Prevent duplicate submit
    if (state.isSubmitting || state.status == GroupFormStatus.success) return;
    final group = editing;
    final errors = validateGroupDraft(
      draft,
      memberCount: group?.memberCount ?? 0,
    );
    if (errors.isNotEmpty) {
      emit(state.copyWith(errors: errors));
      return;
    }
    emit(
      state.copyWith(
        status: GroupFormStatus.submitting,
        errors: const {},
        failure: () => null,
      ),
    );
    final result = group == null
        ? await _repository.createGroup(draft)
        : await _repository.updateGroup(group, draft);
    if (isClosed) return;
    result.when(
      success: (g) =>
          emit(state.copyWith(status: GroupFormStatus.success, result: g)),
      failure: (f) => emit(
        state.copyWith(
          status: GroupFormStatus.failure,
          failure: () => f,
          failureSeq: state.failureSeq + 1,
        ),
      ),
    );
  }
}
