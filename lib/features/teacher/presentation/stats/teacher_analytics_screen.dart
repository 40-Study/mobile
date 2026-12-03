import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/stats_api.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/stats/teacher_quiz_stats_screen.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_ui.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';
import 'package:study/ui/components/components.dart';

/// Thống kê (bản gọn /teacher/analytics): 3 tab Buổi live · Bài kiểm tra · Video.
class TeacherAnalyticsScreen extends StatefulWidget {
  const TeacherAnalyticsScreen({super.key, this.api, this.organizationId});
  final TeacherApi? api;

  /// Giữ cho drawer truyền vào; các API thống kê hiện không lọc theo tổ chức.
  final String? organizationId;
  @override
  State<TeacherAnalyticsScreen> createState() => _TeacherAnalyticsScreenState();
}

class _TeacherAnalyticsScreenState extends State<TeacherAnalyticsScreen> {
  late final TeacherApi _api = widget.api ?? TeacherApi();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.teacherStatsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.teacherStatsTabLive),
              Tab(text: l10n.teacherStatsTabQuiz),
              Tab(text: l10n.teacherStatsTabVideo),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _LiveTab(api: _api),
            _QuizTab(api: _api),
            _VideoTab(api: _api),
          ],
        ),
      ),
    );
  }
}

String _fmt(num v, {int digits = 0}) => NumberFormat.decimalPatternDigits(
  locale: 'vi',
  decimalDigits: digits,
).format(v);

String _clock(int secs) =>
    '${secs ~/ 60}:${(secs % 60).toString().padLeft(2, '0')}';

/// Ô chọn đối tượng; mở sheet danh sách.
class _Picker extends StatelessWidget {
  const _Picker({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final String label;
  final List<TeacherStatsOption> options;
  final String? selected;
  final ValueChanged<String> onChanged;

  Future<void> _pick(BuildContext context) async {
    final id = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            children: [
              for (final o in options)
                ListTile(
                  title: Text(
                    o.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: o.id == selected
                      ? Icon(
                          Icons.check_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.pop(context, o.id),
                ),
            ],
          ),
        ),
      ),
    );
    if (id != null) onChanged(id);
  }

  @override
  Widget build(BuildContext context) {
    final title = options
        .where((o) => o.id == selected)
        .map((o) => o.title)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        0,
      ),
      child: InkWell(
        borderRadius: AppRadius.borderMd,
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          child: Text(
            title ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

Widget _empty(IconData icon, String title) => Padding(
  padding: const EdgeInsets.only(top: AppSpacing.xxl),
  child: AppStateView(icon: icon, title: title),
);

Widget _stats(List<(String, String)> items) => Padding(
  padding: const EdgeInsets.fromLTRB(
    AppSpacing.lg,
    AppSpacing.lg,
    AppSpacing.lg,
    0,
  ),
  child: TeacherInlineStats(items: items),
);

// ---------- Buổi live ----------
class _LiveTab extends StatefulWidget {
  const _LiveTab({required this.api});
  final TeacherApi api;
  @override
  State<_LiveTab> createState() => _LiveTabState();
}

class _LiveTabState extends State<_LiveTab> with AutomaticKeepAliveClientMixin {
  String? _id;
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return TeacherAsyncView<List<TeacherStatsOption>>(
      load: () => teacherStatsLiveSessions(widget.api),
      builder: (context, options) {
        if (options.isEmpty) {
          return _empty(Icons.videocam_off_outlined, l10n.teacherStatsNoLive);
        }
        final id = _id ?? options.first.id;
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            _Picker(
              label: l10n.teacherStatsTabLive,
              options: options,
              selected: id,
              onChanged: (v) => setState(() => _id = v),
            ),
            TeacherAsyncView<TeacherLiveStats>(
              key: ValueKey('live/$id'),
              loading: const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              load: () => teacherLiveStats(widget.api, id),
              builder: (context, s) => s.isEmpty
                  ? _empty(Icons.insert_chart_outlined, l10n.teacherStatsEmpty)
                  : _stats([
                      (_fmt(s.totalJoined), l10n.teacherStatsJoined),
                      (_fmt(s.peakViewers), l10n.teacherStatsPeak),
                      (
                        _fmt((s.avgWatchSecs / 60).round()),
                        l10n.teacherStatsAvgMinutes,
                      ),
                      (_fmt(s.totalMessages), l10n.teacherStatsMessages),
                    ]),
            ),
          ],
        );
      },
    );
  }
}

