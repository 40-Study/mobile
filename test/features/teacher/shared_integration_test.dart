import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/auth_interceptor.dart';
import 'package:study/features/auth/data/auth_storage.dart';
import 'package:study/features/auth/data/session_expired_notifier.dart';
import 'package:study/features/teacher/bloc/video/video_upload_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/advanced/teacher_messages_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_fetch_view.dart';
import 'package:study/features/teacher/repository/teacher_video_upload_repository_impl.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final Future<ResponseBody> Function(RequestOptions, Stream<Uint8List>?)
  respond;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? stream,
    Future<void>? cancelFuture,
  ) => respond(options, stream);
  @override
  void close({bool force = false}) {}
}

class _UploadApi extends TeacherApi {
  _UploadApi() : super(dio: Dio());
  final calls = <String>[];
  final chunks = <int>[];
  bool mismatch = false;
  String storageBase = 'https://storage.example.test';
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    calls.add(path);
    return {
      'data': {
        'upload_id': 'upload',
        'file_name': mismatch ? 'different.mp4' : 'lesson.mp4',
        'file_size': 6,
        'can_resume': true,
        'chunk_size': 3,
        'total_chunks': 2,
        'completed_chunks': [1],
      },
    };
  }

  @override
  Future<dynamic> post(String path, {dynamic data}) async {
    calls.add(path);
    if (path.endsWith('/init'))
      return {
        'data': {'upload_id': 'upload', 'chunk_size': 3, 'total_chunks': 2},
      };
    if (path.endsWith('/presigned-urls'))
      return {
        'data': {
          'urls': [
            {
              'chunk_number': data['chunk_numbers'][0],
              'url': '$storageBase/chunk/${data['chunk_numbers'][0]}',
            },
          ],
        },
      };
    if (path.endsWith('/chunk-complete')) {
      chunks.add(data['chunk_number'] as int);
      return {
        'data': {'success': true},
      };
    }
    return {
      'data': {'upload_id': 'upload', 'status': 'processing', 'success': true},
    };
  }
}

class _ContactsApi extends TeacherApi {
  _ContactsApi() : super(dio: Dio());
  final paths = <String>[];
  final queries = <Map<String, dynamic>?>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    paths.add(path);
    queries.add(query);
    if (path == '/teachers/me/contacts') {
      final inClass = query?['class_id'] == 'org-class';
      return {
        'data': {
          'contacts': [
            if (inClass)
              {
                'user_id': 'org-student',
                'kind': 'student',
                'name': 'Học viên trong tổ chức',
                'contexts': [
                  {'class_id': 'org-class', 'class_name': 'Lớp tổ chức'},
                ],
                'children': <dynamic>[],
              },
          ],
          'total': inClass ? 1 : 0,
          'filters': {
            'courses': <dynamic>[],
            'classes': [
              {'id': 'org-class', 'name': 'Lớp tổ chức'},
            ],
          },
        },
      };
    }
    return {
      'data': {'students': <dynamic>[], 'total': 0},
    };
  }
}

