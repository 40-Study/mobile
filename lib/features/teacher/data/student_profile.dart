/// Data model cho học viên - port từ web group-students.ts
class StudentCourse {
  StudentCourse({
    this.courseId,
    required this.courseName,
    this.className,
    required this.status,
  });

  final String? courseId;
  final String courseName;
  final String? className;
  final String status;
}

enum StudentStatus { active, graduated, inactive }

class StudentProfile {
  StudentProfile({
    required this.id,
    required this.name,
    this.studentId,
    this.parentName,
    this.parentPhone,
    required this.courses,
    required this.status,
  });

  final String id;
  final String name;
  final String? studentId;
  final String? parentName;
  final String? parentPhone;
  final List<StudentCourse> courses;
  final StudentStatus status;

  String get statusLabel {
    switch (status) {
      case StudentStatus.active:
        return 'Đang học';
      case StudentStatus.graduated:
        return 'Hoàn thành';
      case StudentStatus.inactive:
        return 'Không hoạt động';
    }
  }

  List<String> get classNames =>
      courses.map((c) => c.className ?? c.courseName).toList();

  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

StudentStatus _overallStatus(List<StudentCourse> courses) {
  if (courses.any((c) => c.status == 'active')) return StudentStatus.active;
  if (courses.isNotEmpty && courses.every((c) => c.status == 'graduated')) {
    return StudentStatus.graduated;
  }
  return StudentStatus.inactive;
}

/// Gộp danh sách rows từ API thành list học viên unique
List<StudentProfile> groupStudents(List<Map<String, dynamic>> rows) {
  final byId = <String, _StudentBuilder>{};

  for (final row in rows) {
    final id = row['id']?.toString() ?? '';
    if (id.isEmpty) continue;

    var builder = byId[id];
    if (builder == null) {
      builder = _StudentBuilder(
        id: id,
        name: row['name']?.toString() ??
            row['full_name']?.toString() ??
            'Học viên',
      );
      byId[id] = builder;
    }

    // Lấy giá trị đầu tiên khác rỗng
    builder.studentId ??= row['student_id']?.toString();
    builder.parentName ??= row['parent_name']?.toString();
    builder.parentPhone ??=
        row['parent_phone']?.toString() ?? row['phone']?.toString();

    final courseName = row['course_name']?.toString() ??
        row['class_name']?.toString() ??
        'Khoá học';
    final courseId = row['course_id']?.toString();
    final className = row['class_name']?.toString();
    final status = row['status']?.toString() ?? 'active';

    final duplicate = builder.courses.any(
      (c) => c.courseId == courseId && c.className == className,
    );
    if (!duplicate) {
      builder.courses.add(StudentCourse(
        courseId: courseId,
        courseName: courseName,
        className: className,
        status: status,
      ));
    }
  }

  return byId.values.map((b) => b.build()).toList()
    ..sort((a, b) => a.name.compareTo(b.name));
}

/// Lấy danh sách tên khoá/lớp unique cho filter dropdown
List<String> courseFilterOptions(List<StudentProfile> students) {
  final names = <String>{};
  for (final s in students) {
    for (final c in s.courses) {
      names.add(c.className ?? c.courseName);
    }
  }
  return names.toList()..sort();
}

class _StudentBuilder {
  _StudentBuilder({required this.id, required this.name});

  final String id;
  final String name;
  String? studentId;
  String? parentName;
  String? parentPhone;
  final List<StudentCourse> courses = [];

  StudentProfile build() => StudentProfile(
        id: id,
        name: name,
        studentId: studentId,
        parentName: parentName,
        parentPhone: parentPhone,
        courses: courses,
        status: _overallStatus(courses),
      );
}
