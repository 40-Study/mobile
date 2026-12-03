import 'package:intl/intl.dart';

// issued_at là UTC; toLocal() để không lệch ngày
String formatCertificateDate(DateTime? date, String locale) {
  if (date == null) return '';
  return DateFormat.yMMMd(locale).format(date.toLocal());
}