// ---------- Bài kiểm tra ----------
class _QuizTab extends StatefulWidget {
  const _QuizTab({required this.api});
  final TeacherApi api;
  @override
  State<_QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<_QuizTab> with AutomaticKeepAliveClientMixin {
  String? _id;
  @override
  bool get wantKeepAlive => true;

  void _openAll(TeacherStatsOption quiz) => teacherPush<void>(
    context,
    TeacherQuizStatsScreen(api: widget.api, quizId: quiz.id, title: quiz.title),
  );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return TeacherAsyncView<List<TeacherStatsOption>>(
      load: () => teacherStatsQuizzes(widget.api),
      builder: (context, options) {
        if (options.isEmpty) {
          return _empty(Icons.quiz_outlined, l10n.teacherStatsNoQuiz);
        }
        final quiz = options.firstWhere(
          (o) => o.id == _id,
          orElse: () => options.first,
        );
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            _Picker(
              label: l10n.teacherStatsTabQuiz,
              options: options,
              selected: quiz.id,
              onChanged: (v) => setState(() => _id = v),
            ),
            TeacherAsyncView<TeacherQuizStats>(
              key: ValueKey('quiz/${quiz.id}'),
              loading: const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              load: () => teacherQuizStats(widget.api, quiz.id),
              builder: (context, s) {
                if (s.totalAttempts == 0) {
                  return _empty(
                    Icons.insert_chart_outlined,
                    l10n.teacherStatsEmpty,
                  );
                }
                final wrong = s.mostWrong.take(3).toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _stats([
                      (_fmt(s.totalAttempts), l10n.teacherStatsAttempts),
                      (
                        s.maxScore == null
                            ? _fmt(s.averageScore, digits: 1)
                            : '${_fmt(s.averageScore, digits: 1)}/${_fmt(s.maxScore!, digits: s.maxScore! % 1 == 0 ? 0 : 1)}',
                        l10n.teacherStatsAvgScore,
                      ),
                      ('${_fmt(s.passRate.round())}%', l10n.teacherStatsPassed),
                    ]),
                    TeacherSection(
                      title: l10n.teacherStatsMostWrong,
                      actionLabel: s.questions.isEmpty
                          ? null
                          : l10n.teacherStatsAllQuestions,
                      onAction: () => _openAll(quiz),
                      children: [
                        if (wrong.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: Text(l10n.teacherStatsNoMistakes),
                          ),
                        for (final q in wrong)
                          AppListRow(
                            key: Key('teacher_stats_question_${q.index}'),
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            title: [
                              l10n.teacherStatsQuestionN(q.index),
                              q.content,
                            ].join(' · '),
                            subtitle: l10n.teacherStatsWrongPct(
                              (q.wrongRate * 100).round().toString(),
                            ),
                            onTap: () => _openAll(quiz),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

// ---------- Video ----------
class _VideoTab extends StatefulWidget {
  const _VideoTab({required this.api});
  final TeacherApi api;
  @override
  State<_VideoTab> createState() => _VideoTabState();
}

class _VideoTabState extends State<_VideoTab>
    with AutomaticKeepAliveClientMixin {
  String? _courseId;
  String? _lessonId;
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    return TeacherAsyncView<List<TeacherStatsOption>>(
      load: () => teacherStatsCourses(widget.api),
      builder: (context, courses) {
        if (courses.isEmpty) {
          return _empty(Icons.school_outlined, l10n.teacherStatsNoCourse);
        }
        final courseId = _courseId ?? courses.first.id;
        return ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
          children: [
            _Picker(
              label: l10n.teacherStatsPickCourse,
              options: courses,
              selected: courseId,
              // Đổi khoá → bỏ bài đang chọn
              onChanged: (v) => setState(() {
                _courseId = v;
                _lessonId = null;
              }),
            ),
            TeacherAsyncView<List<TeacherStatsOption>>(
              key: ValueKey('lessons/$courseId'),
              loading: const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              load: () => teacherStatsLessons(widget.api, courseId),
              builder: (context, lessons) {
                if (lessons.isEmpty) {
                  return _empty(
                    Icons.video_library_outlined,
                    l10n.teacherStatsNoLesson,
                  );
                }
                final lessonId = lessons.any((l) => l.id == _lessonId)
                    ? _lessonId!
                    : lessons.first.id;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Picker(
                      label: l10n.teacherStatsPickLesson,
                      options: lessons,
                      selected: lessonId,
                      onChanged: (v) => setState(() => _lessonId = v),
                    ),
                    TeacherAsyncView<TeacherRewindHeatmap>(
                      key: ValueKey('heat/$courseId/$lessonId'),
                      loading: const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      load: () =>
                          teacherRewindHeatmap(widget.api, courseId, lessonId),
                      builder: (context, h) => _Heatmap(heatmap: h),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.heatmap});
  final TeacherRewindHeatmap heatmap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final hot = heatmap.hottest;
    if (hot == null) {
      return _empty(Icons.insert_chart_outlined, l10n.teacherStatsEmpty);
    }
    final max = heatmap.maxCount;
    final total = heatmap.buckets.fold<int>(0, (s, b) => s + b.count);
    final warn = teacherToneColor(context, TeacherTone.warning);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stats([(_fmt(total), l10n.teacherStatsRewinds)]),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.teacherStatsRewindTitle,
                style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Biểu đồ cột mảnh; đoạn nóng nhất tô màu cảnh báo
              Semantics(
                label: [
                  l10n.teacherStatsRewindTop,
                  '${_clock(hot.from)} – ${_clock(hot.to)}',
                ].join(': '),
                child: SizedBox(
                  height: 60,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final b in heatmap.buckets)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: .5),
                            child: FractionallySizedBox(
                              alignment: Alignment.bottomCenter,
                              heightFactor: (b.count / max).clamp(.04, 1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: identical(b, hot)
                                      ? warn
                                      : cs.primary.withValues(alpha: .55),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0:00', style: tt.labelSmall),
                  Text(_clock(heatmap.durationSeconds), style: tt.labelSmall),
                ],
              ),
            ],
          ),
        ),
        TeacherSection(
          children: [
            AppListRow(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              title: '${_clock(hot.from)} – ${_clock(hot.to)}',
              subtitle: l10n.teacherStatsRewindTop,
              trailing: TeacherStatus(
                l10n.teacherStatsRewindHint,
                tone: TeacherTone.warning,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
