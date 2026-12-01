import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/features/auth/data/models/models.dart';
import 'package:study/features/auth/repository/auth_repository.dart';
import 'package:study/features/parent/presentation/children/manage_children_screen.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/student/data/family_link_errors.dart';

class _Auth extends Mock implements AuthRepository {}

class _LinkRepo extends Mock implements ParentLinkRepository {}

const _an = UserModel(id: 'c1', email: 'an@example.com', fullName: 'Nguyễn An');
const _binh = UserModel(
  id: 'c2',
  email: 'binh@example.com',
  fullName: 'Trần Bình',
);

void main() {
  group('ManageChildrenScreen', () {
    late _Auth auth;
    late _LinkRepo linkRepo;

    setUp(() {
      auth = _Auth();
      linkRepo = _LinkRepo();
      when(() => auth.getChildren()).thenAnswer((_) async => [_an, _binh]);
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        RepositoryProvider<AuthRepository>.value(
          value: auth,
          child: MaterialApp(
            locale: const Locale('vi'),
            supportedLocales: appSupportedLocales,
            localizationsDelegates: appLocalizationsDelegates,
            home: ManageChildrenScreen(linkRepository: linkRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tapUnlinkAndConfirm(WidgetTester tester, String id) async {
      await tester.tap(find.byKey(Key('unlink_child_$id')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('unlink_child_confirm')));
      await tester.pump();
    }

    testWidgets('should not call API when confirm dialog is dismissed', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.byKey(const Key('unlink_child_c1')));
      await tester.pumpAndSettle();
      expect(find.text('Huỷ liên kết với con?'), findsOneWidget);
      await tester.tap(find.text('Không'));
      await tester.pumpAndSettle();

      verifyNever(() => linkRepo.unlinkChild(any()));
      expect(find.text('Nguyễn An'), findsOneWidget);
    });

    testWidgets('should unlink then reload children from server', (
      tester,
    ) async {
      when(
        () => linkRepo.unlinkChild('c1'),
      ).thenAnswer((_) async => const Result.success(null));
      await pump(tester);
      // Server sau unlink chỉ còn Bình
      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      verify(() => linkRepo.unlinkChild('c1')).called(1);
      verify(() => auth.getChildren()).called(2);
      expect(find.text('Nguyễn An'), findsNothing);
      expect(find.text('Trần Bình'), findsOneWidget);
      expect(find.text('Đã huỷ liên kết với con.'), findsOneWidget);
    });

    testWidgets('should keep child and show backend error on failure', (
      tester,
    ) async {
      when(() => linkRepo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(
            code: 'INVALID_ID',
            statusCode: 400,
            message: 'Mã không hợp lệ.',
          ),
        ),
      );
      await pump(tester);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      expect(find.text('Nguyễn An'), findsOneWidget);
      expect(find.text('Mã không hợp lệ.'), findsOneWidget);
      // Không reload khi server chưa gỡ liên kết
      verify(() => auth.getChildren()).called(1);
    });

    testWidgets('should map LINK_NOT_FOUND and resync list', (tester) async {
      when(() => linkRepo.unlinkChild('c1')).thenAnswer(
        (_) async => const Result.failure(
          ServerFailure(
            code: FamilyLinkErrorCode.linkNotFound,
            statusCode: 404,
          ),
        ),
      );
      await pump(tester);
      when(() => auth.getChildren()).thenAnswer((_) async => [_binh]);

      await tapUnlinkAndConfirm(tester, 'c1');
      await tester.pumpAndSettle();

      expect(
        find.text('Không tìm thấy liên kết đang hoạt động.'),
        findsOneWidget,
      );
      expect(find.text('Nguyễn An'), findsNothing);
    });

    testWidgets('should disable unlink buttons while request is pending', (
      tester,
    ) async {
      final completer = Completer<ApiResult<void>>();
      when(
        () => linkRepo.unlinkChild(any()),
      ).thenAnswer((_) => completer.future);
      await pump(tester);

      await tapUnlinkAndConfirm(tester, 'c1');
      // Chờ dialog đóng xong; spinner chặn pumpAndSettle
      await tester.pump(const Duration(milliseconds: 500));

      // Card đang xử lý hiện spinner, card khác bị disable
      expect(find.byKey(const Key('unlink_child_c1')), findsNothing);
      final other = tester.widget<IconButton>(
        find.byKey(const Key('unlink_child_c2')),
      );
      expect(other.onPressed, isNull);
      await tester.tap(find.byKey(const Key('unlink_child_c2')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Huỷ liên kết với con?'), findsNothing);

      completer.complete(const Result.success(null));
      await tester.pumpAndSettle();
      verify(() => linkRepo.unlinkChild('c1')).called(1);
      verifyNever(() => linkRepo.unlinkChild('c2'));
    });
  });
}
