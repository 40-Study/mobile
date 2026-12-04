import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/features/parent/presentation/absence/child_absence_labels.dart';
import 'package:study/features/parent/presentation/attendance/child_records_common.dart';
import 'package:study/features/student/bloc/absence/student_absence_list_cubit.dart';
import 'package:study/features/student/presentation/absence/student_absence_detail_sheet.dart';
import 'package:study/features/student/presentation/absence/student_absence_widgets.dart';
import 'package:study/features/student/repository/absence/student_absence_repository.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Mở danh sách đơn của học viên (Tài khoản, Chuyên cần, thông báo).
Future<void> openStudentAbsenceRequests(
  BuildContext context, {
  String? initialRequestId,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute<void>(
    builder: (_) =>
        StudentAbsenceRequestsScreen(initialRequestId: initialRequestId),
  ),
);

/// "Đơn xin phép vắng": gồm cả đơn phụ huynh gửi; lọc trạng thái, phân
/// trang, chi tiết + huỷ đơn mình gửi còn chờ duyệt.
class StudentAbsenceRequestsScreen extends StatelessWidget {
  const StudentAbsenceRequestsScreen({
    super.key,
    this.repository,
    this.initialRequestId,
  });

  /// Inject cho test; mặc định lấy từ DI.
  final StudentAbsenceRepository? repository;

  /// Mở thẳng chi tiết đơn này sau lần tải đầu (thông báo duyệt/từ chối).
  final String? initialRequestId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentAbsenceListCubit(
        repository ?? diContainer<StudentAbsenceRepository>(),
      )..load(),
      child: _ListView(initialRequestId: initialRequestId),
    );
  }
}

class _ListView extends StatefulWidget {
  const _ListView({this.initialRequestId});

  final String? initialRequestId;

  @override
  State<_ListView> createState() => _ListViewState();
}

class _ListViewState extends State<_ListView> {
  late String? _pendingOpen = widget.initialRequestId;

  Future<void> _showDetail(
    BuildContext context,
    StudentAbsenceListCubit cubit,
    AbsenceRequest request,
  ) async {
    final cancel = await showStudentAbsenceDetail(
      context,
      request,
      cancelling: cubit.state.cancellingIds.contains(request.id),
    );
    if (cancel) await cubit.cancel(request.id);
  }

  // Thông báo duyệt/từ chối: mở chi tiết đơn một lần sau lần tải đầu
  void _onStatus(BuildContext context, StudentAbsenceListState state) {
    final id = _pendingOpen;
    if (id == null) return;
    if (state.status == StudentAbsenceListStatus.failure) _pendingOpen = null;
    if (state.status != StudentAbsenceListStatus.success) return;
    _pendingOpen = null;
    final match = state.items.where((r) => r.id == id).firstOrNull;
    if (match != null) {
      _showDetail(context, context.read<StudentAbsenceListCubit>(), match);
    }
  }

