import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/bloc/payment/parent_child_checkout_cubit.dart';
import 'package:study/features/parent/data/models/family_scope_child.dart';
import 'package:study/features/parent/data/models/parent_payment_model.dart';
import 'package:study/features/parent/presentation/children/widgets/parent_flat_section.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_checkout_messages.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_class_picker_sheet.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_course_picker_sheet.dart';
import 'package:study/features/parent/presentation/payment/qr/parent_payment_qr_screen.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/parent/presentation/widgets/parent_child_bar.dart';
import 'package:study/features/parent/presentation/widgets/parent_section.dart';
import 'package:study/features/parent/repository/parent_payment_repository.dart';
import 'package:study/features/student/presentation/learning/widgets/thumbnail_placeholder.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở màn mua khoá cho con (màn 23) bằng route phụ huynh.
Future<void> openParentChildCheckout(
  BuildContext context, {
  String? childId,
  List<CourseModel> initialCourses = const [],
  ParentPaymentRepository? paymentRepository,
}) => Navigator.of(context).push<void>(
  parentScopedRoute<void>(
    context,
    (_) => ParentChildCheckoutScreen(
      childId: childId,
      initialCourses: initialCourses,
      paymentRepository: paymentRepository,
    ),
  ),
);

/// Mua khoá cho con: không qua giỏ, tạo đơn rồi sang màn QR học phí.
class ParentChildCheckoutScreen extends StatelessWidget {
  const ParentChildCheckoutScreen({
    super.key,
    this.childId,
    this.initialCourses = const [],
    this.paymentRepository,
    this.courseRepository,
    this.children,
    this.clock = DateTime.now,
    this.idempotencyKeyFactory,
  });

  /// Con mua cho; null = con đang chọn ở thanh trên.
  final String? childId;
  final List<CourseModel> initialCourses;
  final ParentPaymentRepository? paymentRepository;
  final StudentRepository? courseRepository;

  /// Danh sách con (test); mặc định đọc từ [ParentChildScopeCubit].
  final List<FamilyScopeChild>? children;
  final DateTime Function() clock;
  final String Function()? idempotencyKeyFactory;

  @override
  Widget build(BuildContext context) {
    final payment = paymentRepository ?? diContainer<ParentPaymentRepository>();
    final courses = courseRepository ?? diContainer<StudentRepository>();
    final scope = context.read<ParentChildScopeCubit?>()?.state;
    final kids = children ?? scope?.children ?? const <FamilyScopeChild>[];
    final initialChild =
        childId ?? scope?.singleChildId ?? kids.firstOrNull?.id;
    return BlocProvider(
      create: (_) => ParentChildCheckoutCubit(
        payment: payment,
        courses: courses,
        childId: initialChild,
        initialCourses: initialCourses,
        idempotencyKeyFactory: idempotencyKeyFactory,
      ),
      child: _CheckoutView(
        payment: payment,
        courses: courses,
        kids: kids,
        clock: clock,
      ),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView({
    required this.payment,
    required this.courses,
    required this.kids,
    required this.clock,
  });

  final ParentPaymentRepository payment;
  final StudentRepository courses;
  final List<FamilyScopeChild> kids;
  final DateTime Function() clock;

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _coupon = TextEditingController();
  final _note = TextEditingController();
  // Chặn mở 2 sheet chồng nhau
  bool _sheetOpen = false;

  @override
  void dispose() {
    _coupon.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    try {
      await action();
    } finally {
      _sheetOpen = false;
    }
  }

  Future<void> _pickChild(String? current) => _guard(() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => _ChildPickerSheet(kids: widget.kids, current: current),
    );
    if (picked != null && mounted) {
      context.read<ParentChildCheckoutCubit>().childSelected(picked);
    }
  });

  Future<void> _pickClass(ParentCheckoutItem item) => _guard(() async {
    final cubit = context.read<ParentChildCheckoutCubit>();
    final picked = await showParentClassPicker(
      context,
      repository: widget.payment,
      courseId: item.course.id,
      courseTitle: item.course.title,
      selectedId: item.selectedClass?.id,
    );
    if (picked != null && !cubit.isClosed) {
      cubit.classSelected(item.course.id, picked);
    }
  });

  Future<void> _addCourse(ParentChildCheckoutState state) => _guard(() async {
    final cubit = context.read<ParentChildCheckoutCubit>();
    final id = await showParentCoursePicker(
      context,
      courses: widget.courses,
      excludedIds: {for (final i in state.items) i.course.id},
    );
    if (id != null && !cubit.isClosed) await cubit.courseAdded(id);
  });

