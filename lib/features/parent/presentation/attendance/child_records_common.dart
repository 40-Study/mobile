import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/features/parent/bloc/child_scope/parent_child_scope_cubit.dart';
import 'package:study/features/parent/data/absence/absence_request_models.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/utils/network_failure_text.dart';

/// Ngữ cảnh lỗi để chọn câu fallback / 404 phù hợp.
enum ChildRecordsAction { load, submit, cancel }

/// Map [Failure] sang câu l10n; không bao giờ hiện message thô từ backend.
String childRecordsFailureText(
  AppLocalizations l10n,
  Failure failure, {
  ChildRecordsAction action = ChildRecordsAction.load,
}) {
  final fallback = switch (action) {
    ChildRecordsAction.load => l10n.parentP2ErrorLoad,
    ChildRecordsAction.submit => l10n.parentP2ErrorSubmit,
    ChildRecordsAction.cancel => l10n.parentP2ErrorCancel,
  };
  return switch (failure) {
    NetworkFailure() => networkFailureText(l10n, failure),
    UnauthorizedFailure() => l10n.studentSessionExpired,
    ServerFailure(:final code, :final statusCode) => switch (code) {
      'ERR_CHILD_PERMISSION_DENIED' => l10n.parentP2ErrorNoPermission,
      'ERR_CHILD_NOT_LINKED' => l10n.parentP2ErrorNotLinked,
      'ERR_SESSION_CANCELLED' => l10n.parentP2ErrorSessionCancelled,
      'ERR_ABSENCE_REQUEST_DUPLICATE' => l10n.parentP2ErrorDuplicate,
      'ERR_ABSENCE_ALREADY_APPROVED' => l10n.parentP2ErrorAlreadyApproved,
      'ERR_ABSENCE_REQUEST_NOT_PENDING' => l10n.parentP2ErrorNotPending,
      'ERR_CLASS_ARCHIVED' => l10n.parentP2ErrorClassArchived,
      kErrSessionAlreadyStarted => l10n.parentP2ErrorSessionStarted,
      'ERR_ABSENCE_NOT_REQUESTER' => l10n.parentP2ErrorNotRequester,
      'ERR_ABSENCE_CONFIRM_REQUIRED' => l10n.parentP2ErrorConfirmRequired,
      'ERR_VALIDATION' ||
      'ERR_INVALID_REQUEST' ||
      'ERR_INVALID_ID' => l10n.parentP2ErrorValidation,
      _ when statusCode == 404 => switch (action) {
        ChildRecordsAction.submit => l10n.parentP2ErrorSessionNotFound,
        ChildRecordsAction.cancel => l10n.parentP2ErrorRequestNotFound,
        ChildRecordsAction.load => fallback,
      },
      _ => fallback,
    },
    _ => fallback,
  };
}

final _dayFormat = DateFormat('dd/MM/yyyy');
final _shortDayFormat = DateFormat('dd/MM');
final _dateTimeFormat = DateFormat('HH:mm dd/MM/yyyy');

String formatChildDay(DateTime date) => _dayFormat.format(date);

/// `04/12` cho dòng ngắn (popover, ô chọn buổi).
String formatChildShortDay(DateTime date) => _shortDayFormat.format(date);

/// Hiển thị theo giờ VN (UTC+7) bất kể timezone máy.
String formatChildVnDateTime(DateTime instant) =>
    _dateTimeFormat.format(instant.toUtc().add(const Duration(hours: 7)));

/// Tông màu trạng thái phụ huynh; chỉ tô chữ/chấm, không tô nền.
///
/// danger (đỏ) CHỈ cho quá hạn/lỗi/bị từ chối; warning (cam) cho vắng chưa
/// xin phép, đi muộn, chờ duyệt; info = primary (có phép, sắp học).
enum ChildRecordsTone { success, warning, danger, info, neutral }

/// Màu chữ theo [tone].
Color childRecordsToneColor(BuildContext context, ChildRecordsTone tone) {
  final cs = Theme.of(context).colorScheme;
  final tokens = context.tokens;
  return switch (tone) {
    ChildRecordsTone.success => tokens.success,
    ChildRecordsTone.warning => tokens.warningText,
    ChildRecordsTone.danger => cs.error,
    ChildRecordsTone.info => cs.primary,
    ChildRecordsTone.neutral => cs.onSurfaceVariant,
  };
}

/// Màu chấm theo [tone]; cam chấm sáng hơn chữ.
Color childRecordsToneDotColor(BuildContext context, ChildRecordsTone tone) =>
    tone == ChildRecordsTone.warning
    ? context.tokens.warning
    : childRecordsToneColor(context, tone);

/// Trạng thái dạng chấm màu + chữ cùng màu (thay chip nền màu).
class ChildRecordsStatus extends StatelessWidget {
  const ChildRecordsStatus({
    super.key,
    required this.label,
    required this.tone,
    this.trailing = false,
  });

