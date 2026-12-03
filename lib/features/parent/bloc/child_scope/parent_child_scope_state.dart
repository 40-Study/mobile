import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/features/parent/data/models/family_scope_child.dart';

/// Con đang xem dùng chung cho shell phụ huynh và các màn con.
@immutable
class ParentChildScopeState extends Equatable {
  const ParentChildScopeState({
    this.children = const [],
    this.selectedChildId,
    this.lastChildId,
  });

  final List<FamilyScopeChild> children;

  /// null = cả nhà; chỉ Trang chủ hiểu giá trị này.
  final String? selectedChildId;

  /// Con lẻ chọn gần nhất; màn một con giữ đúng con khi Trang chủ xem cả nhà.
  final String? lastChildId;

  bool get hasChildren => children.isNotEmpty;

  /// Trang chủ đang xem tất cả (chỉ có nghĩa khi có từ 2 con).
  bool get isAllChildren => selectedChildId == null && children.length > 1;

  /// Con cho màn chỉ xem một con: con đang chọn → con lẻ gần nhất → con đầu.
  String? get singleChildId => singleChild?.id;

  FamilyScopeChild? get singleChild =>
      _find(selectedChildId) ?? _find(lastChildId) ?? children.firstOrNull;

  FamilyScopeChild? childById(String? id) => _find(id);

  FamilyScopeChild? _find(String? id) {
    if (id == null) return null;
    for (final c in children) {
      if (c.id == id) return c;
    }
    return null;
  }

  ParentChildScopeState copyWith({
    List<FamilyScopeChild>? children,
    String? Function()? selectedChildId,
    String? Function()? lastChildId,
  }) => ParentChildScopeState(
    children: children != null ? List.of(children) : this.children,
    selectedChildId: selectedChildId != null
        ? selectedChildId()
        : this.selectedChildId,
    lastChildId: lastChildId != null ? lastChildId() : this.lastChildId,
  );

  @override
  List<Object?> get props => [
    // FamilyScopeChild không có ==, so theo id + tên hiển thị
    for (final c in children) ...[c.id, c.name, c.className],
    selectedChildId,
    lastChildId,
  ];
}
