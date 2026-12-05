import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:study/features/student/data/ai/code_hint_repository.dart';
import 'package:study/features/student/data/submissions/code_languages.dart';
import 'package:study/features/student/data/submissions/code_submission_locator.dart';
import 'package:study/features/student/data/submissions/code_submission_models.dart';
import 'package:study/features/student/data/submissions/code_submission_repository.dart';
import 'package:study/features/student/presentation/code_editor/cubit/code_editor_cubit.dart';
import 'package:study/features/student/presentation/code_editor/open_code_editor.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_countdown.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_hint_sheet.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_text.dart';
import 'package:study/features/student/presentation/code_editor/widgets/code_widgets.dart';
import 'package:study/features/student/presentation/code_editor/widgets/run_output_panel.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';
import 'package:study/widgets/code_web_recommendation.dart';

/// Editor làm bài code dùng chung: bài tập lớp, bài học, cuộc thi.
class CodeEditorScreen extends StatefulWidget {
  const CodeEditorScreen({
    super.key,
    required this.target,
    required this.title,
    this.problem,
    this.repository,
    this.dueAt,
    this.deadline,
    this.initialSubmission,
    this.hintRepository,
  });

  final CodeTarget target;
  final String title;

  /// Null với bài học (tải từ server).
  final CodeProblem? problem;
  final CodeSubmissionRepository? repository;

  /// Hạn nộp bài tập lớp (hiện "Hạn HH:mm").
  final DateTime? dueAt;

  /// Cuộc thi: hạn làm bài đã quy về giờ máy (đếm ngược).
  final DateTime? deadline;

  /// Mở sẵn code của một lần nộp (từ lịch sử).
  final CodeJudgeResult? initialSubmission;

  /// Gợi ý AI; null → lấy từ container khi bấm lần đầu.
  final CodeHintRepository? hintRepository;

  @override
  State<CodeEditorScreen> createState() => _CodeEditorScreenState();
}

class _CodeEditorScreenState extends State<CodeEditorScreen> {
  late final CodeSubmissionRepository _repo =
      widget.repository ?? codeSubmissionRepository();
  late final CodeEditorCubit _cubit = CodeEditorCubit(
    _repo,
    target: widget.target,
    problem: widget.problem,
  );
  final _code = TextEditingController();
  final _customInput = TextEditingController();
  final _focus = FocusNode();
  Timer? _saveTimer;
  bool _applying = false;

  // User đã gõ / chọn mở code khác → mới lưu nháp khi rời màn
  bool _edited = false;
  int _tab = 0;
  int _fontSize = 1;
  RunPanelMode? _panel;
  bool _panelExpanded = true;
  double _panelHeight = 220;

