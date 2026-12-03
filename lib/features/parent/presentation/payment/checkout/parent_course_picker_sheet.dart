import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/course/data/models/course_model.dart';
import 'package:study/features/parent/bloc/payment/parent_course_picker_cubit.dart';
import 'package:study/features/parent/presentation/payment/checkout/parent_checkout_messages.dart';
import 'package:study/features/parent/presentation/payment/widgets/payment_formatters.dart';
import 'package:study/features/student/repository/student_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Sheet "Thêm khoá": tìm khoá theo tên; trả id khoá đã chọn.
Future<String?> showParentCoursePicker(
  BuildContext context, {
  required StudentRepository courses,
  required Set<String> excludedIds,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (sheetContext) => BlocProvider(
    create: (_) => ParentCoursePickerCubit(courses),
    child: Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: _CoursePickerSheet(excludedIds: excludedIds),
    ),
  ),
);

class _CoursePickerSheet extends StatelessWidget {
  const _CoursePickerSheet({required this.excludedIds});

  final Set<String> excludedIds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.parentBuyAddCourse,
                  style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              AppSpacing.vGap8,
              TextField(
                key: const Key('parent_course_picker_search'),
                autofocus: true,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: l10n.parentBuySearchHint,
                  border: const OutlineInputBorder(),
                ),
                onChanged: context.read<ParentCoursePickerCubit>().queryChanged,
              ),
              AppSpacing.vGap8,
              Expanded(
                child:
                    BlocBuilder<
                      ParentCoursePickerCubit,
                      ParentCoursePickerState
                    >(
                      builder: (context, state) => switch (state.status) {
                        ParentCoursePickerStatus.idle => AppStateView(
                          icon: Icons.search_rounded,
                          title: l10n.parentBuySearchIdle,
                        ),
                        ParentCoursePickerStatus.loading
                            when state.results.isEmpty =>
                          const Center(child: CircularProgressIndicator()),
                        ParentCoursePickerStatus.failure => AppStateView(
                          icon: Icons.error_outline_rounded,
                          isError: true,
                          title: parentCheckoutFailureText(
                            l10n,
                            state.failure!,
                          ),
                        ),
                        _ when state.results.isEmpty => AppStateView(
                          icon: Icons.search_off_rounded,
                          title: l10n.parentBuySearchEmpty,
                        ),
                        _ => ListView.separated(
                          itemCount: state.results.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, i) => _CourseResult(
                            course: state.results[i],
                            added: excludedIds.contains(state.results[i].id),
                          ),
                        ),
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseResult extends StatelessWidget {
  const _CourseResult({required this.course, required this.added});

  final CourseModel course;
  final bool added;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = course.discountPrice;
    final price = d != null && d > 0 && d < course.price ? d : course.price;
    return AppListRow(
      key: Key('parent_course_result_${course.id}'),
      title: course.title,
      subtitle: added
          ? l10n.parentBuyAlreadyAdded
          : price <= 0
          ? l10n.freeCourse
          : formatVnd(price),
      onTap: added ? null : () => Navigator.pop(context, course.id),
    );
  }
}
