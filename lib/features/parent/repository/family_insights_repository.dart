import 'package:study/core/error/result.dart';
import 'package:study/features/parent/data/models/models.dart';

/// Repository xử lý dữ liệu cho Family Insights Inbox
abstract class FamilyInsightsRepository {
  /// Lấy danh sách các insight của mọi con hoặc theo con cụ thể
  /// 403 của 1 con (chưa liên kết) => bỏ con đó; lỗi khác => Failure.
  Future<ApiResult<List<FamilyInsightItem>>> getInsights({String? childId});
}
