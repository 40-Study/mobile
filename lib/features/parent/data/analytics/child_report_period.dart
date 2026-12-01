/// Kỳ thống kê của `/focus` và `/ai-report`: week = 7 mốc ngày, month = 4 mốc tuần.
enum ChildReportPeriod {
  week('week'),
  month('month');

  const ChildReportPeriod(this.apiValue);

  final String apiValue;
}
