import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/auth/data/error_handler.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/bloc/manage_children/manage_children_state.dart';

class ManageChildrenCubit extends Cubit<ManageChildrenState> {
  ManageChildrenCubit(this._authRepository)
    : super(const ManageChildrenInitial());

  final AuthRepository _authRepository;
  Set<String>? _baselineIds;
  bool _childrenChanged = false;
  // Bỏ response cũ khi refresh chồng nhau
  int _loadSeq = 0;

  Future<void> loadChildren() async {
    final seq = ++_loadSeq;
    emit(const ManageChildrenLoading());

    try {
      final children = await _authRepository.getChildren();
      if (isClosed || seq != _loadSeq) return;
      final ids = children.map((c) => c.id).toSet();
      final baseline = _baselineIds ??= ids;
      // Sticky flag để màn mở biết cần sync family scope khi quay lại
      _childrenChanged =
          _childrenChanged ||
          ids.length != baseline.length ||
          !ids.containsAll(baseline);
      emit(ManageChildrenSuccess(children, childrenChanged: _childrenChanged));
    } on DioException catch (e) {
      if (isClosed || seq != _loadSeq) return;
      emit(ManageChildrenFailure(AuthErrorHandler.extractMessage(e)));
    } catch (e) {
      if (isClosed || seq != _loadSeq) return;
      emit(ManageChildrenFailure('$e', isUnexpected: true));
    }
  }

  Future<void> refresh() => loadChildren();
}
