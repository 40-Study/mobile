import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:study/di/di_container.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_cubit.dart';
import 'package:study/features/parent/bloc/parent_link/parent_link_state.dart';
import 'package:study/features/parent/data/parent_home_api_client.dart';
import 'package:study/features/parent/presentation/children/parent_link_messages.dart';
import 'package:study/features/parent/repository/parent_link_repository.dart';
import 'package:study/features/parent/repository/parent_link_repository_impl.dart';
import 'package:study/features/student/data/family_link_errors.dart';
import 'package:study/features/student/data/models/family_link_model.dart';
import 'package:study/features/student/presentation/family/family_link_failure_message.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Liên kết con bằng email học sinh + danh sách yêu cầu đã gửi.
class AddChildScreen extends StatelessWidget {
  const AddChildScreen({super.key, this.repository});

  /// Inject cho test; mặc định build từ [ParentHomeApiClient] trong DI.
  final ParentLinkRepository? repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ParentLinkCubit(
        repository ??
            ParentLinkRepositoryImpl(
              apiClient: diContainer.isRegistered<ParentHomeApiClient>()
                  ? diContainer<ParentHomeApiClient>()
                  : null,
            ),
      )..loadSentRequests(),
      child: const _AddChildView(),
    );
  }
}

class _AddChildView extends StatelessWidget {
  const _AddChildView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<ParentLinkCubit, ParentLinkState>(
      listenWhen: (prev, curr) =>
          curr.notice != null && prev.notice != curr.notice,
      listener: (context, state) {
        final notice = state.notice!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.parentLinkNoticeMessage(notice),
              ),
              backgroundColor: notice.isError ? null : Colors.green,
            ),
          );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.parentLinkChild),
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () => context.read<ParentLinkCubit>().loadSentRequests(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: const [
                _LinkChildForm(),
                AppSpacing.vGap24,
                _SentRequestsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkChildForm extends StatefulWidget {
  const _LinkChildForm();

  @override
  State<_LinkChildForm> createState() => _LinkChildFormState();
}

class _LinkChildFormState extends State<_LinkChildForm> {
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _relationship = kFamilyLinkRelationships.first;

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ParentLinkCubit>().submit(
      studentEmail: _emailController.text,
      relationship: _relationship,
      message: _messageController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ParentLinkCubit, ParentLinkState>(
      // Clear form sau khi server nhận yêu cầu
      listenWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus &&
          curr.submitStatus == ParentLinkSubmitStatus.success,
      listener: (context, state) {
        _emailController.clear();
        _messageController.clear();
      },
      buildWhen: (prev, curr) =>
          prev.submitStatus != curr.submitStatus ||
          prev.submitValidationError != curr.submitValidationError ||
          prev.submitFailure != curr.submitFailure ||
          prev.isBusy != curr.isBusy,
      builder: (context, state) {
        final submitError = l10n.parentLinkSubmitErrorMessage(state);
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.parentLinkSendTitle,
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              AppSpacing.vGap8,
              Text(
                l10n.parentLinkFormDescription,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              AppSpacing.vGap24,
              TextFormField(
                key: const Key('link_child_email'),
                controller: _emailController,
                enabled: !state.isSubmitting,
                decoration: InputDecoration(
                  labelText: l10n.parentLinkEmailLabel,
                  hintText: l10n.parentLinkEmailHint,
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
                ),
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.parentLinkEmailRequired;
                  }
                  if (!isValidFamilyLinkEmail(value)) {
                    return l10n.parentLinkEmailInvalid;
                  }
                  return null;
                },
              ),
              AppSpacing.vGap16,
              DropdownButtonFormField<String>(
                key: const Key('link_child_relationship'),
                initialValue: _relationship,
                decoration: InputDecoration(
                  labelText: l10n.parentLinkRelationshipLabel,
                  prefixIcon: const Icon(Icons.people_outline),
                  border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
                ),
                items: kFamilyLinkRelationships
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(familyLinkRelationshipText(l10n, r)),
                      ),
                    )
                    .toList(),
                onChanged: state.isSubmitting
                    ? null
                    : (value) {
                        if (value != null)
                          setState(() => _relationship = value);
                      },
              ),
              AppSpacing.vGap16,
              TextFormField(
                key: const Key('link_child_message'),
                controller: _messageController,
                enabled: !state.isSubmitting,
                decoration: InputDecoration(
                  labelText: l10n.parentLinkMessageLabel,
                  prefixIcon: const Icon(Icons.message_outlined),
                  border: OutlineInputBorder(borderRadius: AppRadius.borderMd),
                ),
                maxLines: 2,
                maxLength: kFamilyLinkMessageMaxLength,
                validator: (value) =>
                    (value?.trim().length ?? 0) > kFamilyLinkMessageMaxLength
                    ? l10n.parentLinkMessageTooLong(kFamilyLinkMessageMaxLength)
                    : null,
              ),
              if (submitError != null) ...[
                AppSpacing.vGap8,
                Text(
                  submitError,
                  key: const Key('link_child_error'),
                  style: tt.bodyMedium?.copyWith(color: cs.error),
                ),
              ],
              AppSpacing.vGap16,
              FilledButton(
                key: const Key('link_child_submit'),
                // Khóa nút khi đang gửi/hủy để chống bấm lặp
                onPressed: state.isBusy ? null : _submit,
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.parentLinkSendTitle),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SentRequestsSection extends StatelessWidget {
  const _SentRequestsSection();

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<ParentLinkCubit, ParentLinkState>(
      buildWhen: (prev, curr) =>
          prev.status != curr.status ||
          prev.sentRequests != curr.sentRequests ||
          prev.loadFailure != curr.loadFailure ||
          prev.cancellingRequestId != curr.cancellingRequestId ||
          prev.isBusy != curr.isBusy,
      builder: (context, state) {
        Widget errorRow({Key? key}) => Row(
          key: key,
          children: [
            Expanded(
              child: Text(
                l10n.parentLinkLoadErrorMessage(state.loadFailure),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: state.isBusy
                  ? null
                  : () => context.read<ParentLinkCubit>().loadSentRequests(),
              child: Text(l10n.tryAgainButton),
            ),
          ],
        );

        final body = switch (state.status) {
          ParentLinkStatus.initial || ParentLinkStatus.loading => const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
          ParentLinkStatus.failure => errorRow(),
          ParentLinkStatus.success when state.sentRequests.isEmpty => Text(
            l10n.parentLinkNoSentRequests,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          ParentLinkStatus.success => Column(
            children: state.sentRequests
                .map(
                  (r) => _SentRequestTile(
                    request: r,
                    isBusy: state.isBusy,
                    isCancelling: state.cancellingRequestId == r.id,
                  ),
                )
                .toList(),
          ),
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.parentLinkSentRequestsTitle,
              style: tt.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            AppSpacing.vGap8,
            // Reload lỗi khi đã có list cũ → báo list có thể đã cũ
            if (state.status == ParentLinkStatus.success &&
                state.hasLoadError) ...[
              errorRow(key: const Key('sent_requests_reload_error')),
              AppSpacing.vGap8,
            ],
            body,
          ],
        );
      },
    );
  }
}

class _SentRequestTile extends StatelessWidget {
  const _SentRequestTile({
    required this.request,
    required this.isBusy,
    required this.isCancelling,
  });

  final ParentLinkRequestModel request;
  final bool isBusy;
  final bool isCancelling;

  static String _formatDay(String? iso) {
    final parsed = iso == null ? null : DateTime.tryParse(iso);
    return parsed == null
        ? ''
        : DateFormat('dd/MM/yyyy').format(parsed.toLocal());
  }

  String _statusText(AppLocalizations l10n) {
    final base = switch (request.status) {
      'pending' => l10n.parentLinkStatusPending,
      'accepted' => l10n.parentLinkStatusAccepted,
      'rejected' => l10n.parentLinkStatusRejected,
      'cancelled' => l10n.parentLinkStatusCancelled,
      _ => request.status,
    };
    final day = _formatDay(request.respondedAt);
    return request.status != 'pending' && day.isNotEmpty
        ? l10n.parentLinkStatusWithDate(base, day)
        : base;
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    // Pending chỉ hiện email đã nhập, không lộ tên học sinh (đúng rule web)
    final student = request.status == 'pending' ? null : request.student;
    final who = student != null
        ? (student.fullName?.isNotEmpty == true
              ? student.fullName!
              : student.username)
        : request.studentEmail;
    final sentDay = _formatDay(request.createdAt);
    final subtitle = [
      if (student != null) request.studentEmail,
      if (sentDay.isNotEmpty) l10n.parentLinkSentOn(sentDay),
    ].join(' · ');

    final statusColor = switch (request.status) {
      'pending' => Colors.amber.shade800,
      'accepted' => Colors.green.shade700,
      'rejected' => cs.error,
      _ => cs.onSurfaceVariant,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              who,
              style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            AppSpacing.vGap8,
            Row(
              children: [
                Expanded(
                  child: Text(
                    _statusText(l10n),
                    style: tt.bodySmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (request.status == 'pending')
                  isCancelling
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: isBusy
                              ? null
                              : () => _confirmCancel(context),
                          child: Text(l10n.parentLinkCancelRequest),
                        ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.parentLinkCancelRequestTitle),
        content: Text(
          l10n.parentLinkCancelRequestContent(request.studentEmail),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.parentNo),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.parentLinkCancelRequest),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<ParentLinkCubit>().cancelRequest(request.id);
  }
}
