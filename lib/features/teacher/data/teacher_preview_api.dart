import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:study/features/teacher/data/teacher_api.dart';

/// Explicit opt-in for reviewing the full Teacher UI without a server.
class TeacherPreviewApi extends TeacherApi {
  TeacherPreviewApi()
    : super(dio: Dio(BaseOptions(baseUrl: 'https://preview.invalid')));

  static const enabled =
      !kReleaseMode && bool.fromEnvironment('TEACHER_UI_PREVIEW');
  static const organizationId = 'teacher-preview-org';
  static const organizationName = 'Trung tâm ABC · Mẫu';
  static const _writeError = FormatException(
    'Dữ liệu mẫu chỉ dùng để xem giao diện, không lưu thay đổi.',
  );
  String _date(int offset) {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day + offset,
    ).toIso8601String().substring(0, 10);
  }

  String get _today => _date(0);
  String get _timestamp => '${_today}T08:00:00+07:00';

  List<Map<String, dynamic>> get _classes => [
    for (final row in [
      ('python', 'Python cơ bản · PY26A', 'Python cho người mới bắt đầu', 24),
      ('web', 'Thiết kế Web · WEB26B', 'HTML, CSS & tư duy giao diện', 18),
      ('scratch', 'Sáng tạo với Scratch · SC26', 'Lập trình qua trò chơi', 16),
    ])
      {
        'id': row.$1,
        'name': row.$2,
        'course_id': row.$1,
        'course_name': row.$3,
        'description': row.$3,
        'organization_id': null,
        'status': 'active',
        'can_manage': true,
        'can_assign_teachers': true,
        'teacher_role': 'main',
        'student_count': row.$4,
        'teacher_count': 1,
        'total_students': row.$4,
        'start_date': '2026-09-01',
        'end_date': '2026-12-31',
      },
    {
      'id': 'report-sample',
      'name': 'Xác nhận giờ dạy · Mẫu',
      'organization_id': organizationId,
      'status': 'active',
      'can_manage': true,
      'student_count': 3,
    },
  ];

  List<Map<String, dynamic>> get _sessions => [
    for (final row in [
      ('python', '09:00', '10:30', 'completed', 'Biến và kiểu dữ liệu'),
      ('web', '14:00', '15:30', 'in_progress', 'Xây dựng giao diện đầu tiên'),
      ('scratch', '19:00', '20:30', 'scheduled', 'Tạo trò chơi mê cung'),
    ])
      {
        'id': 'session-${row.$1}',
        'session_id': 'session-${row.$1}',
        'class_id': row.$1,
        'date': _today,
        'start_time': row.$2,
        'end_time': row.$3,
        'status': row.$4,
        'topic': row.$5,
        'room': 'Phòng học trực tuyến',
        'notes': 'Chuẩn bị học liệu trước buổi học.',
      },
    for (final row in [
      ('confirmed', '09:00', '10:00', 'Giờ dạy đã được xác nhận'),
      ('pending', '10:00', '11:00', 'Giờ dạy đang chờ xác nhận'),
      ('needs_info', '14:00', '15:00', 'Giờ dạy cần bổ sung thông tin'),
      ('unknown', '15:00', '16:00', 'Chưa có thông tin xác nhận'),
    ])
      {
        'id': 'session-${row.$1}',
        'session_id': 'session-${row.$1}',
        'class_id': 'report-sample',
        'date': _date(-1),
        'start_time': row.$2,
        'end_time': row.$3,
        'status': 'completed',
        if (row.$1 != 'unknown') 'hour_confirmation_status': row.$1,
        'topic': row.$4,
        if (row.$1 == 'needs_info') ...{
          'rejection_reason': 'Vui lòng bổ sung nội dung đã dạy.',
          'rejected_at': _timestamp,
        },
      },
    {
      'id': 'session-substitute',
      'session_id': 'session-substitute',
      'class_id': 'report-sample',
      'date': _date(1),
      'start_time': '18:00',
      'end_time': '19:00',
      'status': 'scheduled',
      'topic': 'Buổi dạy thay · Mẫu',
      'teacher_role': 'substitute',
      'room_link': 'https://example.com/',
    },
  ];

  List<Map<String, dynamic>> get _courses => [
    for (final row in [
      ('python', 'Python cho người mới bắt đầu', 'published', 12, 48, 490000),
      ('web', 'Thiết kế Web từ con số 0', 'draft', 8, 0, 390000),
      (
        'scratch',
        'Lập trình sáng tạo với Scratch',
        'pending_review',
        10,
        0,
        290000,
      ),
    ])
      {
        'id': row.$1,
        'title': row.$2,
        'status': row.$3,
        'total_lessons': row.$4,
        'total_students': row.$5,
        'price': row.$6,
        'is_free': false,
        'level': 'beginner',
        'language': 'vi',
        'description':
            'Học từng bước qua ví dụ thực tế và các dự án nhỏ. Phù hợp với học viên bắt đầu hành trình lập trình.',
        'short_description':
            'Kiến thức nền tảng, bài học dễ hiểu và thực hành có hướng dẫn.',
        if (row.$1 == 'python')
          'thumbnail_asset': 'assets/images/python-course-cover.png',
        'updated_at': _timestamp,
        'min_video_pct': 80,
        'sequential': false,
      },
  ];

  List<Map<String, dynamic>> get _students => [
    for (final row in [
      ('minh', 'Nguyễn Hoàng Minh'),
      ('anh', 'Trần Ngọc Anh'),
      ('khanh', 'Lê Gia Khánh'),
    ])
      {
        'id': row.$1,
        'student_id': row.$1,
        'user_id': row.$1,
        'full_name': row.$2,
        'user_name': row.$1,
        'student_name': row.$2,
        'status': 'active',
        'email': '${row.$1}@example.invalid',
        'enrolled_at': _timestamp,
      },
  ];

  static const _gradeColumns = <Map<String, dynamic>>[
    {
      'id': 'practice',
      'name': 'Thực hành',
      'grade_type': 'assignment',
      'max_score': 10,
      'weight': 1,
    },
  ];

  // V3: Notifications mock data
  List<Map<String, dynamic>> get _notifications {
    final now = DateTime.now();
    final today = now.toIso8601String().substring(0, 10);
    final yesterday = now
        .subtract(const Duration(days: 1))
        .toIso8601String()
        .substring(0, 10);
    final twoDaysAgo = now
        .subtract(const Duration(days: 2))
        .toIso8601String()
        .substring(0, 10);
    return [
      {
        'id': 'notif-1',
        'notification_type': 'upcoming_session',
        'title': 'Buổi học sắp bắt đầu',
        'content': 'Python cơ bản · PY26A bắt đầu lúc 09:00',
        'created_at': '${today}T08:45:00+07:00',
        'is_read': false,
        'payload': {'session_id': 'session-python', 'class_id': 'python'},
      },
      {
        'id': 'notif-2',
        'notification_type': 'needs_completion',
        'title': 'Buổi cần hoàn tất',
        'content': 'Thiết kế Web · WEB26B hôm qua chưa được hoàn tất',
        'created_at': '${today}T07:00:00+07:00',
        'is_read': false,
        'payload': {'session_id': 'session-web', 'class_id': 'web'},
      },
      {
        'id': 'notif-3',
        'notification_type': 'schedule_changed',
        'title': 'Lịch học thay đổi',
        'content': 'Scratch · SC26 đổi sang 19:30 thay vì 19:00',
        'created_at': '${yesterday}T14:00:00+07:00',
        'is_read': true,
        'payload': {'session_id': 'session-scratch', 'class_id': 'scratch'},
      },
      {
        'id': 'notif-4',
        'notification_type': 'leave_result',
        'title': 'Đơn xin nghỉ được duyệt',
        'content': 'Đơn xin nghỉ ngày 25/11 đã được chấp nhận',
        'created_at': '${yesterday}T10:00:00+07:00',
        'is_read': true,
        'payload': {'leave_id': 'leave-1'},
      },
      {
        'id': 'notif-5',
        'notification_type': 'confirmation_feedback',
        'title': 'Giờ dạy đã xác nhận',
        'content': 'Python cơ bản ngày 18/11 đã được xác nhận',
        'created_at': '${twoDaysAgo}T09:00:00+07:00',
        'is_read': true,
        'payload': {'session_id': 'session-python', 'class_id': 'python'},
      },
      {
        'id': 'notif-org-feedback',
        'notification_type': 'confirmation_feedback',
        'title': 'Trung tâm yêu cầu bổ sung giờ dạy',
        'content': 'Mở buổi mẫu thuộc Trung tâm ABC để xem phản hồi.',
        'created_at': _timestamp,
        'is_read': false,
        'payload': {
          'session_id': 'session-needs_info',
          'class_id': 'report-sample',
          'organization_id': organizationId,
        },
      },
      {
        'id': 'notif-missing-session',
        'notification_type': 'schedule_changed',
        'title': 'Buổi mẫu đã bị xóa',
        'content': 'Dùng thông báo này để kiểm tra đích không còn tồn tại.',
        'created_at': _timestamp,
        'is_read': false,
        'payload': {'session_id': 'session-missing', 'class_id': 'python'},
      },
    ];
  }

  // V3: Leave requests mock data
  List<Map<String, dynamic>> get _leaveRequests {
    final now = DateTime.now();
    return [
      {
        'id': 'leave-1',
        'organization_id': null,
        'from_date': now
            .add(const Duration(days: 5))
            .toIso8601String()
            .substring(0, 10),
        'to_date': now
            .add(const Duration(days: 5))
            .toIso8601String()
            .substring(0, 10),
        'reason': 'Có việc gia đình cần giải quyết',
        'status': 'approved',
        'feedback': 'Đã sắp xếp giáo viên dạy thay',
        'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
        'affected_sessions': [
          {
            'id': 'session-python',
            'class_name': 'Python cơ bản',
            'date': now
                .add(const Duration(days: 5))
                .toIso8601String()
                .substring(0, 10),
            'time': '09:00 - 10:30',
          },
        ],
      },
      {
        'id': 'leave-2',
        'organization_id': null,
        'from_date': now
            .add(const Duration(days: 10))
            .toIso8601String()
            .substring(0, 10),
        'to_date': now
            .add(const Duration(days: 10))
            .toIso8601String()
            .substring(0, 10),
        'reason': 'Khám sức khỏe định kỳ',
        'status': 'pending',
        'feedback': null,
        'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
        'affected_sessions': [
          {
            'id': 'session-web',
            'class_name': 'Thiết kế Web',
            'date': now
                .add(const Duration(days: 10))
                .toIso8601String()
                .substring(0, 10),
            'time': '14:00 - 15:30',
          },
        ],
      },
      for (final row in [
        ('leave-3', 'rejected', 'Cần đề xuất ngày nghỉ khác.'),
        ('leave-4', 'withdrawn', null),
      ])
        {
          'id': row.$1,
          'organization_id': organizationId,
          'from_date': _date(12),
          'to_date': _date(13),
          'reason': 'Đơn mẫu để kiểm tra trạng thái xin nghỉ',
          'status': row.$2,
          'feedback': row.$3,
          'created_at': _timestamp,
          'affected_sessions': <dynamic>[],
        },
    ];
  }

  List<Map<String, dynamic>> _classAssignments(String classId) => [
    for (final published in [true, false])
      {
        'id': '${published ? 'practice' : 'review'}-$classId',
        'class_id': classId,
        'type': 'homework',
        'title': published
            ? 'Bài thực hành tuần 3'
            : 'Ôn tập kiến thức nền tảng',
        'description': published
            ? 'Viết chương trình đọc một số và in bình phương của số đó.'
            : 'Củng cố nội dung đã học trước buổi tiếp theo.',
        'difficulty': 'easy',
        'language': ['python'],
        'is_published': published,
        'allow_late_submission': false,
        if (published) 'end_time': '${_today}T23:00:00+07:00',
        'created_at': _timestamp,
      },
  ];

  dynamic _data(dynamic data) => {'data': data};
  dynamic _page(
    List<Map<String, dynamic>> items,
    String key,
    Map<String, dynamic>? query,
  ) {
    final page = int.tryParse('${query?['page']}') ?? 1;
    final size =
        (int.tryParse('${query?['page_size'] ?? query?['limit']}') ?? 20)
            .clamp(1, 100)
            .toInt();
    final start = (page - 1) * size;
    return _data({
      key: start < 0 || start >= items.length
          ? <Map<String, dynamic>>[]
          : items.skip(start).take(size).toList(),
      'total': items.length,
      'total_count': items.length,
      'page': page,
      'page_size': size,
      'total_pages': (items.length / size).ceil(),
    });
  }

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final route = path
        .replaceFirst(RegExp(r'^/api'), '')
        .replaceFirst(RegExp(r'/$'), '');
    final parts = route.split('/').where((s) => s.isNotEmpty).toList();
    if (route == '/classes/me' || route == '/classes')
      return _page(_classes, 'classes', query);
    if (route == '/me/timetable')
      return _data({
        'entries': _sessions,
        'cancelled_occurrences': <dynamic>[],
      });
    if (route == '/courses/mine') {
      final keyword = '${query?['keyword'] ?? ''}'.toLowerCase();
      final status = '${query?['status'] ?? ''}';
      return _page(
        _courses
            .where(
              (c) =>
                  (status.isEmpty || c['status'] == status) &&
                  '${c['title']}'.toLowerCase().contains(keyword),
            )
            .toList(),
        'courses',
        query,
      );
    }
    if (parts.length >= 2 && parts.first == 'classes') {
      final detail = _classes.where((c) => c['id'] == parts[1]).firstOrNull;
      if (detail == null)
        throw const FormatException('Lớp này chưa có trong dữ liệu mẫu.');
      if (parts.length == 2) return _data(detail);
      final sessions = _sessions
          .where((s) => s['class_id'] == parts[1])
          .toList();
      if (parts[2] == 'students') return _page(_students, 'students', query);
      if (parts[2] == 'sessions') {
        if (parts.length == 3) return _page(sessions, 'data', query);
        final session = sessions
            .where((row) => row['id'] == parts[3])
            .firstOrNull;
        if (session == null) {
          throw const FormatException('Buổi dạy không còn trong dữ liệu mẫu.');
        }
        return _data(session);
      }
      if (parts[2] == 'teachers')
        return _data([
          {
            'teacher_id': 'preview-teacher',
            'teacher': {'id': 'preview-teacher', 'full_name': 'Nguyễn Thu'},
            'role': 'primary',
          },
        ]);
      if (parts[2] == 'schedules')
        return _data([
          {
            'id': 'weekly-${parts[1]}',
            'class_id': parts[1],
            'day_of_week': DateTime.now().weekday % 7,
            'start_time': sessions.first['start_time'],
            'end_time': sessions.first['end_time'],
            'room': 'Phòng học trực tuyến',
            'is_active': true,
          },
        ]);
      if (parts[2] == 'assignments')
        return _page(_classAssignments(parts[1]), 'assignments', query);
      if (parts[2] == 'grade-columns') return _data(_gradeColumns);
      if (parts[2] == 'grades')
        return _data({
          'columns': _gradeColumns,
          'students': [
            for (var i = 0; i < _students.length - 1; i++)
              {
                ..._students[i],
                'grades': [
                  {
                    'id': 'grade-$i',
                    'title': 'Thực hành',
                    'grade_type': 'assignment',
                    'score': 8 + i * .5,
                    'max_score': 10,
                    'weight': 1,
                    'feedback': 'Nắm tốt kiến thức nền tảng.',
                  },
                ],
              },
          ],
        });
      if (parts[2] == 'final-grades')
        return _data([
          {
            'id': 'final-minh',
            'student_name': _students.first['full_name'],
            'weighted_average': 8,
            'letter_grade': 'B',
            'status': 'passed',
            'rank': 1,
            'calculated_at': _timestamp,
          },
        ]);
    }
    final assignmentId = switch (parts) {
      ['assignments', final id] ||
      ['assignments', final id, 'testcases'] ||
      ['submissions', 'assignment', final id] => id,
      _ => null,
    };
    if (assignmentId != null) {
      final assignment = _classes
          .expand((c) => _classAssignments(c['id'] as String))
          .where((a) => a['id'] == assignmentId)
          .firstOrNull;
      if (assignment != null) {
        if (parts.length == 2) return _data(assignment);
        final published = assignment['is_published'] == true;
        if (parts.first == 'assignments') {
          return _data([
            if (published)
              {
                'id': 'test-$assignmentId',
                'input': '3',
                'expected_output': '9',
                'is_hidden': false,
              },
          ]);
        }
        return _page(
          [
            if (published)
              {
                'id': 'submission-$assignmentId',
                'user': {'full_name': _students.first['full_name']},
                'verdict': 'accepted',
                'language': 'python',
                'test_cases_passed': 1,
                'total_test_cases': 1,
                'created_at': _timestamp,
                'score': 10,
                'code': 'n = int(input())\nprint(n * n)',
              },
          ],
          'data',
          query,
        );
      }
    }
    if (parts.length >= 2 && parts.first == 'courses') {
      final course = _courses.where((c) => c['id'] == parts[1]).firstOrNull;
      if (course == null)
        throw const FormatException('Khóa học này chưa có trong dữ liệu mẫu.');
      if (parts.length == 2) return _data(course);
      if (parts[2] == 'enrollments')
        return _page(
          [
            for (var i = 0; i < _students.length; i++)
              {..._students[i], 'progress_percentage': 45 + i * 15},
          ],
          'enrollments',
          query,
        );
      if (parts[2] == 'sections')
        return _data([
          for (final section in [
            (
              'intro',
              'Bắt đầu hành trình',
              ['Làm quen với môi trường học', 'Tư duy giải quyết vấn đề'],
            ),
            (
              'foundation',
              'Kiến thức nền tảng',
              ['Thực hành từng bước', 'Các lỗi thường gặp', 'Bài tập củng cố'],
            ),
            (
              'project',
              'Dự án cuối khóa',
              ['Lên ý tưởng sản phẩm', 'Hoàn thiện và chia sẻ'],
            ),
          ])
            {
              'id': section.$1,
              'title': section.$2,
              'display_order': [
                'intro',
                'foundation',
                'project',
              ].indexOf(section.$1),
              'lessons': [
                for (var i = 0; i < section.$3.length; i++)
                  {
                    'id': i == 0 && section.$1 == 'intro'
                        ? 'intro-lesson'
                        : '${section.$1}-lesson-$i',
                    'title': section.$3[i],
                    'duration_minutes': 15 + i * 5,
                    'display_order': i,
                    'is_preview': section.$1 == 'intro' && i == 0,
                  },
              ],
            },
        ]);
    }
    if (parts.length == 3 &&
        parts.first == 'lessons' &&
        parts.last == 'contents')
      return _data([
        {
          'id': 'intro-article',
          'type': 'article',
          'title': 'Chào mừng bạn',
          'article_body':
              '<p>Cùng bắt đầu hành trình lập trình qua những bài tập nhỏ.</p>',
        },
      ]);
    if (parts.length == 3 &&
        parts.first == 'sessions' &&
        parts.last == 'attendances')
      return _data([
        for (var i = 0; i < _students.length; i++)
          {
            'student_id': _students[i]['student_id'],
            'status': i == 2 ? 'late' : 'present',
            'note': '',
          },
      ]);
    if (route == '/wallet/teacher/me')
      return _data({
        'available_balance': '3250000',
        'total_earnings': '12450000',
        'total_paid_out': '8700000',
        'pending_withdrawal': '500000',
        'min_withdrawal_amount': '100000',
        'has_open_withdrawal': true,
        'bank_name': 'Vietcombank',
        'bank_account_name': 'NGUYEN THU',
        'bank_account_number': '0123456789',
      });
    if (route == '/wallet/teacher/transactions')
      return _page(
        [
          {
            'id': 'income-python',
            'amount': '490000',
            'course_name': 'Python cho người mới bắt đầu',
            'status': 'completed',
            'type': 'income',
            'created_at': _timestamp,
            'order_number': 'PREVIEW-1024',
            'buyer_name': 'Nguyễn Hoàng Minh',
          },
        ],
        'transactions',
        query,
      );
    if (route == '/wallet/teacher/withdrawals')
      return _page(
        [
          {
            'id': 'withdraw-preview',
            'amount': '500000',
            'status': 'pending',
            'created_at': _timestamp,
            'bank_name': 'Vietcombank',
            'bank_account_name': 'NGUYEN THU',
            'bank_account_number': '0123456789',
          },
        ],
        'items',
        query,
      );
    if (route == '/teacher-profiles/me')
      return _data({
        'id': 'preview-teacher',
        'status': 'approved',
        'approval_status': 'approved',
        'headline': 'Giảng viên lập trình',
        'bio': 'Đồng hành cùng học viên qua những dự án nhỏ.',
        'teaching_experience': 5,
        'specializations': <String>[],
        'specialization': 'Lập trình & công nghệ',
        'education': 'Cử nhân Công nghệ thông tin',
        'experience_years': 5,
        'department': 'Khoa học máy tính',
        'certificate_info': 'Chứng chỉ giảng dạy lập trình',
      });
    if (route == '/conversations')
      return _page(
        [
          {
            'id': 'class-python',
            'name': 'Lớp Python · Trao đổi học tập',
            'unread_count': 2,
            'last_message': {
              'content': 'Cô ơi, em đã hoàn thành bài thực hành rồi ạ.',
            },
          },
        ],
        'conversations',
        query,
      );
    if (route == '/categories')
      return _data([
        {'id': 'programming', 'name': 'Lập trình'},
      ]);
    if (route == '/tags')
      return _page(
        [
          {'id': 'beginner', 'name': 'Cho người mới'},
        ],
        'tags',
        query,
      );
    if (route == '/reminders/settings')
      return _data([
        {
          'event_type': 'class',
          'remind_before_minutes': [15],
          'channels': ['push'],
          'is_enabled': true,
        },
      ]);
    // V3: Notifications
    if (route == '/notifications')
      return _page(_notifications, 'notifications', query);
    if (route == '/notifications/unread-count')
      return _data({
        'unread_count': _notifications
            .where((n) => n['is_read'] != true)
            .length,
      });
    // V3: Leave requests
    if (route == '/me/leave-requests')
      return _page(_leaveRequests, 'leave_requests', query);
    if (route == '/me/permissions')
      return _data({
        'permissions': ['COURSES_UPDATE_OWN', 'COURSES_CREATE'],
      });
    throw FormatException(
      'Màn này chưa có dữ liệu mẫu ($route). Không kết nối máy chủ thật trong chế độ xem thử.',
    );
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async => throw _writeError;
  @override
  Future<dynamic> put(String path, {dynamic data}) async => throw _writeError;
  @override
  Future<dynamic> patch(String path, {dynamic data}) async => throw _writeError;
  @override
  Future<dynamic> delete(String path, {dynamic data}) async =>
      throw _writeError;
}
