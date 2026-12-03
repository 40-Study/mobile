import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/bloc/commerce/cart_badge_cubit.dart';
import 'package:study/features/student/presentation/commerce/cart/cart_screen.dart';
import 'package:study/l10n/app_localizations.dart';

/// Icon giỏ hàng có badge số khoá, mở màn giỏ hàng.
class CourseCartButton extends StatelessWidget {
  const CourseCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return BlocSelector<CartBadgeCubit, CartBadgeState, int?>(
      selector: (s) => s.count,
      builder: (context, count) {
        final n = count ?? 0;
        return IconButton(
          key: const Key('course_detail_header_cart'),
          tooltip: n > 0
              ? l10n.studentCartTooltipCount(n)
              : l10n.studentCartTooltip,
          onPressed: () async {
            final cubit = context.read<CartBadgeCubit>();
            await openStudentCart(context);
            if (!cubit.isClosed) await cubit.refresh();
          },
          icon: Badge(
            isLabelVisible: n > 0,
            label: Text(n > 99 ? '99+' : '$n'),
            child: Icon(
              Icons.shopping_cart_outlined,
              color: cs.onSurfaceVariant,
            ),
          ),
        );
      },
    );
  }
}
