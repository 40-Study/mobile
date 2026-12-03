/// Dựng chuỗi VietQR (EMVCo QR của Napas 247) — port từ web `src/lib/vietqr.ts`.
///
/// Tự dựng trong app thay vì gọi ảnh img.vietqr.io: không gửi số TK,
/// số tiền ra bên thứ ba.
abstract final class VietQrPayload {
  static const String _napasAid = 'A000000727';
  static const String _serviceToAccount = 'QRIBFTTA';

  /// EMVCo giới hạn nội dung (62.08) 25 ký tự
  static const int maxPurposeLength = 25;

  // Backend chỉ đối soát sao kê MB Bank nên chỉ cần BIN của MB
  static const Map<String, String> _bankBins = {
    'mbbank': '970422',
    'mb': '970422',
    'militarybank': '970422',
    'nganhangquandoi': '970422',
  };

  static final RegExp _accountPattern = RegExp(r'^\d{1,19}$');
  static final RegExp _printableAscii = RegExp(r'^[\x20-\x7e]+$');

  static String? resolveBankBin(String bankName) =>
      _bankBins[_normalizeBankName(bankName)];

  // Bỏ dấu tiếng Việt để so tên ngân hàng
  static const Map<String, String> _accents = {
    'a': 'àáạảãâầấậẩẫăằắặẳẵ',
    'e': 'èéẹẻẽêềếệểễ',
    'i': 'ìíịỉĩ',
    'o': 'òóọỏõôồốộổỗơờớợởỡ',
    'u': 'ùúụủũưừứựửữ',
    'y': 'ỳýỵỷỹ',
    'd': 'đ',
  };

  static String _normalizeBankName(String name) {
    final buffer = StringBuffer();
    for (final ch in name.toLowerCase().split('')) {
      final base = _accents.entries
          .where((e) => e.value.contains(ch))
          .map((e) => e.key)
          .firstOrNull;
      buffer.write(base ?? ch);
    }
    return buffer.toString().replaceAll(RegExp('[^a-z0-9]'), '');
  }

  static String _field(String id, String value) =>
      '$id${value.length.toString().padLeft(2, '0')}$value';

  /// CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF), 4 ký tự hex in hoa
  static String crc16Ccitt(String input) {
    var crc = 0xffff;
    for (final unit in input.codeUnits) {
      crc ^= unit << 8;
      for (var bit = 0; bit < 8; bit++) {
        crc = (crc & 0x8000) != 0
            ? ((crc << 1) ^ 0x1021) & 0xffff
            : (crc << 1) & 0xffff;
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }

  /// null khi không an toàn để vẽ: thiếu BIN, số TK/số tiền/nội dung không hợp lệ
  static String? build({
    required String bankName,
    required String accountNumber,
    required num amount,
    required String purpose,
  }) {
    final bin = resolveBankBin(bankName);
    final account = accountNumber.replaceAll(RegExp(r'\s'), '');
    if (bin == null || !_accountPattern.hasMatch(account)) return null;
    if (amount <= 0 || amount != amount.roundToDouble()) return null;
    if (purpose.isEmpty ||
        purpose.length > maxPurposeLength ||
        !_printableAscii.hasMatch(purpose)) {
      return null;
    }
    final merchant =
        _field('00', _napasAid) +
        _field('01', _field('00', bin) + _field('01', account)) +
        _field('02', _serviceToAccount);
    final body =
        '${_field('00', '01')}'
        '${_field('01', '12')}'
        '${_field('38', merchant)}'
        '${_field('53', '704')}'
        '${_field('54', amount.round().toString())}'
        '${_field('58', 'VN')}'
        '${_field('62', _field('08', purpose))}'
        '6304';
    return body + crc16Ccitt(body);
  }
}
