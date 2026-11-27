import 'package:study/features/parent/data/models/parent_homework_mapper.dart';
import 'package:study/features/parent/data/models/parent_homework_model.dart';
import 'package:study/l10n/app_localizations.dart';

/// Map nhãn bài tập (enum từ mapper) sang chuỗi l10n.
/// Dữ liệu preview đã có text sẵn nên ưu tiên text đó.
extension ParentHomeworkL10n on AppLocalizations {
  String parentHomeworkTitleOf(String title) =>
      title.isEmpty ? parentHomeworkUntitled : title;

  String parentHomeworkStatusLabelText(ParentHomeworkStatusLabel label) {
    return switch (label) {
      ParentHomeworkStatusLabel.completed => parentHomeworkStatusCompleted,
      ParentHomeworkStatusLabel.awaitingGrade =>
        parentHomeworkStatusAwaitingGrade,
      ParentHomeworkStatusLabel.gradingError =>
        parentHomeworkStatusGradingError,
      ParentHomeworkStatusLabel.notPassed => parentHomeworkStatusNotPassed,
      ParentHomeworkStatusLabel.overdueNotSubmitted =>
        parentHomeworkStatusOverdueNotSubmitted,
      ParentHomeworkStatusLabel.notSubmitted =>
        parentHomeworkStatusNotSubmitted,
    };
  }

  String parentHomeworkDueTagText(ParentHomeworkDueTag tag, DateTime? due) {
    return switch (tag) {
      ParentHomeworkDueTag.completed => parentHomeworkTagCompleted,
      ParentHomeworkDueTag.overdue => parentHomeworkTagOverdue,
      ParentHomeworkDueTag.urgent => parentHomeworkTagUrgent,
      ParentHomeworkDueTag.noDue => parentHomeworkTagNoDue,
      ParentHomeworkDueTag.expired => parentHomeworkTagExpired,
      ParentHomeworkDueTag.dueOn =>
        due == null
            ? parentHomeworkTagNoDue
            : parentHomeworkTagDueOn(ParentHomeworkMapper.formatShortDate(due)),
    };
  }

  String parentHomeworkTimeText(ParentHomeworkTime time, DateTime? due) {
    final dueText = due == null ? '' : ParentHomeworkMapper.formatDateTime(due);
    return switch (time.kind) {
      ParentHomeworkTimeKind.noDue => parentHomeworkNoDueDate,
      ParentHomeworkTimeKind.dueAt => parentHomeworkDueAt(dueText),
      ParentHomeworkTimeKind.expiredAt => parentHomeworkExpiredAt(dueText),
      ParentHomeworkTimeKind.overdueDays => parentHomeworkOverdueDays(
        time.value,
      ),
      ParentHomeworkTimeKind.overdueUnderOneDay =>
        parentHomeworkOverdueUnderOneDay,
      ParentHomeworkTimeKind.underOneHour => parentHomeworkUnderOneHourLeft,
      ParentHomeworkTimeKind.hoursLeft => parentHomeworkHoursLeft(time.value),
      ParentHomeworkTimeKind.daysLeft => parentHomeworkDaysLeft(time.value),
    };
  }

  String parentHomeworkItemDueTag(ParentHomeworkItem item) {
    final tag = item.dueTag;
    return item.dueTagLabel ??
        (tag == null ? '' : parentHomeworkDueTagText(tag, item.dueDate));
  }

  String parentHomeworkItemTime(ParentHomeworkItem item) {
    final time = item.timeRemaining;
    return item.timeRemainingText ??
        (time == null ? '' : parentHomeworkTimeText(time, item.dueDate));
  }

  String? parentHomeworkItemStatus(ParentHomeworkItem item) {
    final kind = item.statusLabelKind;
    return item.statusLabel ??
        (kind == null ? null : parentHomeworkStatusLabelText(kind));
  }

  String parentHomeworkDetailDueDate(ParentHomeworkDetailModel detail) {
    final due = detail.dueDate;
    return detail.dueDateText ??
        (due == null
            ? parentHomeworkNoDueDate
            : ParentHomeworkMapper.formatDateTime(due));
  }

  String parentHomeworkDetailTime(ParentHomeworkDetailModel detail) {
    final time = detail.timeRemaining;
    return detail.timeRemainingText ??
        (time == null ? '' : parentHomeworkTimeText(time, detail.dueDate));
  }

  String parentHomeworkDetailStatus(ParentHomeworkDetailModel detail) {
    final kind = detail.statusLabelKind;
    final tag = detail.dueTag;
    return detail.statusLabel ??
        (kind != null
            ? parentHomeworkStatusLabelText(kind)
            : tag != null
            ? parentHomeworkDueTagText(tag, detail.dueDate)
            : '');
  }

  String? parentHomeworkDetailSubmittedAt(ParentHomeworkDetailModel detail) {
    final last = detail.lastSubmittedAt;
    return detail.submittedAtText ??
        (last == null
            ? null
            : parentHomeworkLastSubmitted(
                ParentHomeworkMapper.formatDateTime(last),
              ));
  }

  String? parentHomeworkDetailTestCases(ParentHomeworkDetailModel detail) {
    final total = detail.totalTestCases;
    return detail.testCasesText ??
        (total != null && total > 0
            ? parentHomeworkTestCasesPassed(detail.testCasesPassed ?? 0, total)
            : null);
  }
}
