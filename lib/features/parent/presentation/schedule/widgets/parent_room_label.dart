import 'package:study/l10n/app_localizations.dart';

final _roomPrefix = RegExp(r'^\s*(phòng|room)\s+', caseSensitive: false);
// Mã phòng ngắn ("203", "B2", "A1-3") → cần thêm chữ "Phòng"
final _roomCode = RegExp(r'^[\p{L}\d][\p{L}\d.\-/]{0,7}$', unicode: true);

/// Bỏ tiền tố "Phòng"/"Room" mà backend có thể gửi sẵn: `Phòng 203` → `203`.
String parentRoomValue(String raw) => raw.replaceFirst(_roomPrefix, '').trim();

/// Nhãn phòng một lần chữ "Phòng" theo locale; tên nơi học khác giữ nguyên.
///
/// `203` / `Phòng 203` / `Room 203` → `Phòng 203`; `Google Meet` giữ nguyên.
String? parentRoomLabel(AppLocalizations l10n, String? raw) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return null;
  final hadPrefix = _roomPrefix.hasMatch(text);
  final value = parentRoomValue(text);
  if (hadPrefix || _roomCode.hasMatch(value) && RegExp(r'\d').hasMatch(value)) {
    return l10n.parentP1TimetableRoom(value);
  }
  return text;
}
