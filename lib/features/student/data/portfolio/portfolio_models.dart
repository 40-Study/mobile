import 'package:equatable/equatable.dart';

// Map JSON theo service.PortfolioDocument (backend portfolio_service.go)

String _str(Object? v) => v is String ? v : '';

List<String> _strings(Object? v) => [
  if (v is List)
    for (final item in v)
      if (item is String && item.trim().isNotEmpty) item.trim(),
];

List<T> _list<T>(Object? v, T? Function(Map<String, dynamic>) parse) => [
  if (v is List)
    for (final item in v)
      if (item is Map<String, dynamic>) ?parse(item),
];

/// Giới hạn khớp `validatePortfolioDocument`.
abstract final class PortfolioLimits {
  static const headline = 200;
  static const summary = 2500;
  static const fullName = 160;
  static const skillGroups = 12;
  static const projects = 15;
  static const achievements = 20;
}

class PortfolioContact extends Equatable {
  const PortfolioContact({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.links = const [],
  });

  factory PortfolioContact.fromJson(Map<String, dynamic> json) =>
      PortfolioContact(
        fullName: _str(json['full_name']),
        email: _str(json['email']),
        phone: _str(json['phone']),
        location: _str(json['location']),
        links: _strings(json['links']),
      );

  final String fullName;
  final String email;
  final String phone;
  final String location;
  final List<String> links;

  PortfolioContact copyWith({
    String? fullName,
    String? email,
    List<String>? links,
  }) => PortfolioContact(
    fullName: fullName ?? this.fullName,
    email: email ?? this.email,
    phone: phone,
    location: location,
    links: links ?? this.links,
  );

  Map<String, dynamic> toJson() => {
    'full_name': fullName.trim(),
    'email': email.trim(),
    if (phone.trim().isNotEmpty) 'phone': phone.trim(),
    if (location.trim().isNotEmpty) 'location': location.trim(),
    'links': links,
  };

  @override
  List<Object?> get props => [fullName, email, phone, location, links];
}

class PortfolioSkillGroup extends Equatable {
  const PortfolioSkillGroup({
    required this.category,
    this.items = const [],
    this.evidence = '',
  });

  static PortfolioSkillGroup? fromJson(Map<String, dynamic> json) =>
      PortfolioSkillGroup(
        category: _str(json['category']),
        items: _strings(json['items']),
        evidence: _str(json['evidence']),
      );

  final String category;
  final List<String> items;
  final String evidence;

  PortfolioSkillGroup copyWith({List<String>? items}) => PortfolioSkillGroup(
    category: category,
    items: items ?? this.items,
    evidence: evidence,
  );

  Map<String, dynamic> toJson() => {
    'category': category,
    'items': items,
    if (evidence.isNotEmpty) 'evidence': evidence,
  };

  @override
  List<Object?> get props => [category, items, evidence];
}

class PortfolioProject extends Equatable {
  const PortfolioProject({
    required this.title,
    this.role = '',
    this.techStack = const [],
    this.highlights = const [],
    this.source = '',
  });

  static PortfolioProject? fromJson(Map<String, dynamic> json) {
    final title = _str(json['title']).trim();
    if (title.isEmpty) return null;
    return PortfolioProject(
      title: title,
      role: _str(json['role']),
      techStack: _strings(json['tech_stack']),
      highlights: _strings(json['highlights']),
      source: _str(json['source']),
    );
  }

  final String title;
  final String role;
  final List<String> techStack;
  final List<String> highlights;

  /// "Xác thực 40Study" | "Tự bổ sung" do AI gắn; app giữ nguyên.
  final String source;

  Map<String, dynamic> toJson() => {
    'title': title,
    if (role.isNotEmpty) 'role': role,
    'tech_stack': techStack,
    'highlights': highlights,
    if (source.isNotEmpty) 'source': source,
  };

  @override
  List<Object?> get props => [title, role, techStack, highlights, source];
}

/// `achievements[]`: app dùng làm mục "Kinh nghiệm" (backend không có
/// trường experience riêng).
class PortfolioAchievement extends Equatable {
  const PortfolioAchievement({required this.title, this.detail = ''});

  static PortfolioAchievement? fromJson(Map<String, dynamic> json) {
    final title = _str(json['title']).trim();
    if (title.isEmpty) return null;
    return PortfolioAchievement(title: title, detail: _str(json['detail']));
  }

  final String title;
  final String detail;

