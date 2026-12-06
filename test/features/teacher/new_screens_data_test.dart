import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/teacher/data/article_html.dart';
import 'package:study/features/teacher/data/class_api.dart';
import 'package:study/features/teacher/data/lesson_attachments_api.dart';
import 'package:study/features/teacher/bloc/courses/lesson_attachments_cubit.dart';
import 'package:study/features/teacher/data/live_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/data/teacher_core.dart';
import 'package:study/features/teacher/data/wallet_api.dart';
import 'package:study/features/teacher/presentation/earnings/teacher_wallet_detail_screen.dart';
import 'package:study/features/teacher/repository/teacher_course_content_repository_impl.dart';

/// Fake API trả JSON theo đúng shape handler BE.
class _Api extends TeacherApi {
  _Api(this.routes) : super(dio: Dio());
  final Map<String, dynamic Function(dynamic data)> routes;
  final calls = <(String, String, dynamic)>[];
  dynamic _hit(String verb, String path, dynamic data) {
    calls.add((verb, path, data));
    final route = routes['$verb $path'];
    if (route == null) throw StateError('unexpected $verb $path');
    return route(data);
  }

  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      _hit('GET', path, query);
  @override
  Future<dynamic> post(String path, {dynamic data}) async =>
      _hit('POST', path, data);
  @override
  Future<dynamic> delete(String path, {dynamic data}) async =>
      _hit('DELETE', path, data);
}

