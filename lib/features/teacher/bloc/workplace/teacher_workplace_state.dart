import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/auth/data/models/organization_model.dart';

/// Nơi làm việc đang chọn của giáo viên.
@immutable
class TeacherWorkplaceState extends Equatable {
  const TeacherWorkplaceState({
    this.initialized = false,
    this.busy = false,
    this.scopeLoaded = false,
    this.activeOrg,
    this.organizations = const [],
    this.failure,
    this.revision = 0,
  });

  /// Đã đọc xong phạm vi lần đầu (thành công hoặc lỗi).
  final bool initialized;

  /// Đang xoay phiên sang tổ chức khác.
  final bool busy;

  /// Đã có phạm vi hợp lệ ít nhất một lần; false thì màn theo phạm vi hiện
  /// lỗi thay vì lặng lẽ rơi về dữ liệu cá nhân.
  final bool scopeLoaded;

  /// Tổ chức đang chọn (null = cá nhân).
  final OrganizationModel? activeOrg;
  final List<OrganizationModel> organizations;

  /// Lỗi tải phạm vi / đổi nơi làm việc gần nhất.
  final Failure? failure;

  /// Tăng sau mỗi lần đổi tổ chức thành công → dựng lại các tab theo phạm vi.
  final int revision;

  TeacherWorkplaceState copyWith({
    bool? initialized,
    bool? busy,
    bool? scopeLoaded,
    OrganizationModel? Function()? activeOrg,
    List<OrganizationModel>? organizations,
    Failure? Function()? failure,
    int? revision,
  }) => TeacherWorkplaceState(
    initialized: initialized ?? this.initialized,
    busy: busy ?? this.busy,
    scopeLoaded: scopeLoaded ?? this.scopeLoaded,
    activeOrg: activeOrg == null ? this.activeOrg : activeOrg(),
    organizations: organizations ?? this.organizations,
    failure: failure == null ? this.failure : failure(),
    revision: revision ?? this.revision,
  );

  @override
  List<Object?> get props => [
    initialized,
    busy,
    scopeLoaded,
    activeOrg,
    organizations,
    failure,
    revision,
  ];
}