  static const _wideMin = 720.0;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onCodeChanged);
    _focus.addListener(() => setState(() {}));
    _cubit.load().then((_) {
      final sub = widget.initialSubmission;
      if (mounted && sub != null) _openSubmission(sub);
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    // Lưu nốt nháp khi rời màn (chỉ khi có sửa, tránh ghi đè nháp cũ)
    if (_edited && _cubit.state.status == CodeEditorStatus.ready) {
      unawaited(_cubit.saveDraft(_code.text));
    }
    _cubit.close();
    _code.dispose();
    _customInput.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onCodeChanged() {
    if (_applying) return;
    _edited = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) _cubit.saveDraft(_code.text);
    });
  }

  bool get _dirty {
    final s = _cubit.state;
    final text = _code.text;
    if (s.status != CodeEditorStatus.ready || text.trim().isEmpty) {
      return false;
    }
    return text != s.submittedCode && text != s.problem?.starterCode;
  }

  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context)!;
    final leave = await showCodeConfirmSheet(
      context,
      icon: Icons.info_outline_rounded,
      title: l10n.studentCodeLeaveTitle,
      message: l10n.studentCodeLeaveMessage,
      cancelLabel: l10n.studentCodeLeaveStay,
      confirmLabel: l10n.studentCodeLeaveExit,
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  Future<void> _onSubmitted(CodeEditorState state) async {
    final result = state.submitted;
    if (result == null) return;
    setState(() {});
    final picked = await openSubmissionResult(
      context,
      result: result,
      repository: _repo,
      assignmentId: switch (widget.target) {
        AssignmentCodeTarget(:final assignmentId) => assignmentId,
        _ => null,
      },
    );
    if (picked != null && mounted) await _openSubmission(picked);
  }

  /// Nạp code một lần nộp cũ: hỏi trước khi thay code đang làm; ngôn ngữ
  /// không còn trong đề thì báo và không mở.
  Future<void> _openSubmission(CodeJudgeResult r) async {
    final code = r.code;
    final state = _cubit.state;
    if (code == null || state.status != CodeEditorStatus.ready) return;
    final l10n = AppLocalizations.of(context)!;
    final label = codeLanguageLabel(r.language);
    final language = state.problem!.languages
        .where((l) => codeLanguageLabel(l) == label)
        .firstOrNull;
    if (language == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.studentCodeLanguageUnavailable(label))),
        );
      return;
    }
    // Listener có thể chưa nạp nháp vào controller ngay sau load
    final current = state.codeVersion != _lastVersion ? state.code : _code.text;
    final unsaved =
        current.trim().isNotEmpty &&
        current != code &&
        current != state.problem!.starterCode &&
        current != state.submittedCode;
    if (unsaved) {
      final ok = await showCodeConfirmSheet(
        context,
        icon: Icons.swap_horiz_rounded,
        title: l10n.studentCodeReplaceTitle,
        message: l10n.studentCodeReplaceMessage,
        cancelLabel: l10n.studentCodeLeaveStay,
        confirmLabel: l10n.studentCodeReplaceConfirm,
      );
      if (!ok || !mounted) return;
    }
    _cubit.replaceCode(code, language);
    _edited = true;
    await _cubit.saveDraft(code);
  }

  Future<void> _openHistory() async {
    final problem = _cubit.state.problem;
    final picked = await openSubmissionHistory(
      context,
      target: widget.target,
      exerciseTitle: widget.target is LessonCodeTarget ? widget.title : null,
      passPercentage: problem?.passPercentage,
      repository: _repo,
    );
    if (picked != null && mounted) await _openSubmission(picked);
  }

  void _run() {
    setState(() {
      _panel = RunPanelMode.samples;
      _panelExpanded = true;
    });
    _cubit.runSamples(_code.text);
  }

  /// Request gợi ý theo nơi làm bài, chụp code lúc bấm; null → không có
  /// gợi ý (cuộc thi, bài học không rõ id nội dung).
  CodeHintRequest? _hintRequest(CodeEditorState state) {
    final (String? assignmentId, String? contentId) = switch (widget.target) {
      AssignmentCodeTarget(:final assignmentId) => (assignmentId, null),
      LessonCodeTarget(:final contentId?) => (null, contentId),
      _ => (null, null),
    };
    if (assignmentId == null && contentId == null) return null;
    return CodeHintRequest(
      assignmentId: assignmentId,
      lessonContentId: contentId,
      language: state.language,
      sourceCode: _code.text,
      lastSubmissionId: state.submitted?.id ?? state.lastResult?.id,
      hintLevel: 1,
    );
  }

  void _openHint() {
    final request = _hintRequest(_cubit.state);
    if (request == null) return;
    _focus.unfocus();
    showCodeHintSheet(
      context,
      repository: widget.hintRepository ?? codeHintRepository(),
      request: request,
    );
  }

  void _toggleCustom() => setState(() {
    _panel = _panel == RunPanelMode.custom ? null : RunPanelMode.custom;
    _panelExpanded = true;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<CodeEditorCubit, CodeEditorState>(
        // Mỗi lần nộp reset lỗi về null → lỗi giống lần trước vẫn báo lại
        listenWhen: (a, b) =>
            a.submitFailure == null && b.submitFailure != null,
        listener: (context, state) => ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.codeError(state.submitFailure!))),
          ),
        child: BlocConsumer<CodeEditorCubit, CodeEditorState>(
          listenWhen: (a, b) =>
              a.codeVersion != b.codeVersion || a.submitSeq != b.submitSeq,
          listener: (context, state) {
            if (state.codeVersion != _lastVersion) {
              _lastVersion = state.codeVersion;
              _applying = true;
              _code.text = state.code;
              _applying = false;
            }
            if (state.submitSeq != _lastSubmitSeq) {
              _lastSubmitSeq = state.submitSeq;
              _onSubmitted(state);
            }
          },
          builder: (context, state) => PopScope(
            // Luôn chặn khi đã nạp xong, rồi so nội dung editor lúc bấm back
            canPop: state.status != CodeEditorStatus.ready,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (_dirty) {
                _confirmLeave();
              } else {
                Navigator.of(context).pop();
              }
            },
            child: Scaffold(
              backgroundColor: context.surfaceBg,
              appBar: AppBar(
                title: Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  if (widget.deadline != null)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.sm),
                      child: Center(
                        child: CodeCountdown(deadline: widget.deadline!),
                      ),
                    )
                  else if (widget.dueAt != null)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: Center(
                        child: Text(
                          l10n.studentCodeDueAt(formatCodeClock(widget.dueAt!)),
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                  // Cuộc thi không có lịch sử nộp
                  if (widget.target
                      case AssignmentCodeTarget() || LessonCodeTarget())
                    IconButton(
                      key: const Key('code_open_history'),
                      tooltip: l10n.studentCodeHistoryTitle,
                      onPressed: _openHistory,
                      icon: const Icon(Icons.history_rounded),
                    ),
                ],
              ),
              body: SafeArea(top: false, child: _body(context, state)),
            ),
          ),
        ),
      ),
    );
  }

  int _lastVersion = 0;
  int _lastSubmitSeq = 0;

  Widget _body(BuildContext context, CodeEditorState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.status) {
      case CodeEditorStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case CodeEditorStatus.failure:
        return AppStateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.studentCodeLoadFailed,
          message: l10n.codeError(state.loadFailure!),
          actionLabel: l10n.tryAgainButton,
          onAction: _cubit.load,
          isError: true,
        );
      case CodeEditorStatus.ready:
        break;
    }
    final problem = state.problem!;
    if (problem.languages.isEmpty) {
      return AppStateView(
        icon: Icons.code_off_rounded,
        title: l10n.studentCodeNoLanguage,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _wideMin;
        final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
        // Màn thấp (ngang + bàn phím): bỏ panel để còn chỗ gõ
        final roomy = constraints.maxHeight > 360 || !keyboard;
        final showCode = wide || _tab == 1;
        final maxPanel = (constraints.maxHeight * 0.45).clamp(80.0, 420.0);
        final panelHeight = _panelHeight.clamp(80.0, maxPanel);

        final hasHint = _hintRequest(state) != null;
        final codePane = _CodePane(
          controller: _code,
          focusNode: _focus,
          fontSize: _fontSize,
          language: state.language,
          languages: problem.languages,
          savedAt: state.savedAt,
          errorLine: compileErrorLine(
            state.runOutputs
                .where((o) => o.verdict == CodeVerdict.compilationError)
                .firstOrNull
                ?.error,
          ),
          onLanguage: _cubit.selectLanguage,
          onFontSize: () => setState(() => _fontSize = (_fontSize + 1) % 3),
          // Đáy đã có nút Gợi ý → input riêng lên thanh công cụ của code
          showCustom: hasHint,
          customSelected: _panel == RunPanelMode.custom,
          onCustom: state.busy ? null : _toggleCustom,
        );
        final problemPane = _ProblemPane(
          problem: problem,
          lastResult: state.lastResult,
          onLastResult: state.lastResult == null
              ? null
              : () => openSubmissionResult(
                  context,
                  result: state.lastResult!,
                  repository: _repo,
                ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!keyboard && constraints.maxHeight >= 360)
              const CodeWebRecommendation(),
            if (!wide)
              _Tabs(index: _tab, onChanged: (i) => setState(() => _tab = i)),
            Expanded(
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 2, child: problemPane),
                        const VerticalDivider(width: 1),
                        Expanded(flex: 3, child: codePane),
                      ],
                    )
                  : (showCode ? codePane : problemPane),
            ),
            if (showCode && _panel != null && roomy)
              RunOutputPanel(
                mode: _panel!,
                expanded: _panelExpanded,
                height: panelHeight,
                running: state.running,
                outputs: state.runOutputs,
                customOutput: state.customOutput,
                failure: state.runFailure,
                customInput: _customInput,
                onToggle: () =>
                    setState(() => _panelExpanded = !_panelExpanded),
                onClose: () => setState(() => _panel = null),
                onResize: (dy) => setState(
                  () => _panelHeight = (panelHeight + dy).clamp(80.0, maxPanel),
                ),
                onRunCustom: () =>
                    _cubit.runCustom(_code.text, _customInput.text),
              ),
            if (showCode && _focus.hasFocus)
              CodeQuickKeysBar(onKey: (k) => insertCodeKey(_code, k)),
            if (!showCode)
              _Footer(
                children: [
                  Expanded(
                    child: AppButton(
                      key: const Key('code_go_to_editor'),
                      label: l10n.studentCodeStartWork,
                      icon: Icons.code_rounded,
                      onPressed: () => setState(() => _tab = 1),
                    ),
                  ),
                ],
              )
            else if (!keyboard || roomy)
              _Footer(
                children: [
                  if (hasHint) ...[
                    _HintButton(
                      label: l10n.studentCodeHintButton,
                      onPressed: _openHint,
                    ),
                    AppSpacing.hGap8,
                  ] else ...[
                    // Cuộc thi: không có gợi ý, giữ nút input riêng ở đáy
                    IconButton(
                      key: const Key('code_custom_toggle'),
                      tooltip: l10n.studentCodeCustomInput,
                      isSelected: _panel == RunPanelMode.custom,
                      onPressed: state.busy ? null : _toggleCustom,
                      icon: const Icon(Icons.keyboard_alt_outlined),
                    ),
                    AppSpacing.hGap8,
                  ],
                  Expanded(
                    child: AppButton(
                      key: const Key('code_run'),
                      label: state.running
                          ? l10n.studentCodeRunning
                          : l10n.studentCodeRunSamples,
                      variant: AppButtonVariant.secondary,
                      loading: state.running,
                      onPressed: state.busy ? null : _run,
                    ),
                  ),
                  AppSpacing.hGap8,
                  Expanded(
                    child: AppButton(
                      key: const Key('code_submit'),
                      label: l10n.studentCodeSubmit,
                      loading: state.submitting,
                      onPressed: state.busy
                          ? null
                          : () => _cubit.submit(_code.text),
                    ),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final labels = [l10n.studentCodeTabProblem, l10n.studentCodeTabCode];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: InkWell(
                  key: Key('code_tab_$i'),
                  onTap: () => onChanged(i),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: i == index ? cs.primary : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: tt.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: i == index ? cs.primary : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(children: children),
      ),
    );
  }
}

