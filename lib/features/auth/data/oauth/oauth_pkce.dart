import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// PKCE (RFC 7636) cho đăng nhập OAuth mobile.
/// verifier chỉ sống trong bộ nhớ cho 1 lượt đăng nhập; không log, không lưu đĩa.
class PkcePair {
  const PkcePair._(this.verifier, this.challenge);

  /// Tạo verifier từ [byteLength] byte ngẫu nhiên (Random.secure) mã hoá
  /// base64url không padding: 32 byte → 43 ký tự `[A-Za-z0-9-_]`.
  factory PkcePair.generate({Random? random, int byteLength = 32}) {
    assert(byteLength >= 32 && byteLength <= 96, 'verifier 43-128 ký tự');
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(byteLength, (_) => rng.nextInt(256));
    final verifier = base64UrlEncode(bytes).replaceAll('=', '');
    return PkcePair._(verifier, challengeFor(verifier));
  }

  final String verifier;
  final String challenge;

  /// Phương thức duy nhất backend nhận (không nhận `plain`).
  static const method = 'S256';

  /// code_challenge = base64url_nopad(SHA-256(ASCII(verifier))).
  static String challengeFor(String verifier) {
    final digest = sha256.convert(ascii.encode(verifier));
    return base64UrlEncode(digest.bytes).replaceAll('=', '');
  }

  // Không để verifier lọt vào log khi lỡ in object
  @override
  String toString() => 'PkcePair(challenge: $challenge)';
}
