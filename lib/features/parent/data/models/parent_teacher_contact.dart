import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

/// Khoá học (kèm tên con) mà phụ huynh liên hệ giáo viên qua.
@immutable
class ParentTeacherContactContext extends Equatable {
  const ParentTeacherContactContext({
    required this.courseName,
    required this.childName,
    this.childId,
  });

  final String courseName;
  final String childName;

  /// Con học khoá này (lấy từ /children/:id/courses) để lọc theo con đang chọn.
  final String? childId;

  @override
  List<Object?> get props => [courseName, childName, childId];
}

/// Giáo viên của con mà phụ huynh nhắn được (`POST /conversations/direct`).
@immutable
class ParentTeacherContact extends Equatable {
  const ParentTeacherContact({
    required this.id,
    required this.name,
    this.contexts = const [],
  });

  final String id;

  /// Rỗng = backend không trả tên; UI dùng tên mặc định l10n.
  final String name;
  final List<ParentTeacherContactContext> contexts;

  /// Chỉ giữ khoá của [childId]; null nếu giáo viên không dạy con này.
  ParentTeacherContact? forChild(String childId) {
    final own = [
      for (final c in contexts)
        if (c.childId == null || c.childId == childId) c,
    ];
    if (own.isEmpty) return null;
    return ParentTeacherContact(id: id, name: name, contexts: own);
  }

  @override
  List<Object?> get props => [id, name, contexts];
}

/// Khoá của 1 con dùng để gom danh bạ (theo web `contactsFromChildren`).
@immutable
class ParentChildCourseRef {
  const ParentChildCourseRef({
    required this.courseName,
    this.instructorId,
    this.instructorName,
  });

  factory ParentChildCourseRef.fromJson(Map<String, dynamic> json) {
    String? str(Object? v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    return ParentChildCourseRef(
      courseName: str(json['course_name']) ?? '',
      instructorId: str(json['instructor_id']),
      instructorName: str(json['instructor_name']),
    );
  }

  /// Lớp của con (`/children/:id/classes`); lớp đã lưu trữ → null vì backend
  /// không cho nhắn GV qua lớp lưu trữ (TeacherReachRepository).
  static ParentChildCourseRef? fromClassJson(Map<String, dynamic> json) {
    if (json['status'] == 'archived') return null;
    String? str(Object? v) {
      final s = v?.toString().trim();
      return s == null || s.isEmpty ? null : s;
    }

    return ParentChildCourseRef(
      courseName: str(json['name']) ?? '',
      instructorId: str(json['instructor_id']),
      instructorName: str(json['teacher_name']),
    );
  }

  final String courseName;
  final String? instructorId;
  final String? instructorName;
}

/// Kết quả danh bạ; [totalCourses] = 0 nghĩa là con chưa có khoá nào.
@immutable
class ParentTeacherContactsResult extends Equatable {
  const ParentTeacherContactsResult({
    this.contacts = const [],
    this.totalCourses = 0,
  });

  /// Gom giáo viên trùng id qua nhiều con/khoá, bỏ khoá thiếu giảng viên.
  factory ParentTeacherContactsResult.fromChildren(
    List<
      ({String? childId, String childName, List<ParentChildCourseRef> courses})
    >
    children,
  ) {
    final byId =
        <String, ({String name, List<ParentTeacherContactContext> ctx})>{};
    var total = 0;
    for (final child in children) {
      for (final c in child.courses) {
        total++;
        final id = c.instructorId;
        if (id == null) continue;
        final ctx = ParentTeacherContactContext(
          courseName: c.courseName,
          childName: child.childName,
          childId: child.childId,
        );
        final existing = byId[id];
        if (existing == null) {
          byId[id] = (name: c.instructorName ?? '', ctx: [ctx]);
        } else if (!existing.ctx.contains(ctx)) {
          existing.ctx.add(ctx);
        }
      }
    }
    return ParentTeacherContactsResult(
      totalCourses: total,
      contacts: [
        for (final e in byId.entries)
          ParentTeacherContact(
            id: e.key,
            name: e.value.name,
            contexts: List.unmodifiable(e.value.ctx),
          ),
      ],
    );
  }

  final List<ParentTeacherContact> contacts;
  final int totalCourses;

  /// Có khoá nhưng không khoá nào có giảng viên.
  bool get missingInstructor => contacts.isEmpty && totalCourses > 0;

  @override
  List<Object?> get props => [contacts, totalCourses];
}
