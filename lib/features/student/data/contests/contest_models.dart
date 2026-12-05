import 'package:equatable/equatable.dart';

// Model cuộc thi theo `dto/contestDTO.go`. Decimal là số (MarshalJSONWithoutQuotes) nhưng vẫn đọc chuỗi
double? _toDouble(Object? raw) => switch (raw) {
  num v => v.toDouble(),
  String v => double.tryParse(v),
  _ => null,
};

int? _toIntOrNull(Object? raw) => switch (raw) {
  num v => v.toInt(),
  String v => int.tryParse(v),
  _ => null,
};

int _toInt(Object? raw) => _toIntOrNull(raw) ?? 0;

String? _text(Object? raw) {
  if (raw is! String) return null;
  final value = raw.trim();
  return value.isEmpty ? null : value;
}

DateTime? _date(Object? raw) => raw is String ? DateTime.tryParse(raw) : null;

List<T> _list<T>(Object? raw, T? Function(Object?) parse) {
  if (raw is! List) return <T>[];
  return raw.map(parse).whereType<T>().toList();
}

List<String> _stringList(Object? raw) =>
    raw is List ? raw.whereType<String>().toList() : const <String>[];

/// Loại cuộc thi; CODING chỉ làm trên web.
enum ContestType {
  quiz,
  coding;

  static ContestType parse(Object? raw) =>
      raw == 'CODING' ? ContestType.coding : ContestType.quiz;
}

/// Phase tính ở server (`model.ContestPhases`).
enum ContestPhase {
  upcoming('UPCOMING'),
  active('ACTIVE'),
  ended('ENDED'),
  finalized('FINALIZED'),
  other('');

  const ContestPhase(this.apiValue);

  final String apiValue;

  bool get isClosed => this == ended || this == finalized;

  static ContestPhase parse(Object? raw) => ContestPhase.values.firstWhere(
    (p) => p != other && p.apiValue == raw,
    orElse: () => other,
  );
}

/// Trạng thái bài làm (`model.ContestAttemptStatuses`).
enum ContestAttemptStatus {
  notStarted,
  inProgress,
  submitted,
  expired;

  static ContestAttemptStatus parse(Object? raw) => switch (raw) {
    'IN_PROGRESS' => inProgress,
    'SUBMITTED' => submitted,
    'EXPIRED' => expired,
    _ => notStarted,
  };
}

class ContestVoucher extends Equatable {
  const ContestVoucher({required this.name, this.code});

  final String name;

  /// Chỉ có trong award của chính mình (`ContestVoucherAdminDTO`).
  final String? code;

  static ContestVoucher? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final name = _text(raw['name']);
    if (name == null) return null;
    return ContestVoucher(name: name, code: _text(raw['code']));
  }

  @override
  List<Object?> get props => [name, code];
}

class ContestPrize extends Equatable {
  const ContestPrize({
    required this.rankFrom,
    required this.rankTo,
    required this.grantCertificate,
    this.voucher,
  });

  final int rankFrom;
  final int rankTo;
  final bool grantCertificate;
  final ContestVoucher? voucher;

  static ContestPrize? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final from = _toIntOrNull(raw['rank_from']);
    final to = _toIntOrNull(raw['rank_to']);
    if (from == null || to == null) return null;
    return ContestPrize(
      rankFrom: from,
      rankTo: to,
      grantCertificate: raw['grant_certificate'] == true,
      voucher: ContestVoucher.tryParse(raw['voucher']),
    );
  }

  @override
  List<Object?> get props => [rankFrom, rankTo, grantCertificate, voucher];
}

class ContestAward extends Equatable {
  const ContestAward({this.certificateNumber, this.voucher});

  final String? certificateNumber;
  final ContestVoucher? voucher;

  bool get hasAny => certificateNumber != null || voucher != null;

  static ContestAward? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return ContestAward(
      certificateNumber: _text(raw['certificate_number']),
      voucher: ContestVoucher.tryParse(raw['voucher']),
    );
  }

  @override
  List<Object?> get props => [certificateNumber, voucher];
}

