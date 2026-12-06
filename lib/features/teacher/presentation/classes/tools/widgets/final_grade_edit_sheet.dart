import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:study/features/teacher/data/teacher_api.dart';
import 'package:study/features/teacher/presentation/classes/widgets/teacher_class_elements.dart';
import 'package:study/features/teacher/presentation/widgets/teacher_failure_text.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository.dart';
import 'package:study/features/teacher/repository/teacher_gradebook_repository_impl.dart';
import 'package:study/features/teacher/repository/teacher_repository_locator.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Điểm chữ BE nhận 1-5 ký tự (grade_write_service.go
/// validateFinalGradeOverride).
const teacherFinalLetterMax = 5;

/// Điểm chữ tự tính từ điểm TB thang 10, khớp calculateLetterGrade của BE.
String teacherFinalAutoLetter(num avg) => switch (avg.toDouble()) {
  >= 9.0 => 'A+',
  >= 8.5 => 'A',
  >= 8.0 => 'B+',
  >= 7.0 => 'B',
  >= 6.5 => 'C+',
  >= 5.5 => 'C',
  >= 5.0 => 'D+',
  >= 4.0 => 'D',
  _ => 'F',
};

/// GPA tự tính (avg/10*4, làm tròn 2 số), khớp calculateGPA của BE.
double teacherFinalAutoGpa(num avg) => (avg / 10 * 4 * 100).round() / 100;

/// GPA hiển thị tối đa 2 số lẻ theo locale (vd 3,7).
String teacherFinalGpaText(num value, [String? locale]) =>
    NumberFormat('#0.##', locale ?? 'vi').format(value);

/// Đọc GPA người dùng gõ, nhận cả dấu phẩy; null nếu không phải số.
double? teacherFinalParseGpa(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value == null || value.isNaN ? null : value;
}

/// Body PUT /classes/:classId/final-grades/:id chỉ gồm trường đã đổi so với
/// [row]: vắng = giữ, null = bỏ sửa tay (BE tính lại từ weighted_average),
/// có giá trị = sửa tay (dto/gradeDTO.go UpdateFinalGradeDTO).
Map<String, dynamic> teacherFinalOverrideBody(
  Map<String, dynamic> row, {
  required String letter,
  required String gpa,
  required String notes,
}) {
  final f = _FinalRow(row);
  final body = <String, dynamic>{};
  final l = letter.trim();
  if (l != f.letterText) {
    // Trống hoặc bằng điểm tự tính = quay về tự tính
    final manual = l.isNotEmpty && l != f.autoLetter;
    if (manual) {
      body['letter_grade'] = l;
    } else if (f.letterOverridden) {
      body['letter_grade'] = null;
    }
  }
  final g = gpa.trim();
  if (g != f.gpaText) {
    final value = teacherFinalParseGpa(g);
    final manual = g.isNotEmpty && value != f.autoGpa;
    if (manual) {
      body['gpa'] = value;
    } else if (f.gpaOverridden) {
      body['gpa'] = null;
    }
  }
  if (notes.trim() != f.notes) body['notes'] = notes.trim();
  return body;
}

/// Dữ liệu một dòng tổng kết đã chuẩn hoá cho sheet và danh sách.
class _FinalRow {
  _FinalRow(this.raw)
    : avg = num.tryParse('${raw['weighted_average']}'),
      letter = raw['letter_grade']?.toString(),
      gpa = num.tryParse('${raw['gpa']}'),
      letterOverridden = raw['letter_grade_overridden'] == true,
      gpaOverridden = raw['gpa_overridden'] == true,
      notes = '${raw['notes'] ?? ''}'.trim();

  final Map<String, dynamic> raw;
  final num? avg;
  final String? letter;
  final num? gpa;
  final bool letterOverridden;
  final bool gpaOverridden;
  final String notes;

