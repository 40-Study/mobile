/// Ngôn ngữ máy chấm chạy được — khớp `codeLanguageIDs` (backend
/// `service/contest_code_service.go`). Key đã chuẩn hoá (lowercase, trim).
const _judgeLanguageIds = <String, int>{
  'python': 71,
  'python3': 71,
  'javascript': 63,
  'js': 63,
  'c': 50,
  'cpp': 54,
  'c++': 54,
  'java': 62,
  'go': 60,
  'typescript': 74,
  'ts': 74,
  'rust': 73,
  'ruby': 72,
  'php': 68,
  'c#': 51,
  'cs': 51,
  'swift': 83,
  'kotlin': 78,
  'sql': 82,
};

/// Cuộc thi code không trả danh sách ngôn ngữ → dùng tên chuẩn của bảng trên.
const contestCodeLanguages = <String>[
  'python',
  'cpp',
  'c',
  'java',
  'javascript',
  'go',
  'typescript',
  'rust',
  'ruby',
  'php',
  'c#',
  'swift',
  'kotlin',
];

String _norm(String language) => language.trim().toLowerCase();

/// True khi máy chấm chạy được (không gồm `json` trắc nghiệm / `text` tự luận).
bool isJudgeableLanguage(String language) =>
    _judgeLanguageIds.containsKey(_norm(language));

/// Lọc danh sách ngôn ngữ của đề, bỏ trùng theo id máy chấm (cpp = c++).
List<String> judgeableLanguages(Iterable<String> languages) {
  final seen = <int>{};
  final out = <String>[];
  for (final raw in languages) {
    final id = _judgeLanguageIds[_norm(raw)];
    if (id == null || !seen.add(id)) continue;
    out.add(raw.trim());
  }
  return out;
}

/// Nhãn hiển thị ngôn ngữ (tên riêng, không dịch).
String codeLanguageLabel(String language) => switch (_norm(language)) {
  'python' || 'python3' => 'Python 3',
  'javascript' || 'js' => 'JavaScript',
  'typescript' || 'ts' => 'TypeScript',
  'c' => 'C',
  'cpp' || 'c++' => 'C++',
  'java' => 'Java',
  'go' => 'Go',
  'rust' => 'Rust',
  'ruby' => 'Ruby',
  'php' => 'PHP',
  'c#' || 'cs' => 'C#',
  'swift' => 'Swift',
  'kotlin' => 'Kotlin',
  'sql' => 'SQL',
  _ => language.trim(),
};
