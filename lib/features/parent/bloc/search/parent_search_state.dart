import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/data/models/parent_child_api_models.dart';
import 'package:study/features/parent/data/models/parent_course_recommendation_models.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';

/// Nhóm kết quả, đúng thứ tự hiển thị.
enum ParentSearchKind { classes, homework, courses, orders }

/// Một dòng kết quả, luôn ghi rõ thuộc con nào.
@immutable
sealed class ParentSearchHit extends Equatable {
  const ParentSearchHit({required this.childId, required this.childName});

  final String childId;
  final String childName;

  ParentSearchKind get kind;
  String get id;

  @override
  List<Object?> get props => [kind, id, childId, childName];
}

final class ParentSearchClassHit extends ParentSearchHit {
  const ParentSearchClassHit(
    this.item, {
    required super.childId,
    required super.childName,
  });

  final ParentChildClassSummary item;

  @override
  ParentSearchKind get kind => ParentSearchKind.classes;

  @override
  String get id => item.id;
}

final class ParentSearchHomeworkHit extends ParentSearchHit {
  const ParentSearchHomeworkHit(
    this.item, {
    required super.childId,
    required super.childName,
  });

  final ParentHomeworkItem item;

  @override
  ParentSearchKind get kind => ParentSearchKind.homework;

  @override
  String get id => item.id;
}

/// Khoá gợi ý; cùng khoá gợi ý cho nhiều con chỉ hiện một dòng (con đầu).
final class ParentSearchCourseHit extends ParentSearchHit {
  const ParentSearchCourseHit(
    this.item, {
    required super.childId,
    required super.childName,
  });

  final ParentRecommendedCourseItem item;

  @override
  ParentSearchKind get kind => ParentSearchKind.courses;

  @override
  String get id => item.id;
}

final class ParentSearchOrderHit extends ParentSearchHit {
  const ParentSearchOrderHit(
    this.order, {
    required super.childId,
    required super.childName,
  });

  final ParentChildOrder order;

  @override
  ParentSearchKind get kind => ParentSearchKind.orders;

  @override
  String get id => order.id;
}

enum ParentSearchStatus { initial, loading, success, failure }

@immutable
class ParentSearchState extends Equatable {
  const ParentSearchState({
    this.status = ParentSearchStatus.initial,
    this.query = '',
    this.filter,
    this.recent = const [],
    this.hits = const [],
    this.partial = false,
    this.failure,
  });

  /// initial = ô tìm trống → hiện "Gần đây".
  final ParentSearchStatus status;
  final String query;

  /// null = Tất cả.
  final ParentSearchKind? filter;
  final List<String> recent;
  final List<ParentSearchHit> hits;

  /// Một số nguồn lỗi nhưng vẫn có nguồn tải được.
  final bool partial;
  final Failure? failure;

  /// Kết quả theo chip đang chọn, nhóm theo [ParentSearchKind].
  Map<ParentSearchKind, List<ParentSearchHit>> get groups {
    final out = <ParentSearchKind, List<ParentSearchHit>>{};
    for (final kind in ParentSearchKind.values) {
      if (filter != null && filter != kind) continue;
      final list = hits.where((h) => h.kind == kind).toList();
      if (list.isNotEmpty) out[kind] = list;
    }
    return out;
  }

  ParentSearchState copyWith({
    ParentSearchStatus? status,
    String? query,
    ParentSearchKind? Function()? filter,
    List<String>? recent,
    List<ParentSearchHit>? hits,
    bool? partial,
    Failure? Function()? failure,
  }) => ParentSearchState(
    status: status ?? this.status,
    query: query ?? this.query,
    filter: filter != null ? filter() : this.filter,
    recent: recent != null ? List.of(recent) : this.recent,
    hits: hits != null ? List.of(hits) : this.hits,
    partial: partial ?? this.partial,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    query,
    filter,
    recent,
    hits,
    partial,
    failure,
  ];
}