/// `MyParticipationDTO` — số liệu chỉ là của server, không tự tính.
class ContestParticipation extends Equatable {
  const ContestParticipation({
    required this.attemptStatus,
    this.attemptId,
    this.deadlineAt,
    this.submittedAt,
    this.score,
    this.totalPoints,
    this.percentage,
    this.timeSpentSeconds,
    this.rank,
    this.award,
  });

  final ContestAttemptStatus attemptStatus;
  final String? attemptId;
  final DateTime? deadlineAt;
  final DateTime? submittedAt;
  final double? score;
  final double? totalPoints;
  final double? percentage;
  final int? timeSpentSeconds;
  final int? rank;
  final ContestAward? award;

  static ContestParticipation? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return ContestParticipation(
      attemptStatus: ContestAttemptStatus.parse(raw['attempt_status']),
      attemptId: _text(raw['attempt_id']),
      deadlineAt: _date(raw['deadline_at']),
      submittedAt: _date(raw['submitted_at']),
      score: _toDouble(raw['score']),
      totalPoints: _toDouble(raw['total_points']),
      percentage: _toDouble(raw['percentage']),
      timeSpentSeconds: _toIntOrNull(raw['time_spent_seconds']),
      rank: _toIntOrNull(raw['rank']),
      award: ContestAward.tryParse(raw['award']),
    );
  }

  @override
  List<Object?> get props => [
    attemptStatus,
    attemptId,
    deadlineAt,
    submittedAt,
    score,
    totalPoints,
    percentage,
    timeSpentSeconds,
    rank,
    award,
  ];
}

/// `ContestSummaryDTO` (+ `my_participation` của `/contests/me`).
class ContestSummary extends Equatable {
  const ContestSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.type,
    required this.phase,
    required this.startTime,
    required this.endTime,
    this.description,
    this.bannerUrl,
    this.durationMinutes = 0,
    this.maxParticipants = 0,
    this.participantCount = 0,
    this.questionCount = 0,
    this.totalPoints,
    this.courseTitle,
    this.creatorName,
    this.prizes = const [],
    this.myParticipation,
  });

  final String id;
  final String slug;
  final String title;
  final ContestType type;
  final ContestPhase phase;
  final DateTime startTime;
  final DateTime endTime;
  final String? description;
  final String? bannerUrl;
  final int durationMinutes;

  /// 0 = không giới hạn.
  final int maxParticipants;
  final int participantCount;
  final int questionCount;
  final double? totalPoints;
  final String? courseTitle;
  final String? creatorName;
  final List<ContestPrize> prizes;
  final ContestParticipation? myParticipation;

  static ContestSummary? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final slug = _text(raw['slug']);
    final title = _text(raw['title']);
    final start = _date(raw['start_time']);
    final end = _date(raw['end_time']);
    if (id == null || slug == null || title == null) return null;
    if (start == null || end == null) return null;
    final course = raw['course'];
    return ContestSummary(
      id: id,
      slug: slug,
      title: title,
      type: ContestType.parse(raw['type']),
      phase: ContestPhase.parse(raw['phase']),
      startTime: start,
      endTime: end,
      description: _text(raw['description']),
      bannerUrl: _text(raw['banner_url']),
      durationMinutes: _toInt(raw['duration_minutes']),
      maxParticipants: _toInt(raw['max_participants']),
      participantCount: _toInt(raw['participant_count']),
      questionCount: _toInt(raw['question_count']),
      totalPoints: _toDouble(raw['total_points']),
      courseTitle: course is Map ? _text(course['title']) : null,
      creatorName: _text(raw['creator_name']),
      prizes: _list(raw['prizes'], ContestPrize.tryParse),
      myParticipation: ContestParticipation.tryParse(raw['my_participation']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    title,
    type,
    phase,
    startTime,
    endTime,
    description,
    bannerUrl,
    durationMinutes,
    maxParticipants,
    participantCount,
    questionCount,
    totalPoints,
    courseTitle,
    creatorName,
    prizes,
    myParticipation,
  ];
}

/// `ContestDetailDTO` — summary + viewer do server tính quyền.
class ContestDetail extends Equatable {
  const ContestDetail({
    required this.summary,
    required this.serverTime,
    required this.canJoin,
    this.joinBlockReason,
    this.certificateMinPercentage,
  });