  /// BE chỉ có điểm tự tính khi status passed/failed (applyFinalGradeOverride)
  bool get hasComputed =>
      raw['status'] == 'passed' || raw['status'] == 'failed';
  String? get autoLetter =>
      hasComputed && avg != null ? teacherFinalAutoLetter(avg!) : null;
  double? get autoGpa =>
      hasComputed && avg != null ? teacherFinalAutoGpa(avg!) : null;
  String get letterText => letter ?? '';
  String get gpaText => gpa == null ? '' : teacherFinalGpaText(gpa!);
}

/// Mở sheet sửa điểm chữ/GPA/ghi chú; true nếu đã lưu. [readOnly] khi đã chốt
/// (BE trả 409 GRADES_FINALIZED) hoặc không có quyền ghi.
Future<bool> showTeacherFinalGradeSheet(
  BuildContext context, {
  required TeacherApi api,
  required String classId,
  required Map<String, dynamic> row,
  required bool readOnly,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => TeacherFinalGradeSheet(
        api: api,
        classId: classId,
        row: row,
        readOnly: readOnly,
      ),
    ) ==
    true;

class TeacherFinalGradeSheet extends StatefulWidget {
  const TeacherFinalGradeSheet({
    super.key,
    required this.api,
    required this.classId,
    required this.row,
    required this.readOnly,
  });
  final TeacherApi api;
  final String classId;
  final Map<String, dynamic> row;
  final bool readOnly;
  @override
  State<TeacherFinalGradeSheet> createState() => _TeacherFinalGradeSheetState();
}

class _TeacherFinalGradeSheetState extends State<TeacherFinalGradeSheet> {
  late final _FinalRow _row = _FinalRow(widget.row);
  // Sheet chỉ một lệnh ghi → gọi repository trực tiếp, giữ _busy cục bộ
  late final TeacherGradebookRepository _repo = teacherRepo(
    widget.api,
    TeacherGradebookRepositoryImpl.new,
  );
  late final _letter = TextEditingController(text: _row.letterText);
  late final _gpa = TextEditingController(text: _row.gpaText);
  late final _notes = TextEditingController(text: _row.notes);
  bool _busy = false;
  String? _gpaError;
  String? _error;

  @override
  void dispose() {
    _letter.dispose();
    _gpa.dispose();
    _notes.dispose();
    super.dispose();
  }

  // Ô còn nguyên giá trị ban đầu thì theo cờ BE, đã sửa thì so với điểm tự tính
  bool get _letterManual {
    final text = _letter.text.trim();
    if (text == _row.letterText) return _row.letterOverridden;
    return text.isNotEmpty && text != _row.autoLetter;
  }

  bool get _gpaManual {
    final text = _gpa.text.trim();
    if (text == _row.gpaText) return _row.gpaOverridden;
    return text.isNotEmpty && teacherFinalParseGpa(text) != _row.autoGpa;
  }

  void _useComputed() => setState(() {
    _letter.text = _row.autoLetter ?? '';
    _gpa.text = _row.autoGpa == null ? '' : teacherFinalGpaText(_row.autoGpa!);
    _gpaError = null;
    _error = null;
  });

  Future<void> _save() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final gpaText = _gpa.text.trim();
    final gpa = teacherFinalParseGpa(gpaText);
    if (gpaText.isNotEmpty && (gpa == null || gpa < 0 || gpa > 4)) {
      setState(() => _gpaError = l10n.teacherFinalOverrideGpaInvalid);
      return;
    }
    final body = teacherFinalOverrideBody(
      widget.row,
      letter: _letter.text,
      gpa: gpaText,
      notes: _notes.text,
    );
    if (body.isEmpty) {
      Navigator.pop(context, false);
      return;
    }
    setState(() {
      _busy = true;
      _gpaError = null;
      _error = null;
    });
    final failure = (await _repo.overrideFinalGrade(
      widget.classId,
      '${widget.row['id']}',
      body,
    )).errorOrNull;
    if (!mounted) return;
    if (failure == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _busy = false;
      _error = failure.code == 'FINAL_GRADE_OVERRIDE_INVALID'
          ? l10n.teacherFinalOverrideInvalid
          : teacherFailureMessage(failure, l10n: l10n);
    });
  }

  String _hint(AppLocalizations l10n, bool manual, String? auto) {
    if (!manual) return l10n.teacherFinalOverrideHintAuto;
    return auto == null
        ? l10n.teacherFinalOverrideManual
        : l10n.teacherFinalOverrideHintManual(auto);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final ro = widget.readOnly;
    final enabled = !ro && !_busy;
    final avg = _row.avg;
    final autoGpa = _row.autoGpa;
    final canReset =
        _row.hasComputed &&
        (_letter.text.trim() != (_row.autoLetter ?? '') ||
            _gpa.text.trim() !=
                (autoGpa == null ? '' : teacherFinalGpaText(autoGpa)));
    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${widget.row['student_name'] ?? ''}',
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.teacherFinalOverrideAverage(
                  avg == null ? '–' : teacherScore(avg),
                ),
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('teacher_final_letter'),
                      controller: _letter,
                      enabled: enabled,
                      maxLength: teacherFinalLetterMax,
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) => setState(() => _error = null),
                      decoration: InputDecoration(
                        labelText: l10n.teacherFinalOverrideLetter,
                        helperText: ro
                            ? null
                            : _hint(l10n, _letterManual, _row.autoLetter),
                        helperMaxLines: 2,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      key: const Key('teacher_final_gpa'),
                      controller: _gpa,
                      enabled: enabled,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => setState(() {
                        _gpaError = null;
                        _error = null;
                      }),
                      decoration: InputDecoration(
                        labelText: l10n.teacherFinalOverrideGpa,
                        errorText: _gpaError,
                        errorMaxLines: 2,
                        helperMaxLines: 2,
                        helperText: ro
                            ? null
                            : _gpaManual
                            ? (autoGpa == null
                                  ? l10n.teacherFinalOverrideGpaRange
                                  : l10n.teacherFinalOverrideHintManual(
                                      teacherFinalGpaText(autoGpa),
                                    ))
                            : l10n.teacherFinalOverrideHintAuto,
                      ),
                    ),
                  ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    _error!,
                    key: const Key('teacher_final_error'),
                    style: tt.bodySmall?.copyWith(
                      color: cs.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                key: const Key('teacher_final_notes'),
                controller: _notes,
                enabled: enabled,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l10n.teacherFinalOverrideNotes,
                ),
              ),
              if (!ro && canReset)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: OutlinedButton.icon(
                      key: const Key('teacher_final_reset'),
                      onPressed: enabled ? _useComputed : null,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: Text(l10n.teacherFinalOverrideReset),
                    ),
                  ),
                ),
              if (ro)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    l10n.teacherFinalOverrideLocked,
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: ro
                    ? [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(l10n.close),
                          ),
                        ),
                      ]
                    : [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _busy
                                ? null
                                : () => Navigator.pop(context, false),
                            child: Text(l10n.cancel),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            key: const Key('teacher_final_save'),
                            onPressed: _busy ? null : _save,
                            child: Text(_busy ? l10n.teacherSaving : l10n.save),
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

/// Dòng phụ ở danh sách: "TB 6,9 · GPA 3,3 · Hạng 2" và cờ đã sửa tay.
({String text, bool overridden}) teacherFinalRowSummary(
  Map<String, dynamic> raw,
  AppLocalizations l10n,
) {
  final f = _FinalRow(raw);
  return (
    text: [
      l10n.teacherFinalOverrideAvgShort(
        f.avg == null ? '–' : teacherScore(f.avg!),
      ),
      if (f.gpa != null) l10n.teacherFinalOverrideGpaShort(f.gpaText),
      if (raw['rank'] != null) l10n.teacherFinalRank('${raw['rank']}'),
    ].join(' · '),
    overridden: f.letterOverridden || f.gpaOverridden,
  );
}