  Map<String, dynamic> toJson() => {
    'title': title,
    if (detail.isNotEmpty) 'detail': detail,
  };

  @override
  List<Object?> get props => [title, detail];
}

class PortfolioCourseItem extends Equatable {
  const PortfolioCourseItem({
    required this.title,
    this.progress = 0,
    this.raw = const {},
  });

  static PortfolioCourseItem? fromJson(Map<String, dynamic> json) {
    final title = _str(json['title']).trim();
    if (title.isEmpty) return null;
    final p = json['progress'];
    return PortfolioCourseItem(
      title: title,
      progress: p is num ? p.round().clamp(0, 100) : 0,
      raw: json,
    );
  }

  final String title;
  final int progress;

  /// Giữ nguyên JSON gốc để PUT lại không mất trường.
  final Map<String, dynamic> raw;

  @override
  List<Object?> get props => [title, progress, raw];
}

class PortfolioCertificateItem extends Equatable {
  const PortfolioCertificateItem({required this.title, this.raw = const {}});

  static PortfolioCertificateItem? fromJson(Map<String, dynamic> json) {
    final title = _str(json['title']).trim();
    return title.isEmpty
        ? null
        : PortfolioCertificateItem(title: title, raw: json);
  }

  final String title;
  final Map<String, dynamic> raw;

  @override
  List<Object?> get props => [title, raw];
}

/// Toàn bộ portfolio (GET/PUT /portfolio/me). Mục app không sửa (khoá học,
/// chứng chỉ, mục tuỳ chỉnh, template…) giữ nguyên khi PUT.
class PortfolioDocument extends Equatable {
  const PortfolioDocument({
    this.template = 'modern',
    this.language = 'vi',
    this.headline = '',
    this.targetRole = '',
    this.summary = '',
    this.contact = const PortfolioContact(),
    this.skills = const [],
    this.projects = const [],
    this.courses = const [],
    this.certificates = const [],
    this.achievements = const [],
    this.customSections = const [],
  });

  static PortfolioDocument? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final contact = raw['contact'];
    return PortfolioDocument(
      template: _str(raw['template']).isEmpty
          ? 'modern'
          : _str(raw['template']),
      language: _str(raw['language']) == 'en' ? 'en' : 'vi',
      headline: _str(raw['headline']),
      targetRole: _str(raw['target_role']),
      summary: _str(raw['summary']),
      contact: contact is Map<String, dynamic>
          ? PortfolioContact.fromJson(contact)
          : const PortfolioContact(),
      skills: _list(raw['skills'], PortfolioSkillGroup.fromJson),
      projects: _list(raw['projects'], PortfolioProject.fromJson),
      courses: _list(raw['courses'], PortfolioCourseItem.fromJson),
      certificates: _list(
        raw['certificates'],
        PortfolioCertificateItem.fromJson,
      ),
      achievements: _list(raw['achievements'], PortfolioAchievement.fromJson),
      customSections: [
        if (raw['custom_sections'] is List)
          for (final s in raw['custom_sections'] as List)
            if (s is Map<String, dynamic>) s,
      ],
    );
  }

  final String template;
  final String language;
  final String headline;
  final String targetRole;
  final String summary;
  final PortfolioContact contact;
  final List<PortfolioSkillGroup> skills;
  final List<PortfolioProject> projects;
  final List<PortfolioCourseItem> courses;
  final List<PortfolioCertificateItem> certificates;
  final List<PortfolioAchievement> achievements;
  final List<Map<String, dynamic>> customSections;

  List<String> get allSkills => [for (final g in skills) ...g.items];

  PortfolioDocument copyWith({
    String? headline,
    String? summary,
    PortfolioContact? contact,
    List<PortfolioSkillGroup>? skills,
    List<PortfolioProject>? projects,
    List<PortfolioAchievement>? achievements,
  }) => PortfolioDocument(
    template: template,
    language: language,
    headline: headline ?? this.headline,
    targetRole: targetRole,
    summary: summary ?? this.summary,
    contact: contact ?? this.contact,
    skills: skills != null ? List.unmodifiable(skills) : this.skills,
    projects: projects != null ? List.unmodifiable(projects) : this.projects,
    courses: courses,
    certificates: certificates,
    achievements: achievements != null
        ? List.unmodifiable(achievements)
        : this.achievements,
    customSections: customSections,
  );

  Map<String, dynamic> toJson() => {
    'template': template,
    'language': language,
    'headline': headline.trim(),
    'target_role': targetRole,
    'summary': summary.trim(),
    'contact': contact.toJson(),
    'skills': [for (final g in skills) g.toJson()],
    'projects': [for (final p in projects) p.toJson()],
    'courses': [for (final c in courses) c.raw],
    'certificates': [for (final c in certificates) c.raw],
    'achievements': [for (final a in achievements) a.toJson()],
    'custom_sections': customSections,
  };

  @override
  List<Object?> get props => [
    template,
    language,
    headline,
    targetRole,
    summary,
    contact,
    skills,
    projects,
    courses,
    certificates,
    achievements,
    customSections,
  ];
}

