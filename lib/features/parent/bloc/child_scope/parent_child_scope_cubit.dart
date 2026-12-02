import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_state.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';

export 'parent_child_scope_state.dart';

/// Giữ danh sách con + con đang xem cho toàn shell phụ huynh.
///
/// Không gọi API: shell nạp list con từ `ParentHomeBloc` qua [childrenLoaded].
class ParentChildScopeCubit extends Cubit<ParentChildScopeState> {
  ParentChildScopeCubit() : super(const ParentChildScopeState());

  /// Cập nhật list con; con đang chọn bị gỡ → về con đầu (như ParentHomeBloc).
  void childrenLoaded(List<FamilyScopeChild> children) {
    final ids = children.map((c) => c.id).toSet();
    final selected = state.selectedChildId;
    final last = state.lastChildId;
    emit(
      state.copyWith(
        children: children,
        selectedChildId: () => selected == null || ids.contains(selected)
            ? selected
            : children.firstOrNull?.id,
        lastChildId: () => last != null && ids.contains(last) ? last : null,
      ),
    );
  }

  /// Chọn con; null = cả nhà (chỉ Trang chủ). Bỏ qua id không thuộc list.
  void childSelected(String? childId) {
    if (childId != null && state.childById(childId) == null) return;
    emit(
      state.copyWith(
        selectedChildId: () => childId,
        lastChildId: childId == null ? null : () => childId,
      ),
    );
  }
}
