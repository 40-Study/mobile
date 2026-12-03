import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:freezed_annotation/freezed_annotation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/commerce/commerce_models.dart';
import 'package:study/features/student/data/commerce/commerce_repository.dart';

enum ClassPickerStatus { loading, success, failure }

@immutable
class ClassPickerState extends Equatable {
  ClassPickerState({
    this.status = ClassPickerStatus.loading,
    List<OpenClass> classes = const [],
    this.selectedId,
    this.failure,
  }) : classes = List.unmodifiable(classes);

  final ClassPickerStatus status;
  final List<OpenClass> classes;
  final String? selectedId;
  final Failure? failure;

  OpenClass? get selected =>
      classes.where((c) => c.id == selectedId).firstOrNull;

  ClassPickerState copyWith({
    ClassPickerStatus? status,
    List<OpenClass>? classes,
    String? selectedId,
    Failure? failure,
  }) => ClassPickerState(
    status: status ?? this.status,
    classes: classes ?? this.classes,
    selectedId: selectedId ?? this.selectedId,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, classes, selectedId, failure];
}

/// Lớp đang mở của một khoá; giữ lớp đã chọn trước nếu còn chọn được.
class ClassPickerCubit extends Cubit<ClassPickerState> {
  ClassPickerCubit(this._repository, this._courseId, {String? initialClassId})
    : _initial = initialClassId,
      super(ClassPickerState());

  final CommerceRepository _repository;
  final String _courseId;
  final String? _initial;

  Future<void> load() async {
    emit(state.copyWith(status: ClassPickerStatus.loading));
    final result = await _repository.openClasses(_courseId);
    if (isClosed) return;
    result.when(
      success: (classes) {
        final open = classes.where((c) => c.selectable);
        final keep = open.where((c) => c.id == (state.selectedId ?? _initial));
        // Chỉ còn một lớp chọn được thì chọn sẵn
        final pick =
            keep.firstOrNull?.id ?? (open.length == 1 ? open.first.id : null);
        emit(
          ClassPickerState(
            status: ClassPickerStatus.success,
            classes: classes,
            selectedId: pick,
          ),
        );
      },
      failure: (f) =>
          emit(state.copyWith(status: ClassPickerStatus.failure, failure: f)),
    );
  }

  void select(String classId) {
    final target = state.classes.where((c) => c.id == classId).firstOrNull;
    if (target == null || !target.selectable) return;
    emit(state.copyWith(selectedId: classId));
  }
}