void main() {
  group('teacherParseArticle', () {
    test('should parse Tiptap HTML into typed blocks', () {
      final blocks = teacherParseArticle(
        '<h2>Vòng lặp</h2><p><strong>while</strong> lặp &amp; dừng</p>'
        '<ul><li>Một</li><li>Hai</li></ul><ol><li>A</li><li>B</li></ol>'
        '<pre><code>while n &lt; 3:\n    n += 1</code></pre>'
        '<img src="https://x.test/a.png"><script>alert(1)</script>',
      );
      expect(blocks.map((b) => b.kind), [
        TeacherArticleBlockKind.heading,
        TeacherArticleBlockKind.paragraph,
        TeacherArticleBlockKind.bullet,
        TeacherArticleBlockKind.bullet,
        TeacherArticleBlockKind.numbered,
        TeacherArticleBlockKind.numbered,
        TeacherArticleBlockKind.code,
        TeacherArticleBlockKind.image,
      ]);
      expect(blocks[0].level, 2);
      expect(blocks[1].plain, 'while lặp & dừng');
      expect(blocks[1].spans.first.bold, isTrue);
      expect(blocks[1].spans.last.bold, isFalse);
      expect(blocks[5].level, 2);
      expect(blocks[6].text, 'while n < 3:\n    n += 1');
      expect(blocks[7].text, 'https://x.test/a.png');
      expect(blocks.any((b) => b.plain.contains('alert')), isFalse);
    });

    test('should split plain text without tags into paragraphs', () {
      final blocks = teacherParseArticle('Dòng một\n\nDòng hai');
      expect(blocks.map((b) => b.plain), ['Dòng một', 'Dòng hai']);
    });
  });

  group('teacherArticleApply', () {
    test('should wrap the selection in strong and move caret after it', () {
      final (text, start, end) = teacherArticleApply(
        'a while b',
        2,
        7,
        TeacherArticleFormat.bold,
      );
      expect(text, 'a <strong>while</strong> b');
      expect(start, end);
      expect(start, 'a <strong>while</strong>'.length);
    });

    test('should turn selected lines into list items', () {
      final (text, _, _) = teacherArticleApply(
        'x\ny',
        0,
        3,
        TeacherArticleFormat.bullets,
      );
      expect(text, '<ul>\n<li>x</li>\n<li>y</li>\n</ul>');
    });

    test('should escape code and quote link urls', () {
      final (code, _, _) = teacherArticleApply(
        'a<b',
        0,
        3,
        TeacherArticleFormat.code,
      );
      expect(code, '<pre><code>a&lt;b</code></pre>');
      final (link, _, _) = teacherArticleApply(
        '',
        0,
        0,
        TeacherArticleFormat.link,
        url: 'https://x.test/?q="1"',
      );
      expect(link, contains('href="https://x.test/?q=&quot;1&quot;"'));
    });

    test('should accept only http(s) urls', () {
      expect(teacherArticleUrlValid('https://youtube.com/watch'), isTrue);
      expect(teacherArticleUrlValid('javascript:alert(1)'), isFalse);
      expect(teacherArticleUrlValid('ftp://x.test'), isFalse);
    });
  });

  group('LessonAttachmentsCubit', () {
    LessonAttachmentsCubit cubitOf(_Api api) => LessonAttachmentsCubit(
      content: TeacherCourseContentRepositoryImpl(api),
      lessonId: 'l1',
    );

    Map<String, dynamic> dto(String id, String name) => {
      'id': id,
      'file_name': name,
      'file_size': 2516582,
      'mime_type': 'application/pdf',
      'url': 'https://minio.test/$id',
      'url_expires_at': '2026-12-03T10:15:00Z',
      'created_at': '2026-12-02T08:00:00Z',
    };

    test('should load items from data.items of the list response', () async {
      final api = _Api({
        'GET /lessons/l1/attachments': (_) => {
          'message': 'Attachments retrieved successfully',
          'data': {
            'items': [dto('a1', 'Slide.pdf')],
          },
        },
      });
      final c = cubitOf(api);
      await c.load();
      expect(c.state.items.single.fileName, 'Slide.pdf');
      expect(c.state.items.single.extension, 'pdf');
      expect(teacherFileSize(c.state.items.single.fileSize), '2,4 MB');
      await c.close();
    });

    test('should reject disallowed type and >4MB before calling API', () async {
      final api = _Api({});
      final c = cubitOf(api);
      await c.upload(path: '/tmp/a.exe', fileName: 'a.exe', size: 10);
      await c.upload(path: '/tmp/b.pdf', fileName: 'b.pdf', size: 5 << 20);
      expect(c.state.uploads.map((u) => u.issue), [
        TeacherAttachmentIssue.type,
        TeacherAttachmentIssue.size,
      ]);
      expect(api.calls, isEmpty);
      c.dismiss(c.state.uploads.first);
      expect(c.state.uploads, hasLength(1));
      await c.close();
    });

    test('should remove the item only after DELETE succeeds', () async {
      final api = _Api({
        'GET /lessons/l1/attachments': (_) => {
          'data': {
            'items': [dto('a1', 'A.pdf'), dto('a2', 'B.pdf')],
          },
        },
        'DELETE /lessons/l1/attachments/a2': (_) => {'message': 'ok'},
      });
      final c = cubitOf(api);
      await c.load();
      expect(await c.delete(c.state.items[1]), isNull);
      expect(c.state.items.map((a) => a.id), ['a1']);
      // Route lạ → fake ném StateError → Failure, tài liệu vẫn còn
      expect(await c.delete(c.state.items[0]), isNotNull);
      expect(c.state.items.map((a) => a.id), ['a1']);
      expect(c.state.deleting, isEmpty);
      await c.close();
    });
  });

  group('teacherEvaluateLive', () {
    test('should parse data.evaluations and put high risk first', () async {
      final api = _Api({
        'POST /livestreams/s1/evaluate': (_) => {
          'message': 'success',
          'data': {
            'count': 3,
            'evaluations': [
              {
                'id': 'e1',
                'student_name': 'Minh Anh',
                'overall_score': 86,
                'risk_level': 'low',
                'notified_parent_count': 0,
              },
              {
                'id': 'e2',
                'student_name': 'Khang',
                'overall_score': 41,
                'risk_level': 'high',
                'notified_parent_count': 2,
                'ai_analysis': {
                  'strengths': ['Hỏi bài'],
                },
              },
              {
                'id': 'e3',
                'student_name': 'Thảo',
                'overall_score': 60,
                'risk_level': 'medium',
              },
            ],
          },
        },
      });
      final rows = await teacherEvaluateLive(api, 's1');
      expect(rows.map((e) => e.id), ['e2', 'e3', 'e1']);
      expect(rows.first.notifiedParentCount, 2);
      expect(rows.first.listOf('strengths'), ['Hỏi bài']);
    });
  });

  group('TeacherLiveRecording', () {
    test('should allow import/delete only for external link recordings', () {
      final hosted = TeacherLiveRecording({
        'source': 'hosted',
        'import_status': 'none',
      });
      final link = TeacherLiveRecording({
        'source': 'external',
        'import_status': 'none',
      });
      final importing = TeacherLiveRecording({
        'source': 'external',
        'import_status': 'pending',
      });
      final imported = TeacherLiveRecording({
        'source': 'hosted',
        'import_status': 'done',
      });
      expect((hosted.canImport, hosted.canDelete), (false, false));
      expect((link.canImport, link.canDelete), (true, true));
      expect((importing.canImport, importing.canDelete), (false, false));
      expect((imported.canImport, imported.canDelete), (false, true));
    });

    test('should post url and part to recordings/external', () async {
      final api = _Api({
        'POST /livestream/s1/recordings/external': (_) => {
          'data': <String, dynamic>{},
        },
      });
      await teacherAddExternalRecording(
        api,
        's1',
        url: ' https://youtu.be/x ',
        part: 2,
      );
      expect(api.calls.single.$3, {'url': 'https://youtu.be/x', 'part': 2});
    });
  });

  group('teacherTxKind', () {
    test('should trust direction over refunded order status', () {
      expect(
        teacherTxKind({'direction': 'in', 'status': 'refunded'}),
        TeacherTxKind.income,
      );
      expect(
        teacherTxKind({'direction': 'none', 'status': 'pending'}),
        TeacherTxKind.pending,
      );
    });
  });

  group('teacherPendingOrders', () {
    test('should merge pending and processing orders newest first', () async {
      final queries = <Map<String, dynamic>>[];
      final api = _Api({
        'GET /wallet/teacher/transactions': (q) {
          queries.add(Map.of(q as Map<String, dynamic>));
          return {
            'transactions': [
              {
                'id': 'sale:${q['status']}',
                'status': q['status'],
                'created_at': q['status'] == 'pending'
                    ? '2026-12-02T13:00:00Z'
                    : '2026-12-02T14:00:00Z',
              },
            ],
            'total_count': 1,
          };
        },
      });
      final rows = await teacherPendingOrders(api);
      expect(queries.map((q) => q['status']).toSet(), {
        'pending',
        'processing',
      });
      expect(rows.map((r) => r['id']), ['sale:processing', 'sale:pending']);
    });
  });

  group('teacherLoadGradebook', () {
    test('should expose is_finalized from the gradebook DTO', () async {
      final api = _Api({
        'GET /classes/c1/grades': (_) => {
          'data': {
            'class_id': 'c1',
            'is_finalized': true,
            'columns': <dynamic>[],
            'students': <dynamic>[],
          },
        },
        'GET /classes/c1/students': (_) => {
          'data': {'students': <dynamic>[], 'total': 0},
        },
      });
      expect((await teacherLoadGradebook(api, 'c1')).finalized, isTrue);
    });
  });

  group('TeacherClassData', () {
    test('should read substitute pending row and format VN open time', () {
      final row = TeacherClassData({
        'id': 'c',
        'name': 'IELTS',
        'teacher_role': 'substitute',
        'can_manage': false,
        'access_opens_at': '2026-12-05T19:00:00+07:00',
      });
      expect(row.substitute, isTrue);
      expect(row.locked, isTrue);
      expect(teacherVnClock(row.accessOpensAt!), '19:00 05/12');
    });
  });
}
