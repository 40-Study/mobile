import 'package:flutter_test/flutter_test.dart';
import 'package:study/features/parent/data/payment/vietqr_payload.dart';

// Tách chuỗi EMVCo thành map ID → giá trị (một tầng)
Map<String, String> _tlv(String s) {
  final out = <String, String>{};
  var i = 0;
  while (i < s.length) {
    final id = s.substring(i, i + 2);
    final len = int.parse(s.substring(i + 2, i + 4));
    out[id] = s.substring(i + 4, i + 4 + len);
    i += 4 + len;
  }
  return out;
}

String? _build({
  String bankName = 'MBBank',
  String accountNumber = '0123456789',
  num amount = 499000,
  String purpose = 'PAY261130102030a1b2c3d4',
}) => VietQrPayload.build(
  bankName: bankName,
  accountNumber: accountNumber,
  amount: amount,
  purpose: purpose,
);

void main() {
  group('VietQrPayload', () {
    test('crc16Ccitt should match CRC-16/CCITT-FALSE check value', () {
      expect(VietQrPayload.crc16Ccitt('123456789'), '29B1');
    });

    test('resolveBankBin should map MB Bank names to 970422', () {
      for (final name in ['MBBank', 'MB Bank', 'mb', 'Ngân hàng Quân đội']) {
        expect(VietQrPayload.resolveBankBin(name), '970422', reason: name);
      }
      expect(VietQrPayload.resolveBankBin('Vietcombank'), isNull);
    });

    test('build should produce Napas fields with trailing CRC', () {
      final payload = _build()!;
      final top = _tlv(payload);
      expect(top['00'], '01');
      expect(top['01'], '12');
      expect(top['53'], '704');
      expect(top['54'], '499000');
      expect(top['58'], 'VN');
      expect(_tlv(top['62']!)['08'], 'PAY261130102030a1b2c3d4');

      final merchant = _tlv(top['38']!);
      expect(merchant['00'], 'A000000727');
      expect(merchant['02'], 'QRIBFTTA');
      expect(_tlv(merchant['01']!), {'00': '970422', '01': '0123456789'});

      expect(payload.substring(payload.length - 8, payload.length - 4), '6304');
      expect(
        payload.substring(payload.length - 4),
        VietQrPayload.crc16Ccitt(payload.substring(0, payload.length - 4)),
      );
    });

    test('build should accept whole double amount from backend decimal', () {
      expect(_tlv(_build(amount: 150000.0)!)['54'], '150000');
    });

    test('build should return null when input is unsafe to draw', () {
      expect(_build(bankName: 'Vietcombank'), isNull);
      expect(_build(accountNumber: '01234abc'), isNull);
      expect(_build(amount: 1000.5), isNull);
      expect(_build(amount: 0), isNull);
      expect(_build(purpose: ''), isNull);
      expect(_build(purpose: '40STUDY PAY261130102030a1b2c3d4'), isNull);
      expect(_build(purpose: 'thanh toán'), isNull);
    });
  });
}
