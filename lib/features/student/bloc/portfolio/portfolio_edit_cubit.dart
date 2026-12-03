import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:study/core/error/failures.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';
import 'package:study/features/student/data/portfolio/portfolio_repository.dart';

enum PortfolioEditStatus { editing, saving, failure }

enum PortfolioFieldError { headline, summary, fullName }

@immutable
class PortfolioEditState extends Equatable {
  const PortfolioEditState({
    required this.saved,
    required this.draft,
    this.revision = 0,
    this.status = PortfolioEditStatus.editing,
    this.showErrors = false,
    this.failure,
    this.savedSerial = 0,
  });

  /// Bản đã lưu gần nhất (so với [draft] để biết có thay đổi).
  final PortfolioDocument saved;
  final PortfolioDocument draft;

  /// Tăng khi draft bị thay từ ngoài (AI) để ô nhập dựng lại giá trị.
  final int revision;
  final PortfolioEditStatus status;
  final bool showErrors;
  final Failure? failure;

  /// Tăng mỗi lần lưu thành công để UI báo "Đã lưu".
  final int savedSerial;

  bool get dirty => draft != saved;

  Set<PortfolioFieldError> get errors => {
    if (draft.headline.trim().isEmpty ||
        draft.headline.trim().length > PortfolioLimits.headline)
      PortfolioFieldError.headline,
    if (draft.summary.trim().isEmpty ||
        draft.summary.trim().length > PortfolioLimits.summary)
      PortfolioFieldError.summary,
    if (draft.contact.fullName.trim().isEmpty ||
        draft.contact.fullName.trim().length > PortfolioLimits.fullName)
      PortfolioFieldError.fullName,
  };

  PortfolioEditState copyWith({
    PortfolioDocument? saved,
    PortfolioDocument? draft,
    int? revision,
    PortfolioEditStatus? status,
    bool? showErrors,
    Failure? failure,
    int? savedSerial,
  }) => PortfolioEditState(
    saved: saved ?? this.saved,
    draft: draft ?? this.draft,
    revision: revision ?? this.revision,
    status: status ?? this.status,
    showErrors: showErrors ?? this.showErrors,
    failure: failure,
    savedSerial: savedSerial ?? this.savedSerial,
  );

  @override
  List<Object?> get props => [
    saved,
    draft,
    revision,
    status,
    showErrors,
    failure,
    savedSerial,
  ];

  // Redact: không log nội dung CV
  @override
  String toString() => 'PortfolioEditState($status, dirty: $dirty)';
}

/// Bản nháp portfolio 4 tab, một nút Lưu chung (PUT /portfolio/me).
class PortfolioEditCubit extends Cubit<PortfolioEditState> {
  PortfolioEditCubit(this._repository, {required PortfolioDocument initial})
    : super(PortfolioEditState(saved: initial, draft: initial));

  final PortfolioRepository _repository;

  bool get _busy => isClosed || state.status == PortfolioEditStatus.saving;

  void _update(PortfolioDocument draft) {
    if (_busy) return;
    emit(state.copyWith(draft: draft, status: PortfolioEditStatus.editing));
  }

  void setHeadline(String value) =>
      _update(state.draft.copyWith(headline: value));

  void setSummary(String value) =>
      _update(state.draft.copyWith(summary: value));

  void setFullName(String value) => _update(
    state.draft.copyWith(
      contact: state.draft.contact.copyWith(fullName: value),
    ),
  );

  void setEmail(String value) => _update(
    state.draft.copyWith(contact: state.draft.contact.copyWith(email: value)),
  );

  /// Mỗi dòng một link.
  void setLinks(String raw) => _update(
    state.draft.copyWith(
      contact: state.draft.contact.copyWith(
        links: [
          for (final line in raw.split('\n'))
            if (line.trim().isNotEmpty) line.trim(),
        ],
      ),
    ),
  );

  /// Thêm vào nhóm cuối; chưa có nhóm thì tạo [defaultCategory].
  void addSkill(String value, {required String defaultCategory}) {
    final skill = value.trim();
    if (skill.isEmpty) return;
    final exists = state.draft.allSkills.any(
      (s) => s.toLowerCase() == skill.toLowerCase(),
    );
    if (exists) return;
    final groups = List.of(state.draft.skills);
    if (groups.isEmpty) {
      groups.add(PortfolioSkillGroup(category: defaultCategory));
    }
    final last = groups.removeLast();
    groups.add(last.copyWith(items: [...last.items, skill]));
    _update(state.draft.copyWith(skills: groups));
  }

  void removeSkill(int group, int item) {
    final groups = List.of(state.draft.skills);
    if (group >= groups.length || item >= groups[group].items.length) return;
    final items = List.of(groups[group].items)..removeAt(item);
    if (items.isEmpty) {
      groups.removeAt(group);
    } else {
      groups[group] = groups[group].copyWith(items: items);
    }
    _update(state.draft.copyWith(skills: groups));
  }

  /// [index] null → thêm mới (bỏ qua khi đã đủ giới hạn).
  void saveProject(PortfolioProject project, {int? index}) {
    final list = List.of(state.draft.projects);
    if (index == null) {
      if (list.length >= PortfolioLimits.projects) return;
      list.add(project);
    } else if (index < list.length) {
      list[index] = project;
    }
    _update(state.draft.copyWith(projects: list));
  }

  void removeProject(int index) {
    if (index >= state.draft.projects.length) return;
    _update(
      state.draft.copyWith(
        projects: List.of(state.draft.projects)..removeAt(index),
      ),
    );
  }

  void saveAchievement(PortfolioAchievement item, {int? index}) {
    final list = List.of(state.draft.achievements);
    if (index == null) {
      if (list.length >= PortfolioLimits.achievements) return;
      list.add(item);
    } else if (index < list.length) {
      list[index] = item;
    }
    _update(state.draft.copyWith(achievements: list));
  }

  void removeAchievement(int index) {
    if (index >= state.draft.achievements.length) return;
    _update(
      state.draft.copyWith(
        achievements: List.of(state.draft.achievements)..removeAt(index),
      ),
    );
  }

  /// Áp gợi ý AI vào bản nháp (chưa lưu).
  void applySuggestion(PortfolioDocument document) {
    if (_busy) return;
    emit(
      state.copyWith(
        draft: document,
        revision: state.revision + 1,
        status: PortfolioEditStatus.editing,
      ),
    );
  }

  Future<void> save() async {
    // Prevent duplicate request
    if (_busy) return;
    if (state.errors.isNotEmpty) {
      emit(state.copyWith(showErrors: true));
      return;
    }
    final draft = state.draft;
    emit(state.copyWith(status: PortfolioEditStatus.saving, showErrors: true));
    final result = await _repository.save(draft);
    if (isClosed) return;
    result.when(
      success: (saved) => emit(
        state.copyWith(
          saved: saved,
          draft: saved,
          // Dựng lại ô nhập theo bản backend đã chuẩn hoá
          revision: saved == draft ? state.revision : state.revision + 1,
          status: PortfolioEditStatus.editing,
          savedSerial: state.savedSerial + 1,
        ),
      ),
      failure: (failure) => emit(
        state.copyWith(status: PortfolioEditStatus.failure, failure: failure),
      ),
    );
  }
}
