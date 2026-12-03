import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/app/localization.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';

final _kids = [
  FamilyScopeChild.sample(id: 'c1', name: 'Trần Minh Anh', className: '9A'),
  FamilyScopeChild.sample(id: 'c2', name: 'Lan', className: '6B'),
];

/// Shell giả: nút mở màn con qua parentScopedRoute.
Future<void> _openScoped(WidgetTester tester, ParentChildScopeCubit cubit) {
  return tester.pumpWidget(
    MaterialApp(
      locale: const Locale('vi'),
      supportedLocales: appSupportedLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: BlocProvider.value(
        value: cubit,
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              parentScopedRoute<void>(
                context,
                (_) => Scaffold(
                  appBar: AppBar(
                    title: const Text('Sub'),
                    bottom: const ParentChildBar(),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('ParentChildBar', () {
    testWidgets('should show short-name chip and switch child via sheet', (
      tester,
    ) async {
      final cubit = ParentChildScopeCubit()..childrenLoaded(_kids);
      addTearDown(cubit.close);
      await _openScoped(tester, cubit);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(const ParentChildBar().preferredSize.height, greaterThan(0));
      expect(find.text('Minh Anh'), findsOneWidget);
      await tester.tap(find.byKey(const Key('parent_child_bar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('parent_child_option_c2')));
      await tester.pumpAndSettle();
      expect(cubit.state.singleChildId, 'c2');
      expect(find.text('Lan'), findsOneWidget);
    });

    testWidgets('should collapse to zero height with a single child', (
      tester,
    ) async {
      final cubit = ParentChildScopeCubit()
        ..childrenLoaded(_kids.take(1).toList());
      addTearDown(cubit.close);
      await _openScoped(tester, cubit);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(const ParentChildBar().preferredSize.height, 0);
      expect(find.byKey(const Key('parent_child_bar')), findsNothing);
      // AppBar chỉ còn toolbar, không chừa chỗ trống cho dải con
      final ctx = tester.element(find.text('Sub'));
      expect(
        tester.getSize(find.byType(AppBar)).height,
        Theme.of(ctx).appBarTheme.toolbarHeight ?? kToolbarHeight,
      );
    });

    testWidgets('should apply teal parent primary inside scoped route', (
      tester,
    ) async {
      final cubit = ParentChildScopeCubit()..childrenLoaded(_kids);
      addTearDown(cubit.close);
      await _openScoped(tester, cubit);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final ctx = tester.element(find.text('Sub'));
      expect(Theme.of(ctx).colorScheme.primary, const Color(0xFF0F7A6E));
    });
  });
}
