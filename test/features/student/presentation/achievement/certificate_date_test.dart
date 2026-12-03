import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:study/features/student/presentation/achievement/widgets/certificate_date.dart';

void main() {
  group('formatCertificateDate', () {
    setUpAll(() => initializeDateFormatting('en'));

    test('should return empty text when date is missing', () {
      expect(formatCertificateDate(null, 'en'), '');
    });

    test('should format UTC issue date in local calendar day', () {
      // issued_at kèm offset → DateTime.parse trả UTC
      final issued = DateTime.parse('2026-11-30T23:30:00Z');
      final expected = DateFormat.yMMMd('en').format(issued.toLocal());

      expect(formatCertificateDate(issued, 'en'), expected);
    });
  });
}