  void _onNotice(BuildContext context, StudentAbsenceListState state) {
    final l10n = AppLocalizations.of(context)!;
    final notice = state.notice!;
    final failure = notice.failure;
    final text = switch (notice.kind) {
      StudentAbsenceNoticeKind.cancelled => l10n.parentP2AbsenceCancelledNotice,
      StudentAbsenceNoticeKind.cancelFailed =>
        failure == null
            ? l10n.parentP2ErrorCancel
            : studentAbsenceFailureText(
                l10n,
                failure,
                action: ChildRecordsAction.cancel,
              ),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        title: Text(l10n.studentAbsenceTitle),
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<StudentAbsenceListCubit, StudentAbsenceListState>(
            listenWhen: (prev, next) => prev.status != next.status,
            listener: _onStatus,
          ),
          BlocListener<StudentAbsenceListCubit, StudentAbsenceListState>(
            listenWhen: (prev, next) =>
                next.notice != null && prev.notice != next.notice,
            listener: _onNotice,
          ),
        ],
        child: BlocBuilder<StudentAbsenceListCubit, StudentAbsenceListState>(
          builder: (context, state) {
            final cubit = context.read<StudentAbsenceListCubit>();
            return RefreshIndicator(
              onRefresh: cubit.load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                children: [
                  _FilterBar(
                    selected: state.filter,
                    onSelected: cubit.changeFilter,
                  ),
                  ..._content(context, state, cubit, l10n),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    StudentAbsenceListState state,
    StudentAbsenceListCubit cubit,
    AppLocalizations l10n,
  ) {
    if (state.isLoading && state.items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    final failure = state.failure;
    if (state.status == StudentAbsenceListStatus.failure &&
        failure != null &&
        state.items.isEmpty) {
      return [
        ChildRecordsError(
          message: studentAbsenceFailureText(l10n, failure),
          onRetry: cubit.load,
        ),
      ];
    }
    return [
      if (failure != null && !state.failedOnLoadMore)
        ChildRecordsStaleBanner(onRetry: cubit.load),
      if (state.items.isEmpty)
        state.filter == null
            ? AppStateView(
                key: const Key('student_absence_empty'),
                icon: Icons.description_outlined,
                title: l10n.studentAbsenceEmptyTitle,
                message: l10n.studentAbsenceEmptyBody,
              )
            : ChildRecordsEmpty(
                message: l10n.parentP2AbsenceEmptyFiltered,
                icon: Icons.event_busy_outlined,
              )
      else
        AppRowGroup(
          surface: false,
          children: [
            for (final item in state.items)
              _RequestRow(
                key: Key('student_absence_request_${item.id}'),
                request: item,
                onTap: () => _showDetail(context, cubit, item),
              ),
          ],
        ),
      if (failure != null && state.failedOnLoadMore)
        ChildRecordsError(
          message: studentAbsenceFailureText(l10n, failure),
          onRetry: cubit.loadMore,
        )
      else if (state.hasMore)
        Center(
          child: TextButton(
            key: const Key('student_absence_load_more'),
            onPressed: state.loadingMore ? null : cubit.loadMore,
            child: state.loadingMore
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.parentP2LoadMore),
          ),
        ),
    ];
  }
}

/// Lọc trạng thái: một dòng chip cuộn ngang.
class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onSelected});

  final AbsenceRequestStatus? selected;
  final ValueChanged<AbsenceRequestStatus?> onSelected;

  static const _filters = <AbsenceRequestStatus?>[
    null,
    AbsenceRequestStatus.pending,
    AbsenceRequestStatus.approved,
    AbsenceRequestStatus.rejected,
    AbsenceRequestStatus.cancelled,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final filter in _filters) ...[
            ChoiceChip(
              key: Key('student_absence_filter_${filter?.name ?? 'all'}'),
              label: Text(filter?.label(l10n) ?? l10n.parentP2AbsenceFilterAll),
              selected: filter == selected,
              onSelected: (_) => onSelected(filter),
            ),
            AppSpacing.hGap8,
          ],
        ],
      ),
    );
  }
}

/// Dòng đơn phẳng: vạch màu trạng thái · buổi + thời gian/lý do · "Phụ huynh
/// gửi" (đậm) · nhãn trạng thái.
class _RequestRow extends StatelessWidget {
  const _RequestRow({super.key, required this.request, required this.onTap});

  final AbsenceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final tone = request.status.tone;
    final sub = [
      studentAbsenceTimeText(l10n, request.sessionDate, request.startTime, ''),
      request.reason,
    ].where((s) => s.isNotEmpty).join(' · ');
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3,
                  decoration: BoxDecoration(
                    color: childRecordsToneDotColor(context, tone),
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
                AppSpacing.hGap12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentAbsenceSessionTitle(
                          l10n,
                          className: request.className,
                          sessionNumber: request.sessionNumber,
                        ),
                        style: tt.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (sub.isNotEmpty)
                        Text(
                          sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: tt.bodySmall?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      if (!request.isFiledByStudent)
                        Text(
                          l10n.studentAbsenceFiledByParent,
                          style: tt.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                    ],
                  ),
                ),
                AppSpacing.hGap8,
                Center(
                  child: ChildRecordsStatus(
                    label: request.status.label(l10n),
                    tone: tone,
                    trailing: true,
                  ),
                ),
                Center(
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