  final String label;
  final ChildRecordsTone tone;

  /// Đặt cuối dòng → giới hạn bề ngang để chữ lớn không tràn.
  final bool trailing;

  @override
  Widget build(BuildContext context) {
    final color = childRecordsToneColor(context, tone);
    if (trailing) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.3,
        ),
        child: ChildRecordsStatus(label: label, tone: tone),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ChildRecordsDot(color: childRecordsToneDotColor(context, tone)),
        AppSpacing.hGap4,
        Flexible(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class ChildRecordsDot extends StatelessWidget {
  const ChildRecordsDot({super.key, required this.color, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Khối lỗi + nút thử lại.
class ChildRecordsError extends StatelessWidget {
  const ChildRecordsError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xl,
        horizontal: AppSpacing.lg,
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 40, color: cs.error),
          AppSpacing.vGap12,
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          AppSpacing.vGap12,
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.tryAgainButton),
          ),
        ],
      ),
    );
  }
}

class ChildRecordsEmpty extends StatelessWidget {
  const ChildRecordsEmpty({super.key, required this.message, this.icon});

  final String message;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xxl,
        horizontal: AppSpacing.lg,
      ),
      child: Column(
        children: [
          Icon(
            icon ?? Icons.inbox_outlined,
            size: 40,
            color: cs.onSurfaceVariant,
          ),
          AppSpacing.vGap12,
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Dòng báo làm mới lỗi khi vẫn đang hiện dữ liệu cũ (chữ màu, không khung).
class ChildRecordsStaleBanner extends StatelessWidget {
  const ChildRecordsStaleBanner({super.key, required this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Row(
        children: [
          Icon(Icons.sync_problem_rounded, size: 18, color: cs.error),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              l10n.parentP2StaleData,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cs.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.tryAgainButton)),
        ],
      ),
    );
  }
}

/// Dòng báo một lần (vd "Đã gửi đơn"), chữ màu theo tông.
class ChildRecordsNote extends StatelessWidget {
  const ChildRecordsNote({
    super.key,
    required this.text,
    this.tone = ChildRecordsTone.success,
    this.icon = Icons.check_circle_outline_rounded,
  });

  final String text;
  final ChildRecordsTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = childRecordsToneColor(context, tone);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          AppSpacing.hGap8,
          Expanded(
            child: Text(
              text,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Đáy màn: một nút chính, kẻ mảnh phía trên.
class ChildRecordsFooter extends StatelessWidget {
  const ChildRecordsFooter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Nút "Xin phép nghỉ" ở đáy các màn chuyên cần/đơn.
class ChildAbsenceCreateButton extends StatelessWidget {
  const ChildAbsenceCreateButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      key: const Key('absence_create'),
      label: AppLocalizations.of(context)!.parentDrawerAbsence,
      icon: Icons.add_rounded,
      onPressed: onPressed,
    );
  }
}

/// Chọn con cho màn chỉ xem một con.
///
/// Có [ParentChildScopeCubit]: dùng con đang chọn và dựng lại khi đổi con.
/// Mở kèm [childId] cụ thể (Chi tiết con, thông báo) thì chọn con đó trên
/// thanh chọn con trước. Không có scope (mở ngoài shell) → dùng [childId].
class ParentSingleChildBuilder extends StatefulWidget {
  const ParentSingleChildBuilder({
    super.key,
    this.childId,
    required this.builder,
  });

  final String? childId;
  final Widget Function(BuildContext context, String childId) builder;

  @override
  State<ParentSingleChildBuilder> createState() =>
      _ParentSingleChildBuilderState();
}

class _ParentSingleChildBuilderState extends State<ParentSingleChildBuilder> {
  @override
  void initState() {
    super.initState();
    final scope = context.read<ParentChildScopeCubit?>();
    final id = widget.childId;
    if (scope != null &&
        id != null &&
        scope.state.singleChildId != id &&
        scope.state.childById(id) != null) {
      scope.childSelected(id);
    }
  }

  String? _resolve(ParentChildScopeState? scope) {
    final requested = widget.childId;
    if (scope == null || !scope.hasChildren) return requested;
    // Con được yêu cầu không thuộc scope → giữ con đó, không theo thanh chọn
    if (requested != null && scope.childById(requested) == null) {
      return requested;
    }
    return scope.singleChildId;
  }

  Widget _build(BuildContext context, String? id) {
    if (id == null) {
      return ChildRecordsEmpty(
        message: AppLocalizations.of(context)!.parentP2ErrorNotLinked,
        icon: Icons.link_off_rounded,
      );
    }
    return widget.builder(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final scope = context.read<ParentChildScopeCubit?>();
    if (scope == null) return _build(context, widget.childId);
    return BlocBuilder<ParentChildScopeCubit, ParentChildScopeState>(
      bloc: scope,
      buildWhen: (a, b) => _resolve(a) != _resolve(b),
      builder: (context, state) => _build(context, _resolve(state)),
    );
  }
}
