// OAuth mobile — PKCE (RFC 7636) dùng cho GET /api/auth/oauth/:provider + POST /api/auth/oauth/exchange.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/auth/data/oauth/oauth_pkce.dart';

// Random trả lần lượt các byte cho trước
class _FixedRandom implements Random {
  _FixedRandom(this._bytes);
  final List<int> _bytes;
  var _i = 0;

  @override
  int nextInt(int max) => _bytes[_i++] % max;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}

// RFC 7636 Appendix B
const _rfcOctets = [
  116, 24, 223, 180, 151, 153, 224, 37, 79, 250, 96, 125, 216, 173, 187, 186, //
  22, 212, 37, 77, 105, 214, 191, 240, 91, 88, 5, 88, 83, 132, 141, 121,
];
const _rfcVerifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
const _rfcChallenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';

final _verifierRe = RegExp(r'^[A-Za-z0-9._~-]{43,128}$');
final _challengeRe = RegExp(r'^[A-Za-z0-9_-]{43}$');

void main() {
  group('PkcePair', () {
    test('challengeFor matches RFC 7636 Appendix B vector', () {
      expect(PkcePair.challengeFor(_rfcVerifier), _rfcChallenge);
    });

    test('generate encodes random octets like RFC 7636 Appendix B', () {
      final pair = PkcePair.generate(random: _FixedRandom(_rfcOctets));

      expect(pair.verifier, _rfcVerifier);
      expect(pair.challenge, _rfcChallenge);
    });

    test(
      'generated verifier is 43-128 unreserved chars, challenge 43 chars',
      () {
        for (var i = 0; i < 50; i++) {
          final pair = PkcePair.generate();
          expect(pair.verifier, matches(_verifierRe));
          expect(pair.verifier.length, 43);
          expect(pair.challenge, matches(_challengeRe));
          expect(pair.challenge, PkcePair.challengeFor(pair.verifier));
        }
      },
    );

    test('longer byteLength still within 128 chars', () {
      final pair = PkcePair.generate(byteLength: 96);
      expect(pair.verifier.length, 128);
      expect(pair.verifier, matches(_verifierRe));
    });

    test('verifiers are unique across calls', () {
      final set = {for (var i = 0; i < 100; i++) PkcePair.generate().verifier};
      expect(set.length, 100);
    });

    test('toString does not leak verifier', () {
      final pair = PkcePair.generate();
      expect(pair.toString(), isNot(contains(pair.verifier)));
    });

    test('method is S256 only', () {
      expect(PkcePair.method, 'S256');
    });
  });
}