/// Nút Gợi ý gọn ở đáy editor, cùng dáng nút phụ (viền 2, chữ màu chính)
/// nhưng không giãn để hai nút Chạy thử / Nộp bài còn đủ chỗ.
class _HintButton extends StatelessWidget {
  const _HintButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      // Thẳng hàng với AppButton (chừa lip phía dưới)
      padding: const EdgeInsets.only(bottom: AppButton.lip),
      child: OutlinedButton.icon(
        key: const Key('code_hint'),
        onPressed: onPressed,
        icon: const Icon(Icons.bolt_rounded, size: 20),
        label: Text(label, maxLines: 1),
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          backgroundColor: cs.surfaceContainerLowest,
          minimumSize: const Size(48, AppButton.height),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          side: BorderSide(color: cs.outline, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _CodePane extends StatelessWidget {
  const _CodePane({
    required this.controller,
    required this.focusNode,
    required this.fontSize,
    required this.language,
    required this.languages,
    required this.savedAt,
    required this.errorLine,
    required this.onLanguage,
    required this.onFontSize,
    this.showCustom = false,
    this.customSelected = false,
    this.onCustom,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int fontSize;
  final String language;
  final List<String> languages;
  final DateTime? savedAt;
  final int? errorLine;
  final ValueChanged<String> onLanguage;
  final VoidCallback onFontSize;
  final bool showCustom;
  final bool customSelected;
  final VoidCallback? onCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = codeEditorColors(context);
    final tt = Theme.of(context).textTheme;
    return ColoredBox(
      color: colors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs),
            child: Row(
              children: [
                PopupMenuButton<String>(
                  key: const Key('code_language'),
                  tooltip: l10n.studentCodeLanguage,
                  initialValue: language,
                  onSelected: onLanguage,
                  itemBuilder: (_) => [
                    for (final l in languages)
                      PopupMenuItem(
                        value: l,
                        child: Text(codeLanguageLabel(l)),
                      ),
                  ],
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            codeLanguageLabel(language),
                            style: tt.labelLarge?.copyWith(
                              color: colors.fg,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Icon(Icons.expand_more_rounded, color: colors.fg),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                if (savedAt != null)
                  Flexible(
                    child: Text(
                      l10n.studentCodeAutoSaved(formatCodeClock(savedAt!)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tt.labelSmall?.copyWith(color: colors.muted),
                    ),
                  ),
                if (showCustom)
                  IconButton(
                    key: const Key('code_custom_toggle'),
                    tooltip: l10n.studentCodeCustomInput,
                    isSelected: customSelected,
                    onPressed: onCustom,
                    icon: Icon(
                      Icons.keyboard_alt_outlined,
                      color: customSelected ? colors.cursor : colors.muted,
                    ),
                  ),
                IconButton(
                  key: const Key('code_font_size'),
                  tooltip: l10n.studentCodeFontSize,
                  onPressed: onFontSize,
                  icon: Icon(Icons.format_size_rounded, color: colors.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: CodeEditorField(
              controller: controller,
              focusNode: focusNode,
              fontSize: fontSize,
              errorLine: errorLine,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProblemPane extends StatelessWidget {
  const _ProblemPane({
    required this.problem,
    this.lastResult,
    this.onLastResult,
  });

  final CodeProblem problem;
  final CodeJudgeResult? lastResult;
  final VoidCallback? onLastResult;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return ColoredBox(
      color: cs.surface,
      child: ListView(
        key: const Key('code_problem'),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            problem.title,
            style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          AppSpacing.vGap12,
          SelectableText(
            problem.description,
            style: tt.bodyMedium?.copyWith(height: 1.55),
          ),
          if (problem.samples.isNotEmpty) ...[
            AppSpacing.vGap16,
            Semantics(
              header: true,
              child: Text(
                l10n.studentCodeExamples,
                style: tt.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            for (final s in problem.samples) ...[
              AppSpacing.vGap8,
              CodeLabel(l10n.studentCodeInput),
              CodeMonoBlock(s.input),
              CodeLabel(l10n.studentCodeOutput),
              CodeMonoBlock(s.expected),
            ],
          ],
          if (problem.timeLimitSec > 0 && problem.memoryMb > 0) ...[
            AppSpacing.vGap8,
            Text(
              l10n.studentCodeLimits(problem.timeLimitSec, problem.memoryMb),
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
          if (onLastResult != null && lastResult != null) ...[
            AppSpacing.vGap8,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('code_last_result'),
                onPressed: onLastResult,
                child: Text(
                  '${l10n.studentCodeLastResult} · '
                  '${l10n.codeVerdict(lastResult!.verdict)}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
