import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/network/certificate_pinning.dart';
import 'package:study/core/network/dio_error_mapper.dart';

// TEST ONLY: cert tự ký cho localhost/127.0.0.1 + khoá EC P-256 sinh riêng cho
// test này, không dùng ở đâu khác. Pin tính bằng:
// openssl x509 -pubkey -noout | openssl pkey -pubin -outform der |
// openssl dgst -sha256 -binary | base64
const _localhostCertPem = '''
-----BEGIN CERTIFICATE-----
MIIBPjCB5aADAgECAgkArZVulx+0wnAwCgYIKoZIzj0EAwIwFDESMBAGA1UEAwwJ
bG9jYWxob3N0MCAXDTI2MTIwNjAzMzQxOFoYDzIxMjYxMTEyMDMzNDE4WjAUMRIw
EAYDVQQDDAlsb2NhbGhvc3QwWTATBgcqhkjOPQIBBggqhkjOPQMBBwNCAAQoW3eN
hkdn2i0FHa9n6pkrwlwMDFqRlwp8ha+VWrUn6s6B9eRHG0DCFtiWgheB+zqfH8qo
VlQaySN1V3ltr8Aeox4wHDAaBgNVHREEEzARgglsb2NhbGhvc3SHBH8AAAEwCgYI
KoZIzj0EAwIDSAAwRQIhAIXVmXcgG3dhawH8VxOHVXLlEYVZ/IrnIkcwfpTCRH4Z
AiAxpQlJtk1KBVVCe/fRnWpBgr5WrZC80yywDwiqfp+cVQ==
-----END CERTIFICATE-----
''';