  final ContestSummary summary;
  final DateTime? serverTime;
  final bool canJoin;
  final String? joinBlockReason;
  final double? certificateMinPercentage;

  ContestParticipation? get myParticipation => summary.myParticipation;

  static ContestDetail? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final viewer = raw['viewer'];
    final viewerMap = viewer is Map ? viewer : const <String, dynamic>{};
    // my_participation của detail nằm trong viewer
    final merged = Map<String, dynamic>.from(raw)
      ..['my_participation'] = viewerMap['my_participation'];
    final summary = ContestSummary.tryParse(merged);
    if (summary == null) return null;
    return ContestDetail(
      summary: summary,
      serverTime: _date(raw['server_time']),
      canJoin: viewerMap['can_join'] == true,
      joinBlockReason: _text(viewerMap['join_block_reason']),
      certificateMinPercentage: _toDouble(raw['certificate_min_percentage']),
    );
  }

  @override
  List<Object?> get props => [
    summary,
    serverTime,
    canJoin,
    joinBlockReason,
    certificateMinPercentage,
  ];
}

class ContestPage<T> extends Equatable {
  const ContestPage({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalCount,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int totalCount;

  bool get hasMore => page < totalPages;

  static ContestPage<T>? tryParse<T>(
    Object? raw,
    T? Function(Object?) parseItem,
  ) {
    if (raw is! Map) return null;
    if (raw['items'] is! List) return null;
    return ContestPage<T>(
      items: _list(raw['items'], parseItem),
      page: _toIntOrNull(raw['page']) ?? 1,
      totalPages: _toInt(raw['total_pages']),
      totalCount: _toInt(raw['total_count']),
    );
  }

  @override
  List<Object?> get props => [items, page, totalPages, totalCount];
}

/// Lựa chọn của câu hỏi — KHÔNG có đáp án đúng (`AttemptAnswerDTO`).
class ContestQuestionOption extends Equatable {
  const ContestQuestionOption({
    required this.id,
    required this.text,
    required this.order,
  });

  final String id;
  final String text;
  final int order;

  static ContestQuestionOption? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    return ContestQuestionOption(
      id: id,
      text: raw['answer_text']?.toString() ?? '',
      order: _toInt(raw['display_order']),
    );
  }

  @override
  List<Object?> get props => [id, text, order];
}

/// Loại câu hỏi (`Question.QuestionType`); essay chưa hỗ trợ.
enum ContestQuestionType {
  singleChoice,
  multipleChoice,
  trueFalse,
  fillBlank,
  unsupported;

  static ContestQuestionType parse(Object? raw) => switch (raw) {
    'single_choice' => singleChoice,
    'multiple_choice' => multipleChoice,
    'true_false' => trueFalse,
    'fill_blank' => fillBlank,
    _ => unsupported,
  };
}

/// `AttemptQuestionDTO`.
class ContestQuestion extends Equatable {
  const ContestQuestion({
    required this.id,
    required this.text,
    required this.type,
    required this.order,
    this.points,
    this.imageUrl,
    this.options = const [],
  });

  final String id;
  final String text;
  final ContestQuestionType type;
  final int order;
  final double? points;
  final String? imageUrl;
  final List<ContestQuestionOption> options;

  static ContestQuestion? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    if (id == null) return null;
    final options = _list(raw['answers'], ContestQuestionOption.tryParse)
      ..sort((a, b) => a.order.compareTo(b.order));
    return ContestQuestion(
      id: id,
      text: raw['question_text']?.toString() ?? '',
      type: ContestQuestionType.parse(raw['question_type']),
      order: _toInt(raw['display_order']),
      points: _toDouble(raw['points']),
      imageUrl: _text(raw['image_url']),
      options: options,
    );
  }

  @override
  List<Object?> get props => [id, text, type, order, points, imageUrl, options];
}

/// `ContestStartResponseDTO`; start idempotent, vào lại trả attempt cũ.
class ContestSession extends Equatable {
  const ContestSession({
    required this.attemptId,
    required this.deadlineAt,
    required this.serverTime,
    required this.questions,
    this.savedAnswers = const {},
  });

  final String attemptId;
  final DateTime deadlineAt;
  final DateTime serverTime;
  final List<ContestQuestion> questions;