  Future<void> _onCreated(ParentChildOrder order) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    if (order.isPayable(widget.clock())) {
      // Sang màn QR học phí đã có; back từ QR không quay lại form đã gửi
      await navigator.pushReplacement(
        parentScopedRoute<void>(
          context,
          (_) => ParentPaymentQrScreen(
            order: order,
            repository: widget.payment,
            clock: widget.clock,
          ),
        ),
      );
      return;
    }
    // Đơn 0đ: backend ghi danh con ngay
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.parentBuyEnrolledFree)));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ParentChildCheckoutCubit, ParentChildCheckoutState>(
      listenWhen: (a, b) =>
          b.createdOrder != null && a.createdOrder != b.createdOrder,
      listener: (context, state) => _onCreated(state.createdOrder!),
      builder: (context, state) {
        final cubit = context.read<ParentChildCheckoutCubit>();
        return PopScope(
          // Đang tạo đơn thì giữ màn để không mất kết quả
          canPop: !state.isSubmitting,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.parentBuyTitle)),
            body: ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                _ChildHeader(
                  child: widget.kids
                      .where((k) => k.id == state.childId)
                      .firstOrNull,
                  canChange: widget.kids.length > 1 && !state.isSubmitting,
                  onChange: () => _pickChild(state.childId),
                ),
                ParentSectionHeader(
                  l10n.parentBuySelectedCourses(
                    state.items.length,
                    kParentCheckoutMaxCourses,
                  ),
                ),
                if (state.items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: kParentSectionHPadding,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      l10n.parentBuyNoCourse,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                for (var i = 0; i < state.items.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: kParentSectionHPadding,
                      endIndent: kParentSectionHPadding,
                    ),
                  _CourseItemRow(
                    key: Key('parent_buy_item_${state.items[i].course.id}'),
                    item: state.items[i],
                    enabled: !state.isSubmitting,
                    onPickClass: () => _pickClass(state.items[i]),
                    onRemove: () =>
                        cubit.courseRemoved(state.items[i].course.id),
                  ),
                ],
                if (!state.isFull)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      kParentSectionHPadding,
                      AppSpacing.sm,
                      kParentSectionHPadding,
                      0,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        key: const Key('parent_buy_add_course'),
                        onPressed: state.addingCourse || state.isSubmitting
                            ? null
                            : () => _addCourse(state),
                        icon: state.addingCourse
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add_rounded),
                        label: Text(l10n.parentBuyAddCourse),
                      ),
                    ),
                  ),
                if (state.addFailure != null)
                  _ErrorLine(
                    text: parentCheckoutFailureText(l10n, state.addFailure!),
                  ),
                AppSpacing.vGap12,
                _CouponField(
                  controller: _coupon,
                  applied: state.couponCode,
                  enabled: !state.isSubmitting,
                  onApply: () => cubit.couponApplied(_coupon.text),
                  onClear: () {
                    _coupon.clear();
                    cubit.couponApplied('');
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: kParentSectionHPadding,
                    vertical: AppSpacing.sm,
                  ),
                  child: TextField(
                    key: const Key('parent_buy_note'),
                    controller: _note,
                    enabled: !state.isSubmitting,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 500,
                    onChanged: cubit.noteChanged,
                    decoration: InputDecoration(
                      labelText: l10n.parentBuyNoteLabel,
                      hintText: l10n.parentBuyNoteHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                _Kv(
                  label: l10n.parentP4Subtotal,
                  value: formatVnd(state.subtotal),
                ),
                if (state.couponCode.isNotEmpty)
                  _Kv(
                    label: l10n.parentP4Discount,
                    value: l10n.parentBuyDiscountAtCheckout,
                  ),
                _Kv(
                  label: l10n.parentP4Total,
                  value: formatVnd(state.subtotal),
                  emphasize: true,
                ),
              ],
            ),
            bottomNavigationBar: _Footer(state: state, onSubmit: cubit.submit),
          ),
        );
      },
    );
  }
}

class _ChildHeader extends StatelessWidget {
  const _ChildHeader({
    required this.child,
    required this.canChange,
    required this.onChange,
  });

  final FamilyScopeChild? child;
  final bool canChange;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = child;
    return AppListRow(
      key: const Key('parent_buy_child'),
      leading: ParentRowAvatar(name: c?.name ?? '?', url: c?.avatarUrl),
      title: c == null ? l10n.parentBuyPickChild : l10n.parentBuyFor(c.name),
      subtitle: c?.className,
      trailing: canChange
          ? TextButton(
              key: const Key('parent_buy_change_child'),
              onPressed: onChange,
              child: Text(l10n.parentBuyChange),
            )
          : null,
    );
  }
}

class _ChildPickerSheet extends StatelessWidget {
  const _ChildPickerSheet({required this.kids, required this.current});