/// GET /portfolio/me: `configured` = AI bật; `portfolio` null khi chưa lưu.
class PortfolioMe extends Equatable {
  const PortfolioMe({
    required this.aiConfigured,
    this.portfolio,
    this.fullName = '',
    this.email = '',
    this.updatedAt,
  });

  static PortfolioMe? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final evidence = raw['evidence'];
    final user = evidence is Map<String, dynamic> ? evidence['user'] : null;
    final updated = raw['updated_at'];
    return PortfolioMe(
      aiConfigured: raw['configured'] == true,
      portfolio: PortfolioDocument.tryParse(raw['portfolio']),
      fullName: user is Map<String, dynamic> ? _str(user['full_name']) : '',
      email: user is Map<String, dynamic> ? _str(user['email']) : '',
      updatedAt: updated is String ? DateTime.tryParse(updated) : null,
    );
  }

  final bool aiConfigured;
  final PortfolioDocument? portfolio;

  /// Từ `evidence.user` để điền sẵn khi tạo mới.
  final String fullName;
  final String email;
  final DateTime? updatedAt;

  /// Bản nháp ban đầu: portfolio đã lưu hoặc khung trống có họ tên/email.
  PortfolioDocument get draft =>
      portfolio ??
      PortfolioDocument(
        contact: PortfolioContact(fullName: fullName, email: email),
      );

  @override
  List<Object?> get props => [
    aiConfigured,
    portfolio,
    fullName,
    email,
    updatedAt,
  ];
}

enum PortfolioChatRole { user, assistant }

class PortfolioChatTurn extends Equatable {
  const PortfolioChatTurn({required this.role, required this.content});

  final PortfolioChatRole role;
  final String content;

  Map<String, dynamic> toJson() => {'role': role.name, 'content': content};

  @override
  List<Object?> get props => [role, content];
}

/// POST /portfolio/chat: `clarify` kèm câu hỏi + lựa chọn, `update` kèm
/// portfolio đầy đủ.
class PortfolioChatReply extends Equatable {
  const PortfolioChatReply({
    required this.message,
    this.options = const [],
    this.portfolio,
  });

  static PortfolioChatReply? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final message = _str(raw['message']).trim();
    if (message.isEmpty) return null;
    final clarification = raw['clarification'];
    final action = _str(raw['action']);
    return PortfolioChatReply(
      message: message,
      options: action == 'clarify' && clarification is Map<String, dynamic>
          ? _strings(clarification['options'])
          : const [],
      portfolio: action == 'update'
          ? PortfolioDocument.tryParse(raw['portfolio'])
          : null,
    );
  }

  final String message;
  final List<String> options;
  final PortfolioDocument? portfolio;

  @override
  List<Object?> get props => [message, options, portfolio];
}

/// Lượt AI còn lại theo header X-RateLimit-* của backend.
class PortfolioChatQuota extends Equatable {
  const PortfolioChatQuota({
    required this.limit,
    required this.remaining,
    required this.resetAt,
  });

  static PortfolioChatQuota? fromHeaders(
    String? limit,
    String? remaining,
    String? reset,
  ) {
    final l = int.tryParse(limit ?? '');
    final r = int.tryParse(remaining ?? '');
    final s = int.tryParse(reset ?? '');
    if (l == null || r == null || s == null) return null;
    return PortfolioChatQuota(
      limit: l,
      remaining: r,
      resetAt: DateTime.fromMillisecondsSinceEpoch(s * 1000),
    );
  }

  final int limit;
  final int remaining;
  final DateTime resetAt;

  @override
  List<Object?> get props => [limit, remaining, resetAt];
}

class PortfolioChatResult extends Equatable {
  const PortfolioChatResult({required this.reply, this.quota});

  final PortfolioChatReply reply;
  final PortfolioChatQuota? quota;

  @override
  List<Object?> get props => [reply, quota];
}
