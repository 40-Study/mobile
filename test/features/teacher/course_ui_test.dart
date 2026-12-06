import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_cubit.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/courses/teacher_courses_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';

class _Api extends TeacherApi {
  _Api() : super(dio: Dio());
  final requests = <String>[];
  @override
  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    requests.add(path);
    if (path == '/wallet/teacher/me')
      return {
        'data': {'available_balance': '1500000'},
      };
    return {
      'data': {'courses': <dynamic>[], 'total': 0},
    };
  }
}

void main() {
  group('Teacher course UI', () {
    testWidgets(
      'refresh should keep the message composer focused and draft intact',
      (tester) async {
        var calls = 0;
        final pending = Completer<ApiResult<String>>();
        final input = TextEditingController();
        final cubit = TeacherLoadCubit<String>(() {
          calls++;
          return calls == 1
              ? Future.value(const Result.success('Đã tải'))
              : pending.future;
        });
        unawaited(cubit.load());
        addTearDown(cubit.close);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,

            home: Scaffold(
              body:
                  BlocBuilder<
                    TeacherLoadCubit<String>,
                    TeacherLoadState<String>
                  >(
                    bloc: cubit,
                    builder: (context, state) => TeacherLoadView<String>(
                      state: state,
                      onRetry: cubit.load,
                      builder: (_, value) => Column(
                        children: [
                          Text(value),
                          TextField(controller: input),
                        ],
                      ),
                    ),
                  ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Bản nháp đang viết');
        unawaited(cubit.refresh());
        await tester.pump();
        expect(tester.testTextInput.isVisible, isTrue);
        expect(find.text('Bản nháp đang viết'), findsOneWidget);
        pending.complete(const Result.success('Có tin nhắn mới'));
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);
        expect(input.text, 'Bản nháp đang viết');
        await tester.pumpWidget(const SizedBox.shrink());
        input.dispose();
      },
    );
    testWidgets('empty course collection should differ from filtered empty', (
      tester,
    ) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherCoursesScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Khóa học đầu tiên của bạn'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Nháp'));
      await tester.pumpAndSettle();
      expect(find.text('Không có khóa khớp bộ lọc'), findsOneWidget);
      await tester.tap(find.text('Xóa bộ lọc'));
      await tester.pumpAndSettle();
      expect(find.text('Khóa học đầu tiên của bạn'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    // Thay test cũ "mở upload video từ lối tắt": mobile chỉ xem khoá học,
    // lối tạo khoá/upload video đã bỏ, chỉ còn ghi chú soạn trên web.
    testWidgets('courses should not expose authoring shortcuts', (
      tester,
    ) async {
      final api = _Api();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: TeacherCoursesScreen(api: api),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thu nhập cá nhân'), findsNothing);
      expect(find.text('Video'), findsNothing);
      expect(find.text('Tạo'), findsNothing);
      expect(find.text('Tạo khóa đầu tiên'), findsNothing);
      expect(
        find.byKey(const Key('teacher_courses_edit_on_web')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
    testWidgets(
      'explicit refresh should retain content without requests on rebuild',
      (tester) async {
        var calls = 0;
        late StateSetter update;
        final pending = Completer<ApiResult<String>>();
        final cubit = TeacherLoadCubit<String>(() {
          calls++;
          return calls == 1
              ? Future.value(const Result.success('Nội dung cũ'))
              : pending.future;
        });
        unawaited(cubit.load());
        addTearDown(cubit.close);
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,

            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) {
                  update = setState;
                  return BlocBuilder<
                    TeacherLoadCubit<String>,
                    TeacherLoadState<String>
                  >(
                    bloc: cubit,
                    builder: (context, state) => TeacherLoadView<String>(
                      state: state,
                      onRetry: cubit.load,
                      builder: (_, value) => ListView(children: [Text(value)]),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Dựng lại cây cha không gọi lại request
        update(() {});
        await tester.pump();
        expect(calls, 1);
        unawaited(cubit.refresh());
        // Một frame để BlocBuilder nhận state loading (stream bất đồng bộ)
        await tester.pump();
        await tester.pump();
        expect(find.text('Nội dung cũ'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        pending.complete(const Result.success('Nội dung mới'));
        await tester.pumpAndSettle();
        expect(find.text('Nội dung mới'), findsOneWidget);
        expect(calls, 2);
      },
    );
  });
}