  final List<FamilyScopeChild> kids;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.parentBuyPickChild,
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            for (final k in kids)
              ListTile(
                key: Key('parent_buy_child_option_${k.id}'),
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  k.id == current
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: k.id == current ? cs.primary : cs.onSurfaceVariant,
                ),
                title: Text(k.name),
                subtitle: k.className == null ? null : Text(k.className!),
                selected: k.id == current,
                onTap: () => Navigator.pop(context, k.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _CourseItemRow extends StatelessWidget {
  const _CourseItemRow({
    super.key,
    required this.item,
    required this.enabled,
    required this.onPickClass,
    required this.onRemove,
  });

  final ParentCheckoutItem item;
  final bool enabled;
  final VoidCallback onPickClass;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final course = item.course;
    final url = course.thumbnailUrl;
    final placeholder = ThumbnailPlaceholder(cs: cs);
    final cls = item.selectedClass;
    final link = TextButton(
      key: Key('parent_buy_pick_class_${course.id}'),
      onPressed: enabled ? onPickClass : null,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(48, 36),
        alignment: AlignmentDirectional.centerStart,
      ),
      child: Text(
        cls == null ? l10n.parentBuyPickClass : l10n.parentBuyChangeClass,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kParentSectionHPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: SizedBox(
              width: 56,
              height: 42,
              child: url == null || url.isEmpty
                  ? placeholder
                  : CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      memCacheWidth: 168,
                      placeholder: (_, _) => placeholder,
                      errorWidget: (_, _, _) => placeholder,
                    ),
            ),
          ),
          AppSpacing.hGap12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (item.needsClass) ...[
                  Text(
                    cls == null
                        ? l10n.parentBuyClassMissing
                        : (cls.name.isEmpty
                              ? l10n.parentClassDefaultName
                              : cls.name),
                    style: tt.bodySmall?.copyWith(
                      color: cls == null
                          ? context.tokens.warningText
                          : cs.onSurfaceVariant,
                      fontWeight: cls == null ? FontWeight.w700 : null,
                    ),
                  ),
                  link,
                ] else
                  Text(
                    l10n.parentBuySelfPaced,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                Text(
                  item.price <= 0 ? l10n.freeCourse : formatVnd(item.price),
                  style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          IconButton(
            key: Key('parent_buy_remove_${course.id}'),
            tooltip: l10n.parentBuyRemoveCourse,
            onPressed: enabled ? onRemove : null,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _CouponField extends StatelessWidget {
  const _CouponField({
    required this.controller,
    required this.applied,
    required this.enabled,
    required this.onApply,
    required this.onClear,
  });

  final TextEditingController controller;
  final String applied;
  final bool enabled;
  final VoidCallback onApply;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    if (applied.isNotEmpty) {
      return AppListRow(
        key: const Key('parent_buy_coupon_applied'),
        leading: Icon(Icons.local_offer_outlined, color: cs.primary),
        title: l10n.parentBuyCouponApplied(applied),
        subtitle: l10n.parentBuyCouponHint,
        trailing: TextButton(
          onPressed: enabled ? onClear : null,
          child: Text(l10n.parentBuyCouponRemove),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: kParentSectionHPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              key: const Key('parent_buy_coupon'),
              controller: controller,
              enabled: enabled,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: l10n.parentBuyCouponLabel,
                hintText: l10n.parentBuyCouponPlaceholder,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => onApply(),
            ),
          ),
          AppSpacing.hGap8,
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: FilledButton.tonal(
              key: const Key('parent_buy_coupon_apply'),
              onPressed: enabled ? onApply : null,
              child: Text(l10n.parentBuyCouponApply, style: tt.labelLarge),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kv extends StatelessWidget {
  const _Kv({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: kParentSectionHPadding,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: emphasize
                    ? tt.titleSmall?.copyWith(fontWeight: FontWeight.w700)
                    : tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            AppSpacing.hGap8,
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: emphasize
                    ? tt.titleMedium?.copyWith(fontWeight: FontWeight.w900)
                    : tt.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        kParentSectionHPadding,
        AppSpacing.sm,
        kParentSectionHPadding,
        0,
      ),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline_rounded, size: 18, color: cs.error),
            AppSpacing.hGap8,
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.onSubmit});

  final ParentChildCheckoutState state;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final missing = state.missingClassCount;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Lỗi tạo đơn đặt sát nút để luôn thấy
              if (state.submitFailure != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      parentCheckoutFailureText(l10n, state.submitFailure!),
                      key: const Key('parent_buy_error'),
                      style: tt.bodySmall?.copyWith(color: cs.error),
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          missing > 0
                              ? l10n.parentBuyMissingClass(missing)
                              : l10n.parentBuyTotalCourses(state.items.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: missing > 0
                                ? context.tokens.warningText
                                : cs.onSurfaceVariant,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            formatVnd(state.subtotal),
                            style: tt.titleLarge?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.hGap12,
                  Flexible(
                    child: AppButton(
                      key: const Key('parent_buy_submit'),
                      label: l10n.parentBuyCreateOrder,
                      expand: false,
                      loading: state.isSubmitting,
                      onPressed: state.canSubmit ? onSubmit : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
