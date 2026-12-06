import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:study/core/logger/app_logger.dart';

/// Certificate pinning theo SPKI (SubjectPublicKeyInfo) của cert lá, chỉ cho
/// host của BASE_URL. Kiểm tra ngay sau TLS handshake, TRƯỚC khi gửi request
/// (header Authorization/body không bao giờ đi tới server sai pin).
///
/// Pin = base64(SHA-256(SPKI DER)), giống `openssl ... | openssl dgst -sha256
/// -binary | base64` (xem `.env.example`). Chỉ bổ sung cho kiểm tra chuỗi
/// chứng chỉ mặc định của hệ điều hành, không thay thế nó.
class CertificatePinningPolicy {
  CertificatePinningPolicy({
    required String host,
    required Iterable<String> pins,
  }) : host = host.trim().toLowerCase(),
       pins = Set.unmodifiable(pins);

  /// Tạo từ BASE_URL + chuỗi `CERT_PINS` (phân tách dấu phẩy).
  factory CertificatePinningPolicy.fromConfig({
    required String baseUrl,
    required String rawPins,
  }) => CertificatePinningPolicy(
    host: Uri.tryParse(baseUrl.trim())?.host ?? '',
    pins: parseCertificatePins(rawPins),
  );

  final String host;
  final Set<String> pins;

  /// Không có pin hoặc không có host ⇒ tắt (dev/test chạy bình thường).
  bool get enabled => pins.isNotEmpty && host.isNotEmpty;

  /// Chỉ áp cho đúng host API; host khác (storage presigned, CDN) không pin.
  bool appliesTo(String requestHost) =>
      enabled && requestHost.toLowerCase() == host;

  /// SPKI của cert lá có nằm trong danh sách pin không.
  bool matches(Uint8List certificateDer) {
    final pin = spkiSha256Base64(certificateDer);
    return pin != null && pins.contains(pin);
  }
}

/// Tách `CERT_PINS`: bỏ khoảng trắng và phần tử rỗng, giữ thứ tự, bỏ trùng.
List<String> parseCertificatePins(String raw) => raw
    .split(',')
    .map((pin) => pin.trim())
    .where((pin) => pin.isNotEmpty)
    .toSet()
    .toList(growable: false);

/// Kết nối bị từ chối vì cert không khớp pin (fail closed).
class CertificatePinningException extends TlsException {
  const CertificatePinningException(String host)
    : super('Certificate pin mismatch for $host');
}

/// base64(SHA-256(SPKI)) của cert X.509 dạng DER; null nếu DER hỏng.
String? spkiSha256Base64(Uint8List certificateDer) {
  final spki = extractSpki(certificateDer);
  return spki == null ? null : base64.encode(sha256.convert(spki).bytes);
}

/// Lấy nguyên khối `subjectPublicKeyInfo` (gồm tag + length) từ cert DER.
///
/// Certificate ::= SEQUENCE { tbsCertificate, signatureAlgorithm, signature }
/// TBSCertificate ::= SEQUENCE { [0] version OPTIONAL, serialNumber,
///   signature, issuer, validity, subject, subjectPublicKeyInfo, ... }
@visibleForTesting
Uint8List? extractSpki(Uint8List der) {
  try {
    final cert = _readTlv(der, 0);
    if (cert == null || cert.tag != _sequence) return null;
    final tbs = _readTlv(der, cert.valueStart);
    if (tbs == null || tbs.tag != _sequence) return null;

    var offset = tbs.valueStart;
    var first = _readTlv(der, offset);
    if (first == null) return null;
    // [0] EXPLICIT version (cert v1 không có trường này)
    if (first.tag == 0xA0) {
      offset = first.end;
      first = _readTlv(der, offset);
      if (first == null) return null;
    }
    // Bỏ qua serialNumber, signature, issuer, validity, subject
    for (var i = 0; i < 5; i++) {
      final field = _readTlv(der, offset);
      if (field == null || field.end > tbs.end) return null;
      offset = field.end;
    }
    final spki = _readTlv(der, offset);
    if (spki == null || spki.tag != _sequence || spki.end > tbs.end) {
      return null;
    }
    return Uint8List.sublistView(der, offset, spki.end);
  } on RangeError {
    return null;
  }
}

