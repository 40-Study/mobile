import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/teacher/bloc/common/teacher_load_state.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_load_view.dart';
import 'package:study/l10n/app_localizations.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi'));

  Future<void> pump(
    WidgetTester tester,
    TeacherLoadState<String> state, {
    VoidCallback? onRetry,
    Widget? loading,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: Scaffold(
        body: TeacherLoadView<String>(
          state: state,
          onRetry: onRetry ?? () {},
          loading: loading,
          builder: (_, data) => Text('data:$data'),
        ),
      ),
    ),
  );

  group('TeacherLoadView', () {
    testWidgets('should show spinner before first data', (tester) async {
      await pump(tester, const TeacherLoadState<String>());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.textContaining('data:'), findsNothing);
    });

    testWidgets('should show custom loading widget', (tester) async {
      await pump(
        tester,
        const TeacherLoadState<String>(status: TeacherLoadStatus.loading),
        loading: const Text('custom-loading'),
      );
      expect(find.text('custom-loading'), findsOneWidget);
    });

    testWidgets('should show content on success', (tester) async {
      await pump(
        tester,
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.success,
          data: 'x',
          hasData: true,
        ),
      );
      expect(find.text('data:x'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('should keep content with progress bar while refreshing', (
      tester,
    ) async {
      await pump(
        tester,
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.loading,
          data: 'x',
          hasData: true,
        ),
      );
      expect(find.text('data:x'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('should show localized failure and retry', (tester) async {
      var retries = 0;
      await pump(
        tester,
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.failure,
          failure: ServerFailure(code: 'CLASS_ARCHIVED', statusCode: 409),
        ),
        onRetry: () => retries++,
      );
      expect(find.text(vi.teacherErrorClassArchived), findsOneWidget);
      await tester.tap(find.text(vi.tryAgainButton));
      expect(retries, 1);
    });

    testWidgets('should keep child state across refresh', (tester) async {
      Future<void> show(TeacherLoadState<String> state) => tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: Scaffold(
            body: TeacherLoadView<String>(
              state: state,
              onRetry: () {},
              builder: (_, data) => _Counter(label: data),
            ),
          ),
        ),
      );

      await show(
        const TeacherLoadState<String>(status: TeacherLoadStatus.loading),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await show(
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.success,
          data: 'a',
          hasData: true,
        ),
      );
      await tester.tap(find.byType(_Counter));
      await tester.pump();
      expect(find.text('a:1'), findsOneWidget);

      // Refresh: thanh tiến độ hiện, state con giữ nguyên
      await show(
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.loading,
          data: 'a',
          hasData: true,
        ),
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('a:1'), findsOneWidget);

      await show(
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.success,
          data: 'b',
          hasData: true,
        ),
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text('b:1'), findsOneWidget);
    });

    testWidgets('should show error view when a refresh fails', (tester) async {
      await pump(
        tester,
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.success,
          data: 'x',
          hasData: true,
        ),
      );
      await pump(
        tester,
        const TeacherLoadState<String>(
          status: TeacherLoadStatus.failure,
          data: 'x',
          hasData: true,
          failure: ServerFailure(code: 'CLASS_ARCHIVED', statusCode: 409),
        ),
      );
      expect(find.text(vi.teacherErrorClassArchived), findsOneWidget);
      expect(find.text('data:x'), findsNothing);
    });
  });
}

/// Widget con có state (đếm số lần chạm) để kiểm tra không bị dựng lại.
class _Counter extends StatefulWidget {
  const _Counter({required this.label});
  final String label;
  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _taps = 0;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _taps++),
    child: Text('${widget.label}:$_taps'),
  );
}
