import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/utils/uuid.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/repository/absence/child_absence_repository.dart';
import 'package:study/features/parent/repository/parent_learning_repository.dart';

enum ParentSessionActionsStatus { initial, loading, ready }

/// Quyền thao tác ở chi tiết buổi học: nhắn giáo viên, xin phép vắng.
@immutable
class ParentSessionActionsState extends Equatable {
  const ParentSessionActionsState({
    this.status = ParentSessionActionsStatus.initial,
    this.instructorId,
    this.instructorName,
    this.canRequestAbsence = false,
    this.absenceRequest,
  });

  final ParentSessionActionsStatus status;

  /// Người nhận DM; backend vẫn quyết định quyền tạo hội thoại.
  final String? instructorId;
  final String? instructorName;

  /// Buổi chưa diễn ra và chưa có đơn pending/approved.
  final bool canRequestAbsence;

  /// Đơn pending/approved của buổi này (nếu có) → "Xem đơn".
  final AbsenceRequest? absenceRequest;

  bool get canMessageTeacher => instructorId != null;

  ParentSessionActionsState copyWith({
    ParentSessionActionsStatus? status,
    String? Function()? instructorId,
    String? Function()? instructorName,
    bool? canRequestAbsence,
    AbsenceRequest? Function()? absenceRequest,
  }) => ParentSessionActionsState(
    status: status ?? this.status,
    instructorId: instructorId != null ? instructorId() : this.instructorId,
    instructorName: instructorName != null
        ? instructorName()
        : this.instructorName,
    canRequestAbsence: canRequestAbsence ?? this.canRequestAbsence,
    absenceRequest: absenceRequest != null
        ? absenceRequest()
        : this.absenceRequest,
  );

  @override
  List<Object?> get props => [
    status,
    instructorId,
    instructorName,
    canRequestAbsence,
    absenceRequest,
  ];
}

class ParentSessionActionsCubit extends Cubit<ParentSessionActionsState> {
  ParentSessionActionsCubit({
    required this.childId,
    required this.sessionId,
    required this.sessionStart,
    required this.isUpcoming,
    this.classId,
    this.sessionInstructorId,
    this.sessionInstructorName,
    ParentLearningRepository? learningRepository,
    ChildAbsenceRepository? absenceRepository,
    DateTime Function()? clock,
  }) : _learning = learningRepository,
       _absence = absenceRepository,
       _clock = clock ?? DateTime.now,
       super(const ParentSessionActionsState());

  final String childId;
  final String sessionId;
  final String? classId;
  final String? sessionInstructorId;
  final String? sessionInstructorName;
  final DateTime sessionStart;

  /// Status buổi là upcoming (không phải đang học/đã xong/huỷ/đổi lịch).
  final bool isUpcoming;
  final ParentLearningRepository? _learning;
  final ChildAbsenceRepository? _absence;
  final DateTime Function() _clock;

  Future<void> load() async {
    // Prevent duplicate load
    if (isClosed || state.status != ParentSessionActionsStatus.initial) return;
    emit(state.copyWith(status: ParentSessionActionsStatus.loading));
    final results = await Future.wait<Object?>([
      _resolveInstructor(),
      _resolveAbsence(),
    ]);
    if (isClosed) return;
    final (canRequest, request) = results[1]! as (bool, AbsenceRequest?);
    final (instructorId, instructorName) = results[0]! as (String?, String?);
    emit(
      ParentSessionActionsState(
        status: ParentSessionActionsStatus.ready,
        instructorId: instructorId,
        instructorName: instructorName,
        canRequestAbsence: canRequest,
        absenceRequest: request,
      ),
    );
  }

  /// Gửi đơn xong → khoá nút xin vắng; đơn của buổi này thì giữ để "Xem đơn".
  void absenceCreated(AbsenceRequest created) {
    if (isClosed) return;
    emit(
      state.copyWith(
        canRequestAbsence: false,
        absenceRequest: created.sessionId == sessionId ? () => created : null,
      ),
    );
  }

  // Giữ ID và tên cùng nguồn. Không đổi người nhận khi backend từ chối DM.
  Future<(String?, String?)> _resolveInstructor() async {
    if (!isUuid(childId)) return (null, null);
    final sessionTeacher = sessionInstructorId?.trim();
    if (sessionTeacher != null && sessionTeacher.isNotEmpty) {
      return isUuid(sessionTeacher)
          ? (sessionTeacher, sessionInstructorName?.trim())
          : (null, null);
    }
    final repo = _learning;
    final cls = classId;
    if (repo == null || !isUuid(cls)) return (null, null);
    try {
      final detail = await repo.getClassDetail(cls!, childId: childId);
      if (detail == null || detail.isPreview) return (null, null);
      final id = detail.instructorId?.trim();
      return isUuid(id) ? (id, detail.teacherName.trim()) : (null, null);
    } catch (_) {
      return (null, null);
    }
  }

  // Lỗi tải đơn → vẫn cho mở form (form + backend 409 chặn trùng)
  Future<(bool, AbsenceRequest?)> _resolveAbsence() async {
    final repo = _absence;
    if (repo == null || !isUuid(childId) || !isUuid(sessionId)) {
      return (false, null);
    }
    final canRequest = isUpcoming && sessionStart.isAfter(_clock());
    try {
      // API chỉ lọc theo status (không theo buổi) → đọc trang đầu 50 đơn;
      // đơn cũ hơn bị sót thì form + server 409 vẫn chặn trùng.
      final results = await Future.wait([
        for (final status in const [
          AbsenceRequestStatus.pending,
          AbsenceRequestStatus.approved,
        ])
          repo.getRequests(childId, pageSize: 50, status: status),
      ]);
      final existing = [
        for (final r in results) ...?r.valueOrNull?.items,
      ].where((i) => i.sessionId == sessionId).firstOrNull;
      return (canRequest && existing == null, existing);
    } catch (_) {
      return (canRequest, null);
    }
  }
}