const _sequence = 0x30;

/// TLV DER tối giản: tag 1 byte, length dạng ngắn hoặc dài (≤ 4 byte).
_Tlv? _readTlv(Uint8List data, int offset) {
  if (offset + 2 > data.length) return null;
  final tag = data[offset];
  // Tag nhiều byte (low bits = 0x1F) không xuất hiện ở các trường cần đọc.
  if (tag & 0x1F == 0x1F) return null;
  var lengthByte = data[offset + 1];
  var cursor = offset + 2;
  int length;
  if (lengthByte < 0x80) {
    length = lengthByte;
  } else {
    final count = lengthByte & 0x7F;
    if (count == 0 || count > 4 || cursor + count > data.length) return null;
    length = 0;
    for (var i = 0; i < count; i++) {
      length = (length << 8) | data[cursor + i];
    }
    cursor += count;
  }
  final end = cursor + length;
  if (end > data.length) return null;
  return _Tlv(tag, cursor, end);
}

final class _Tlv {
  const _Tlv(this.tag, this.valueStart, this.end);
  final int tag;
  final int valueStart;
  final int end;
}

typedef HttpConnectionFactory =
    Future<ConnectionTask<Socket>> Function(
      Uri url,
      String? proxyHost,
      int? proxyPort,
    );

/// Mở kết nối TLS tới host:port (mặc định [SecureSocket.startConnect]).
typedef SecureConnector =
    Future<ConnectionTask<SecureSocket>> Function(
      String host,
      int port,
      SecurityContext? context,
    );

Future<ConnectionTask<SecureSocket>> _defaultSecureConnector(
  String host,
  int port,
  SecurityContext? context,
) => SecureSocket.startConnect(host, port, context: context);

/// `HttpClient.connectionFactory` tự mở TLS rồi kiểm tra pin trước khi trả
/// socket cho HttpClient. Kiểm tra chuỗi chứng chỉ/hostname mặc định vẫn
/// chạy (không truyền `onBadCertificate` ⇒ cert lỗi luôn bị từ chối).
/// [secureConnector] chỉ để test thay kết nối TLS (cert tự ký); app không dùng.
HttpConnectionFactory pinnedConnectionFactory(
  CertificatePinningPolicy policy, {
  SecurityContext? context,
  @visibleForTesting SecureConnector secureConnector = _defaultSecureConnector,
}) {
  return (uri, proxyHost, proxyPort) async {
    final pinned = policy.appliesTo(uri.host);
    final secure = uri.scheme == 'https' || uri.scheme == 'wss';

    if (proxyHost != null && proxyPort != null) {
      // Qua proxy không kiểm được pin ở tầng này ⇒ fail closed cho host API.
      if (pinned) throw CertificatePinningException(uri.host);
      return Socket.startConnect(proxyHost, proxyPort);
    }
    if (!secure) {
      // Đã cấu hình pin mà gọi http ⇒ không có TLS để kiểm ⇒ từ chối.
      if (pinned) throw CertificatePinningException(uri.host);
      return Socket.startConnect(uri.host, uri.port);
    }

    final task = await secureConnector(uri.host, uri.port, context);
    if (!pinned) return task;

    final verified = task.socket.then<Socket>((socket) {
      final cert = socket.peerCertificate;
      if (cert != null && policy.matches(cert.der)) return socket;
      socket.destroy();
      AppLogger.w('Certificate pin mismatch for ${uri.host}');
      throw CertificatePinningException(uri.host);
    });
    return ConnectionTask.fromSocket(verified, task.cancel);
  };
}

/// Gắn pinning cho mọi `HttpClient()` tạo trong app: Dio (cả retry/refresh),
/// `WebSocket.connect` (realtime), ảnh mạng… Host khác host API không bị pin.
class PinnedHttpOverrides extends HttpOverrides {
  PinnedHttpOverrides(this.policy);

  final CertificatePinningPolicy policy;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..connectionFactory = pinnedConnectionFactory(policy, context: context);
}

/// Bật pinning toàn cục khi có pin; trả về true nếu đã bật.
bool installCertificatePinning(CertificatePinningPolicy policy) {
  if (!policy.enabled) return false;
  HttpOverrides.global = PinnedHttpOverrides(policy);
  return true;
}