void main() {
  testWidgets(
    'organization class students can be selected without owning a course',
    (tester) async {
      final api = _ContactsApi();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherContactPickerScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lớp tổ chức').last);
      await tester.pumpAndSettle();
      expect(find.text('Học viên trong tổ chức'), findsOneWidget);
      // Danh bạ GV (cùng luật guard tạo DM) lọc theo lớp tổ chức
      expect(api.paths, contains('/teachers/me/contacts'));
      expect(api.queries.last?['class_id'], 'org-class');
      expect(api.paths, isNot(contains('/teachers/me/students')));
      expect(tester.takeException(), isNull);
    },
  );
  test('select-org carries bearer while public login does not', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final storage = SharedPreferencesAuthStorage(
      await SharedPreferences.getInstance(),
    );
    await storage.saveTokens(
      accessToken: 'teacher-token',
      refreshToken: 'refresh',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final requests = <RequestOptions>[];
    dio.httpClientAdapter = _Adapter((options, stream) async {
      requests.add(options);
      return ResponseBody.fromString(
        '{}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });
    dio.interceptors.add(
      AuthInterceptor(
        authStorage: storage,
        dio: dio,
        sessionNotifier: SessionExpiredNotifier(),
      ),
    );
    final api = TeacherApi(dio: dio);
    await api.post('/auth/select-org', data: {'organization_id': 'org'});
    await api.post('/auth/login');
    expect(requests.first.path, '/api/auth/select-org');
    expect(requests.first.headers['Authorization'], 'Bearer teacher-token');
    expect(requests.last.headers.containsKey('Authorization'), isFalse);
    dio.close();
  });
  testWidgets(
    'async retry works and parent rebuild does not reload the request',
    (tester) async {
      var calls = 0;
      late StateSetter update;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,

          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return TeacherFetchView<String>(
                  fetch: () async {
                    calls++;
                    if (calls == 1) {
                      return const Result.failure(UnknownFailure('Offline'));
                    }
                    return const Result.success('Đã tải');
                  },
                  builder: (context, value) => Text(value),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Đã tải'), findsOneWidget);
      expect(calls, 2);
      update(() {});
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(tester.takeException(), isNull);
    },
  );
  for (final resume in [false, true]) {
    test(
      'multipart ${resume ? 'resume skips confirmed chunk' : 'uploads streamed chunks without bearer'}',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'teacher-upload-',
        );
        final file = await File(
          '${directory.path}/lesson.mp4',
        ).writeAsBytes([1, 2, 3, 4, 5, 6]);
        final api = _UploadApi(), storage = Dio();
        final bodies = <List<int>>[];
        storage.httpClientAdapter = _Adapter((options, stream) async {
          expect(
            options.headers.keys.map((e) => e.toLowerCase()),
            isNot(contains('authorization')),
          );
          bodies.add(await stream!.expand((bytes) => bytes).toList());
          return ResponseBody.fromString(
            '',
            200,
            headers: {
              'etag': ['"chunk-etag"'],
            },
          );
        });
        final upload = VideoUploadCubit(
          uploads: TeacherVideoUploadRepositoryImpl(
            api,
            storageClient: storage,
          ),
        );
        if (resume) {
          upload.selectIncomplete({'id': 'upload', 'status': 'uploading'});
        }
        await upload.upload(
          file: file,
          fileName: 'lesson.mp4',
          resourceId: 'course',
        );
        expect(upload.state.failure, isNull);
        expect(upload.state.result?['status'], 'processing');
        expect(upload.state.progress, 1);
        expect(api.chunks, resume ? [2] : [1, 2]);
        expect(
          bodies,
          resume
              ? [
                  [4, 5, 6],
                ]
              : [
                  [1, 2, 3],
                  [4, 5, 6],
                ],
        );
        await upload.close();
        await directory.delete(recursive: true);
      },
    );
  }
  test(
    'wrong resume file is rejected before bytes or completion are sent',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'teacher-upload-',
      );
      final file = await File(
        '${directory.path}/lesson.mp4',
      ).writeAsBytes([1, 2, 3, 4, 5, 6]);
      final api = _UploadApi()..mismatch = true;
      final upload = VideoUploadCubit(
        uploads: TeacherVideoUploadRepositoryImpl(api),
      )..selectIncomplete({'id': 'upload', 'status': 'uploading'});
      await upload.upload(
        file: file,
        fileName: 'lesson.mp4',
        resourceId: 'course',
      );
      expect(
        upload.state.failure,
        const ServerFailure(code: 'teacher.videoMismatch'),
      );
      expect(api.chunks, isEmpty);
      expect(api.calls.any((e) => e.endsWith('/complete')), isFalse);
      await upload.close();
      await directory.delete(recursive: true);
    },
  );
  for (final (base, allowed) in [
    ('http://storage.example.com', false),
    ('http://localhost:9000', true),
    ('http://192.168.1.20:9000', true),
  ]) {
    test(
      allowed
          ? 'should allow http for local host $base'
          : 'should reject http signed url',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'teacher-upload-',
        );
        final file = await File(
          '${directory.path}/lesson.mp4',
        ).writeAsBytes([1, 2, 3, 4, 5, 6]);
        final api = _UploadApi()..storageBase = base;
        var puts = 0;
        final storage = Dio()
          ..httpClientAdapter = _Adapter((options, stream) async {
            puts++;
            await stream?.drain<void>();
            return ResponseBody.fromString(
              '',
              200,
              headers: {
                'etag': ['"chunk-etag"'],
              },
            );
          });
        final upload = VideoUploadCubit(
          uploads: TeacherVideoUploadRepositoryImpl(
            api,
            storageClient: storage,
          ),
        );
        await upload.upload(
          file: file,
          fileName: 'lesson.mp4',
          resourceId: 'course',
        );
        if (allowed) {
          expect(upload.state.failure, isNull);
          expect(puts, 2);
        } else {
          expect(
            upload.state.failure,
            const ServerFailure(code: 'teacher.storageUrlInvalid'),
          );
          expect(puts, 0);
        }
        await upload.close();
        await directory.delete(recursive: true);
      },
    );
  }
}