const _localhostKeyPem = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQgUnyC9bsSDCnefYOD
Vn29qZw5XAuMcxKTSYRrUzmueX+hRANCAAQoW3eNhkdn2i0FHa9n6pkrwlwMDFqR
lwp8ha+VWrUn6s6B9eRHG0DCFtiWgheB+zqfH8qoVlQaySN1V3ltr8Ae
-----END PRIVATE KEY-----
''';

const _localhostPin = '0HTqn+paKyQhGBaROGD8zAKOCFxNOMkhMjpgl/fYfE4=';

// Pin của một cert EC khác (không phải cert server) → dùng cho ca "không khớp".
const _otherPin = 'awU4AQaksJxREbEj3JK0fgpCgg3viWbJqYIB5I1cO5A=';

// Cert RSA 2048 dạng X.509 v1 (không có trường [0] version).
const _rsaV1CertPem = '''
-----BEGIN CERTIFICATE-----
MIICtDCCAZwCCQDnMTpPelrVYzANBgkqhkiG9w0BAQsFADAbMRkwFwYDVQQDDBBh
cGkuZXhhbXBsZS50ZXN0MCAXDTI2MTIwNjAzMzQxMVoYDzIxMjYxMTEyMDMzNDEx
WjAbMRkwFwYDVQQDDBBhcGkuZXhhbXBsZS50ZXN0MIIBIjANBgkqhkiG9w0BAQEF
AAOCAQ8AMIIBCgKCAQEApgtj76zHO+EXmooIxBEmrcb8xhnq62Td5P6Kw5KDdRVd
SHJokel0YG3J1Q6ncpMy2043IOq0Z6piNLOKbj0lcI9e0EzD8qo53cN0BVtvl8dU
U7GAeSiPhFKE3HIysyUFbd+1HytS88WMV207rEz6Ryz72gOgMezKeyaSGWsFcmAU
MSTC26jv/KUte9ZUzwb0ANI9fLYBj4Nmtbljnk8PbdU/2DVxHZn/DjhnmL0x1eJr
cSUx3Ja2VZrvm8cySrL3UIGpk2l1HhnAtA9jZiYPFG/ye4duTvMxvj7KD0wELWgU
/T1ySYy6cX/2rb24o0uLZfrxOWrDGRsKDGiaeGfVmQIDAQABMA0GCSqGSIb3DQEB
CwUAA4IBAQBht5/MPfTQg/ZZw7WmwBMu5/HhAzjFcdSOOveGLFoTZGkEgL6dmNNA
4Zh6V2fTdMegObOLlE4xgaxkVYr6eJOivNwLA+cDQtzDZY4Q1wby9+ceKllpLkaC
RuuUczUtLsSIEzDAywxSEV7/zlxiGvbb6mvOXjO+VlVkVz1ptRXnro5kFzYBje5z
8a9f5K49G/fLEKoOsCobIGnv9/pUn0YARAfkTPKFIJulBc4SydFQFIC0p2xO5Nhx
A/Bwiuh4cD3rts44HMdJiieqOBFU3Gs0H/Yd2+sKijN97ZzB9WwiOh2F/QlyeT2H
YGaQojM2UqK3arDLP4hsqt+tDKgFhFTi
-----END CERTIFICATE-----
''';

const _rsaV1Pin = 'eJW1oHnrpQUJQGfZqTgWSsAU6c+69DLh2ibGFmFFANs=';

Uint8List _derOf(String pem) => base64.decode(
  pem
      .split('\n')
      .where((line) => line.isNotEmpty && !line.startsWith('-----'))
      .join(),
);

void main() {
  group('parseCertificatePins', () {
    test('trims whitespace and drops empty entries', () {
      expect(parseCertificatePins(' a= , ,b=,  '), ['a=', 'b=']);
      expect(parseCertificatePins('a=,a='), ['a=']);
    });

    test('empty or blank config means no pins', () {
      expect(parseCertificatePins(''), isEmpty);
      expect(parseCertificatePins(' , ,'), isEmpty);
    });
  });

  group('CertificatePinningPolicy', () {
    test('empty CERT_PINS disables pinning', () {
      final policy = CertificatePinningPolicy.fromConfig(
        baseUrl: 'https://api.example.com',
        rawPins: '  ',
      );
      expect(policy.enabled, isFalse);
      expect(policy.appliesTo('api.example.com'), isFalse);
    });

    test('applies only to the BASE_URL host (case-insensitive)', () {
      final policy = CertificatePinningPolicy.fromConfig(
        baseUrl: 'https://API.example.com/v1',
        rawPins: '$_localhostPin, $_otherPin',
      );
      expect(policy.enabled, isTrue);
      expect(policy.pins, hasLength(2));
      expect(policy.appliesTo('api.example.com'), isTrue);
      expect(policy.appliesTo('Api.Example.com'), isTrue);
      expect(policy.appliesTo('storage.example.com'), isFalse);
      expect(policy.appliesTo('cdn.example.net'), isFalse);
    });

    test('invalid BASE_URL disables pinning instead of crashing', () {
      final policy = CertificatePinningPolicy.fromConfig(
        baseUrl: '',
        rawPins: _localhostPin,
      );
      expect(policy.enabled, isFalse);
    });

    test('matches any configured pin (rotation)', () {
      final der = _derOf(_localhostCertPem);
      expect(
        CertificatePinningPolicy(
          host: 'localhost',
          pins: [_otherPin, _localhostPin],
        ).matches(der),
        isTrue,
      );
      expect(
        CertificatePinningPolicy(
          host: 'localhost',
          pins: [_otherPin],
        ).matches(der),
        isFalse,
      );
    });
  });

  group('SPKI extraction', () {
    test('hash equals openssl SPKI sha256 for EC v3 cert', () {
      expect(spkiSha256Base64(_derOf(_localhostCertPem)), _localhostPin);
    });

    test('hash equals openssl SPKI sha256 for RSA v1 cert', () {
      expect(spkiSha256Base64(_derOf(_rsaV1CertPem)), _rsaV1Pin);
    });

    test('malformed DER returns null', () {
      final der = _derOf(_localhostCertPem);
      expect(extractSpki(Uint8List(0)), isNull);
      expect(extractSpki(Uint8List.fromList([0x30, 0x82, 0xFF])), isNull);
      expect(extractSpki(Uint8List.sublistView(der, 0, 60)), isNull);
      expect(spkiSha256Base64(Uint8List.fromList([1, 2, 3])), isNull);
    });
  });

  group('pinned connection (real TLS on loopback)', () {
    late HttpServer server;

    setUpAll(() async {
      final serverContext = SecurityContext()
        ..useCertificateChainBytes(utf8.encode(_localhostCertPem))
        ..usePrivateKeyBytes(utf8.encode(_localhostKeyPem));
      server =
          await HttpServer.bindSecure(
              InternetAddress.loopbackIPv4,
              0,
              serverContext,
            )
            ..listen((request) {
              request.response
                ..headers.contentType = ContentType.json
                ..write('{"ok":true}')
                ..close();
            });
    });

    tearDownAll(() => server.close(force: true));

    // Cert tự ký không qua được kiểm tra CA của hệ điều hành (macOS còn đòi
    // hạn ≤ 825 ngày) → test chấp nhận cert test ở tầng TLS để CHỈ còn pin
    // quyết định. App thật luôn dùng connector mặc định (không bỏ qua CA).
    Future<ConnectionTask<SecureSocket>> acceptTestCert(
      String host,
      int port,
      SecurityContext? context,
    ) => SecureSocket.startConnect(
      host,
      port,
      onBadCertificate: (cert) => cert.pem.trim() == _localhostCertPem.trim(),
    );

    HttpClient pinnedClient(CertificatePinningPolicy policy) => HttpClient()
      ..connectionFactory = pinnedConnectionFactory(
        policy,
        secureConnector: acceptTestCert,
      );

    Dio dioFor(List<String> pins, {String host = 'localhost'}) {
      final policy = CertificatePinningPolicy(host: host, pins: pins);
      return Dio(BaseOptions(baseUrl: 'https://localhost:${server.port}'))
        ..httpClientAdapter = IOHttpClientAdapter(
          createHttpClient: () => pinnedClient(policy),
        );
    }

    test('matching pin lets the request through', () async {
      final res = await dioFor([_otherPin, _localhostPin]).get<dynamic>('/');
      expect(res.statusCode, 200);
    });

    test('mismatching pin fails closed with a network failure', () async {
      Object? caught;
      try {
        await dioFor([_otherPin]).get<dynamic>('/');
      } on DioException catch (e) {
        caught = e;
        expect(e.error, isA<CertificatePinningException>());
        final failure = DioErrorMapper.map(e);
        expect(failure, isA<NetworkFailure>());
        expect(
          (failure as NetworkFailure).kind,
          NetworkFailureKind.badCertificate,
        );
      }
      expect(caught, isNotNull, reason: 'request must be rejected');
    });

    test('other hosts are not pinned', () async {
      // Pin cho host API khác → localhost không bị chặn dù pin không khớp.
      final res = await dioFor([
        _otherPin,
      ], host: 'api.example.com').get<dynamic>('/');
      expect(res.statusCode, 200);
    });

    test('default chain validation still applies (untrusted cert)', () async {
      final policy = CertificatePinningPolicy(
        host: 'localhost',
        pins: [_localhostPin],
      );
      // Không tin cert tự ký → handshake lỗi dù pin khớp (pin không thay CA).
      final client = HttpClient()
        ..connectionFactory = pinnedConnectionFactory(policy);
      addTearDown(() => client.close(force: true));
      await expectLater(
        client.getUrl(Uri.parse('https://localhost:${server.port}/')),
        throwsA(isA<HandshakeException>()),
      );
    });

    test('plain http to a pinned host is refused', () async {
      final policy = CertificatePinningPolicy(
        host: 'localhost',
        pins: [_localhostPin],
      );
      final client = HttpClient()
        ..connectionFactory = pinnedConnectionFactory(policy);
      addTearDown(() => client.close(force: true));
      await expectLater(
        client.getUrl(Uri.parse('http://localhost:${server.port}/')),
        throwsA(isA<CertificatePinningException>()),
      );
    });

    test('WebSocket handshakes to the pinned host are pinned too', () async {
      final client = pinnedClient(
        CertificatePinningPolicy(host: 'localhost', pins: [_otherPin]),
      );
      addTearDown(() => client.close(force: true));
      await expectLater(
        WebSocket.connect(
          'wss://localhost:${server.port}/api/ws',
          customClient: client,
        ),
        throwsA(isA<CertificatePinningException>()),
      );
    });
  });

  test(
    'PinnedHttpOverrides routes every HttpClient() through pinning',
    () async {
      final policy = CertificatePinningPolicy(
        host: 'localhost',
        pins: [_localhostPin],
      );
      // HttpClient() (Dio mặc định, WebSocket.connect) đi qua override → gọi
      // http tới host API bị từ chối ngay ở connectionFactory, không mở socket.
      await HttpOverrides.runZoned(() async {
        final client = HttpClient();
        addTearDown(() => client.close(force: true));
        await expectLater(
          client.getUrl(Uri.parse('http://localhost:1/')),
          throwsA(isA<CertificatePinningException>()),
        );
      }, createHttpClient: PinnedHttpOverrides(policy).createHttpClient);
    },
  );

  test('installCertificatePinning is a no-op without pins', () {
    final before = HttpOverrides.current;
    expect(
      installCertificatePinning(
        CertificatePinningPolicy(host: 'api.example.com', pins: const []),
      ),
      isFalse,
    );
    expect(HttpOverrides.current, same(before));
  });
}