  /// Nháp đã lưu trên server (`saved_answers`, PUT /draft) theo question_id.
  final Map<String, ContestAnswerDraft> savedAnswers;

  static ContestSession? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final attemptId = _text(raw['attempt_id']);
    final deadline = _date(raw['deadline_at']);
    final serverTime = _date(raw['server_time']);
    if (attemptId == null || deadline == null || serverTime == null) {
      return null;
    }
    final questions = _list(raw['questions'], ContestQuestion.tryParse)
      ..sort((a, b) => a.order.compareTo(b.order));
    return ContestSession(
      attemptId: attemptId,
      deadlineAt: deadline,
      serverTime: serverTime,
      questions: questions,
      savedAnswers: _savedAnswers(raw['saved_answers']),
    );
  }

  // `SubmitAnswerDTO[]`; mục hỏng bị bỏ qua vì nháp chỉ để khôi phục giao diện
  static Map<String, ContestAnswerDraft> _savedAnswers(Object? raw) {
    if (raw is! List) return const {};
    final out = <String, ContestAnswerDraft>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final qid = _text(item['question_id']);
      if (qid == null) continue;
      final selected = item['selected_answer_ids'];
      final text = item['text_answer'];
      final draft = ContestAnswerDraft(
        selected: selected is List
            ? selected.whereType<String>().toList()
            : const [],
        text: text is String ? text : '',
      );
      if (draft.isAnswered) out[qid] = draft;
    }
    return out;
  }

  @override
  List<Object?> get props => [
    attemptId,
    deadlineAt,
    serverTime,
    questions,
    savedAnswers,
  ];
}

/// Câu trả lời đang làm (giữ ở client tới khi nộp).
class ContestAnswerDraft extends Equatable {
  const ContestAnswerDraft({this.selected = const [], this.text = ''});

  final List<String> selected;
  final String text;

  bool get isAnswered => selected.isNotEmpty || text.trim().isNotEmpty;

  @override
  List<Object?> get props => [selected, text];
}

/// `ContestSubmitResponseDTO` — điểm tổng do server chấm.
class ContestSubmitResult extends Equatable {
  const ContestSubmitResult({
    this.score,
    this.totalPoints,
    this.percentage,
    this.timeSpentSeconds,
  });

  final double? score;
  final double? totalPoints;
  final double? percentage;
  final int? timeSpentSeconds;

  static ContestSubmitResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    return ContestSubmitResult(
      score: _toDouble(raw['score']),
      totalPoints: _toDouble(raw['total_points']),
      percentage: _toDouble(raw['percentage']),
      timeSpentSeconds: _toIntOrNull(raw['time_spent_seconds']),
    );
  }

  @override
  List<Object?> get props => [score, totalPoints, percentage, timeSpentSeconds];
}

/// Một câu trong phần xem lại (`QuizAttemptAnswerDTO`), chỉ có sau khi đóng.
class ContestReviewItem extends Equatable {
  const ContestReviewItem({
    required this.questionId,
    required this.questionText,
    this.options = const [],
    this.selectedIds = const [],
    this.correctIds = const [],
    this.textAnswer,
    this.acceptedAnswers = const [],
    this.isCorrect,
    this.pointsEarned,
    this.explanation,
  });

  final String questionId;
  final String questionText;
  final List<ContestQuestionOption> options;
  final List<String> selectedIds;
  final List<String> correctIds;
  final String? textAnswer;
  final List<String> acceptedAnswers;
  final bool? isCorrect;
  final double? pointsEarned;
  final String? explanation;

  static ContestReviewItem? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = _text(raw['question_id']);
    if (id == null) return null;
    final options = _list(raw['options'], ContestQuestionOption.tryParse)
      ..sort((a, b) => a.order.compareTo(b.order));
    return ContestReviewItem(
      questionId: id,
      questionText: raw['question_text']?.toString() ?? '',
      options: options,
      selectedIds: _stringList(raw['selected_answer_ids']),
      correctIds: _stringList(raw['correct_answer_ids']),
      textAnswer: _text(raw['text_answer']),
      acceptedAnswers: _stringList(raw['accepted_answers']),
      isCorrect: raw['is_correct'] is bool ? raw['is_correct'] as bool : null,
      pointsEarned: _toDouble(raw['points_earned']),
      explanation: _text(raw['explanation']),
    );
  }

  @override
  List<Object?> get props => [
    questionId,
    questionText,
    options,
    selectedIds,
    correctIds,
    textAnswer,
    acceptedAnswers,
    isCorrect,
    pointsEarned,
    explanation,
  ];
}

