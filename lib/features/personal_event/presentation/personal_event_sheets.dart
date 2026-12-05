import 'package:flutter/material.dart';
import 'package:study/features/personal_event/data/personal_event.dart';
import 'package:study/features/personal_event/data/personal_event_repository.dart';
import 'package:study/features/personal_event/presentation/personal_event_widgets.dart';
import 'package:study/l10n/app_localizations.dart';
import 'package:study/theme/theme.dart';

/// Kết quả thao tác trên một lịch riêng để màn lịch tải lại đúng ngày.
sealed class PersonalEventChange {
  const PersonalEventChange();
}

final class PersonalEventSaved extends PersonalEventChange {
  const PersonalEventSaved(this.event);
  final PersonalEvent event;
}

final class PersonalEventDeleted extends PersonalEventChange {
  const PersonalEventDeleted();
}

/// Mốc nhắc trước: 0 phút (không nhắc) tới 7 ngày (BE tối đa 10080).
const personalEventReminderOptions = [
  0,
  5,
  10,
  15,
  30,
  60,
  120,
  1440,
  2880,
  10080,
];

/// Nút + : mở form thêm lịch riêng cho ngày [date].
Future<PersonalEventChange?> openPersonalEventCreate(
  BuildContext context,
  PersonalEventRepository repository, {
  required DateTime date,
}) async {
  final saved = await _showForm(context, repository, date: date);
  if (saved == null || !context.mounted) return null;
  _snack(context, AppLocalizations.of(context)!.personalEventSavedMessage);
  return PersonalEventSaved(saved);
}

/// Bấm dòng lịch riêng: sheet chi tiết → Sửa (form) hoặc Xoá (hỏi lại).
Future<PersonalEventChange?> openPersonalEventDetail(
  BuildContext context,
  PersonalEventRepository repository,
  PersonalEvent event,
) async {
  final action = await showModalBottomSheet<_DetailAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => PersonalEventDetailSheet(event: event),
  );
  if (action == null || !context.mounted) return null;
  final l10n = AppLocalizations.of(context)!;
  switch (action) {
    case _DetailAction.edit:
      final saved = await _showForm(context, repository, event: event);
      if (saved == null || !context.mounted) return null;
      _snack(context, l10n.personalEventSavedMessage);
      return PersonalEventSaved(saved);
    case _DetailAction.delete:
      final ok = await _confirmDelete(context, event);
      if (!ok || !context.mounted) return null;
      final failure = (await repository.delete(event.id)).errorOrNull;
      if (!context.mounted) return null;
      if (failure != null) {
        _snack(context, personalEventFailureText(l10n, failure, delete: true));
        return null;
      }
      _snack(context, l10n.personalEventDeletedMessage);
      return const PersonalEventDeleted();
  }
}

void _snack(BuildContext context, String text) => ScaffoldMessenger.maybeOf(
  context,
)?.showSnackBar(SnackBar(content: Text(text)));

Future<PersonalEvent?> _showForm(
  BuildContext context,
  PersonalEventRepository repository, {
  DateTime? date,
  PersonalEvent? event,
}) => showModalBottomSheet<PersonalEvent>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) =>
      PersonalEventFormSheet(repository: repository, date: date, event: event),
);

Future<bool> _confirmDelete(BuildContext context, PersonalEvent event) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final cs = Theme.of(context).colorScheme;
      final tt = Theme.of(context).textTheme;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.personalEventDeleteTitle(event.title),
                style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.personalEventDeleteMessage,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l10n.personalEventCancel),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      key: const Key('personal_event_confirm_delete'),
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.personalEventDelete),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

enum _DetailAction { edit, delete }

/// Sheet chi tiết: thời gian, địa điểm, nhắc trước, ghi chú + Xoá / Sửa.
class PersonalEventDetailSheet extends StatelessWidget {
  const PersonalEventDetailSheet({super.key, required this.event});

  final PersonalEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final reminder = event.reminderMinutes ?? 0;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              event.title,
              style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.personalEventOnlyYou,
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            _KeyValue(
              l10n.personalEventFieldTime,
              personalEventTimeText(l10n, event),
            ),
            if (event.location != null)
              _KeyValue(l10n.personalEventFieldLocation, event.location!),
            if (reminder > 0)
              _KeyValue(
                l10n.personalEventFieldReminder,
                personalEventReminderText(l10n, reminder),
              ),
            if (event.description != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                event.description!,
                style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('personal_event_delete'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.error,
                      side: BorderSide(color: cs.error),
                    ),
                    onPressed: () =>
                        Navigator.pop(context, _DetailAction.delete),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(l10n.personalEventDelete),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('personal_event_edit'),
                    onPressed: () => Navigator.pop(context, _DetailAction.edit),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l10n.personalEventEditAction),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Form thêm/sửa: tên, ngày, cả ngày, giờ bắt đầu/kết thúc, địa điểm,
/// nhắc trước, ghi chú. Sửa chỉ gửi trường đổi. Trả về sự kiện đã lưu.
class PersonalEventFormSheet extends StatefulWidget {
  const PersonalEventFormSheet({
    super.key,
    required this.repository,
    this.date,
    this.event,
  });

  final PersonalEventRepository repository;

  /// Ngày mặc định khi thêm mới (ngày đang xem trên lịch).
  final DateTime? date;

  /// Có = chế độ sửa.
  final PersonalEvent? event;

