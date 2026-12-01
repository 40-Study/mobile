import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

enum ParentTuitionStatus { initial, loading, success, failure }

@immutable
class ParentTuitionState extends Equatable {
  const ParentTuitionState({
    this.status = ParentTuitionStatus.initial,
    this.children = const [],
    this.selectedChildId,
    this.orders = const [],
    this.summary = const ParentTuitionSummary(),
    this.deniedChildIds = const [],
    this.hasMore = false,
    this.isDemo = false,
    this.failure,
  });

  final ParentTuitionStatus status;
  final List<FamilyScopeChild> children;

  /// null = tất cả con
  final String? selectedChildId;

  /// Đơn của phạm vi đang chọn, mới nhất trước
  final List<ParentChildOrder> orders;
  final ParentTuitionSummary summary;

  /// Con chưa bật quyền "Thanh toán" cho phụ huynh (403)
  final List<String> deniedChildIds;

  /// Còn đơn chưa tải (vượt trang đầu) — tổng quan chỉ tính phần đã tải
  final bool hasMore;
  final bool isDemo;
  final Failure? failure;

  ParentTuitionState copyWith({
    ParentTuitionStatus? status,
    List<FamilyScopeChild>? children,
    String? Function()? selectedChildId,
    List<ParentChildOrder>? orders,
    ParentTuitionSummary? summary,
    List<String>? deniedChildIds,
    bool? hasMore,
    bool? isDemo,
    Failure? Function()? failure,
  }) => ParentTuitionState(
    status: status ?? this.status,
    children: children != null ? List.of(children) : this.children,
    selectedChildId: selectedChildId != null
        ? selectedChildId()
        : this.selectedChildId,
    orders: orders != null ? List.of(orders) : this.orders,
    summary: summary ?? this.summary,
    deniedChildIds: deniedChildIds != null
        ? List.of(deniedChildIds)
        : this.deniedChildIds,
    hasMore: hasMore ?? this.hasMore,
    isDemo: isDemo ?? this.isDemo,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    children,
    selectedChildId,
    orders,
    summary,
    deniedChildIds,
    hasMore,
    isDemo,
    failure,
  ];
}