/// `ContestMyResultDTO`; [questions] null khi chưa tới giờ công bố đáp án.
class ContestMyResult extends Equatable {
  const ContestMyResult({
    this.participation,
    this.answersAvailableAt,
    this.questions,
  });

  final ContestParticipation? participation;
  final DateTime? answersAvailableAt;
  final List<ContestReviewItem>? questions;

  static ContestMyResult? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final q = raw['questions'];
    return ContestMyResult(
      participation: ContestParticipation.tryParse(raw['my_participation']),
      answersAvailableAt: _date(raw['answers_available_at']),
      questions: q is List ? _list(q, ContestReviewItem.tryParse) : null,
    );
  }

  @override
  List<Object?> get props => [participation, answersAvailableAt, questions];
}

/// Dòng BXH (`LeaderboardItemDTO`) — backend KHÔNG trả user_id.
class ContestLeaderboardEntry extends Equatable {
  const ContestLeaderboardEntry({
    required this.rank,
    required this.userName,
    this.userId,
    this.avatarUrl,
    this.score,
    this.totalPoints,
    this.percentage,
    this.timeSpentSeconds,
    this.isMe = false,
  });

  final int rank;
  final String userName;

  /// Mở hồ sơ công khai; null = thí sinh ẩn danh (backend che, trừ chính mình).
  final String? userId;
  final String? avatarUrl;
  final double? score;
  final double? totalPoints;
  final double? percentage;
  final int? timeSpentSeconds;
  final bool isMe;

  static ContestLeaderboardEntry? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final rank = _toIntOrNull(raw['rank']);
    if (rank == null) return null;
    return ContestLeaderboardEntry(
      rank: rank,
      userName: raw['user_name']?.toString() ?? '',
      userId: _contestUserId(raw['user_id']),
      avatarUrl: _text(raw['avatar_url']),
      score: _toDouble(raw['score']),
      totalPoints: _toDouble(raw['total_points']),
      percentage: _toDouble(raw['percentage']),
      timeSpentSeconds: _toIntOrNull(raw['time_spent_seconds']),
      isMe: raw['is_me'] == true,
    );
  }

  @override
  List<Object?> get props => [
    rank,
    userName,
    userId,
    avatarUrl,
    score,
    totalPoints,
    percentage,
    timeSpentSeconds,
    isMe,
  ];
}

// Nil UUID là id ẩn danh (cùng quy ước diễn đàn/đánh giá) → coi như null.
String? _contestUserId(Object? raw) {
  final id = _text(raw);
  return id == null || id == '00000000-0000-0000-0000-000000000000' ? null : id;
}

class ContestLeaderboardPage extends Equatable {
  const ContestLeaderboardPage({required this.page, required this.finalized});

  final ContestPage<ContestLeaderboardEntry> page;
  final bool finalized;

  @override
  List<Object?> get props => [page, finalized];
}

/// `ContestCertificateDTO`.
class ContestCertificate extends Equatable {
  const ContestCertificate({
    required this.certificateNumber,
    required this.userName,
    required this.contestTitle,
    this.rank,
    this.issuedAt,
  });

  final String certificateNumber;
  final String userName;
  final String contestTitle;
  final int? rank;
  final DateTime? issuedAt;

  static ContestCertificate? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final number = _text(raw['certificate_number']);
    if (number == null) return null;
    return ContestCertificate(
      certificateNumber: number,
      userName: raw['user_name']?.toString() ?? '',
      contestTitle: raw['contest_title']?.toString() ?? '',
      rank: _toIntOrNull(raw['rank']),
      issuedAt: _date(raw['issued_at']),
    );
  }

  @override
  List<Object?> get props => [
    certificateNumber,
    userName,
    contestTitle,
    rank,
    issuedAt,
  ];
}