  @override
  State<PersonalEventFormSheet> createState() => _PersonalEventFormSheetState();
}

class _PersonalEventFormSheetState extends State<PersonalEventFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _note;
  late DateTime _day;
  late bool _allDay;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late int _reminder;

  /// Sự kiện cũ kéo qua nhiều ngày: giữ số ngày chênh khi sửa.
  int _endDayOffset = 0;
  bool _saving = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.event;
    _title = TextEditingController(text: e?.title ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _note = TextEditingController(text: e?.description ?? '');
    if (e != null) {
      _day = DateTime(e.start.year, e.start.month, e.start.day);
      _allDay = e.isAllDay;
      _start = TimeOfDay.fromDateTime(e.start);
      _end = TimeOfDay.fromDateTime(e.end);
      _reminder = e.reminderMinutes ?? 0;
      _endDayOffset = DateTime(
        e.end.year,
        e.end.month,
        e.end.day,
      ).difference(_day).inDays;
    } else {
      final base = widget.date ?? DateTime.now();
      _day = DateTime(base.year, base.month, base.day);
      _allDay = false;
      // Giờ chẵn kế tiếp, kéo dài 1 giờ
      final next = (DateTime.now().hour + 1).clamp(0, 22);
      _start = TimeOfDay(hour: next, minute: 0);
      _end = TimeOfDay(hour: next + 1, minute: 0);
      _reminder = 0;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _note.dispose();
    super.dispose();
  }

  DateTime get _startAt => _allDay
      ? _day
      : DateTime(_day.year, _day.month, _day.day, _start.hour, _start.minute);

  DateTime get _endAt {
    final endDay = DateTime(_day.year, _day.month, _day.day + _endDayOffset);
    return _allDay
        ? DateTime(endDay.year, endDay.month, endDay.day, 23, 59, 59)
        : DateTime(
            endDay.year,
            endDay.month,
            endDay.day,
            _end.hour,
            _end.minute,
          );
  }

  /// Kết thúc phải sau bắt đầu: báo ngay trên máy, không đợi BE.
  bool get _timeInvalid => !_allDay && !_endAt.isAfter(_startAt);

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_day.year - 5),
      lastDate: DateTime(_day.year + 5),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _start : _end,
    );
    if (picked == null) return;
    setState(() => start ? _start = picked : _end = picked);
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate() || _timeInvalid) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = PersonalEventDraft(
      title: _title.text,
      start: _startAt,
      end: _endAt,
      isAllDay: _allDay,
      location: _location.text,
      description: _note.text,
      reminderMinutes: _reminder,
    );
    final old = widget.event;
    final result = old == null
        ? await widget.repository.create(draft)
        : await widget.repository.update(old, draft);
    if (!mounted) return;
    result.when(
      success: (event) => Navigator.pop(context, event),
      failure: (failure) => setState(() {
        _saving = false;
        _error = personalEventFailureText(
          AppLocalizations.of(context)!,
          failure,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final reminders = {...personalEventReminderOptions, _reminder}.toList()
      ..sort();
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.event == null
                      ? l10n.personalEventAddTitle
                      : l10n.personalEventEditTitle,
                  style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('personal_event_title'),
                  controller: _title,
                  maxLength: 255,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.personalEventFieldTitle,
                    counterText: '',
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? l10n.personalEventTitleRequired
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PickerField(
                        key: const Key('personal_event_day'),
                        label: l10n.personalEventFieldDate,
                        value: personalEventDmy(_day),
                        icon: Icons.calendar_today_outlined,
                        onTap: _pickDay,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SwitchListTile(
                        key: const Key('personal_event_all_day'),
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.personalEventAllDay),
                        value: _allDay,
                        onChanged: (v) => setState(() => _allDay = v),
                      ),
                    ),
                  ],
                ),
                if (!_allDay) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _PickerField(
                          key: const Key('personal_event_start'),
                          label: l10n.personalEventFieldStart,
                          value: _start.format(context),
                          icon: Icons.schedule_rounded,
                          onTap: () => _pickTime(true),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _PickerField(
                          key: const Key('personal_event_end'),
                          label: l10n.personalEventFieldEnd,
                          value: _end.format(context),
                          icon: Icons.schedule_rounded,
                          onTap: () => _pickTime(false),
                          error: _timeInvalid
                              ? l10n.personalEventEndBeforeStart
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _location,
                  maxLength: 255,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.personalEventFieldLocation,
                    counterText: '',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  key: const Key('personal_event_reminder'),
                  initialValue: _reminder,
                  decoration: InputDecoration(
                    labelText: l10n.personalEventFieldReminder,
                  ),
                  items: [
                    for (final m in reminders)
                      DropdownMenuItem(
                        value: m,
                        child: Text(personalEventReminderText(l10n, m)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _reminder = v ?? 0),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _note,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.personalEventFieldNote,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(_error!, style: tt.bodySmall?.copyWith(color: cs.error)),
                ],
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.pop(context),
                        child: Text(l10n.personalEventCancel),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        key: const Key('personal_event_save'),
                        onPressed: _saving || (_submitted && _timeInvalid)
                            ? null
                            : _save,
                        child: _saving
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.personalEventSave),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô chọn ngày/giờ dạng field chỉ đọc, bấm mở picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.error,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: error,
          errorMaxLines: 2,
          suffixIcon: Icon(icon, size: 18),
        ),
        child: Text(value),
      ),
    );
  }
}
