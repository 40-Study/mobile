import 'package:study/features/parent/data/models/models.dart';

/// Repository tổng hợp và phân mảnh dữ liệu cho Parent Home Screen.
abstract class ParentHomeRepository {
  /// Lấy toàn bộ dashboard cùng lúc
  Future<ParentHomeData> getHomeDashboard({String? childId});

  /// Lấy danh sách con
  Future<List<FamilyScopeChild>> getChildren();

  /// Xoá list con đã nhớ (dùng cho lịch "Tất cả các con"); gọi khi bắt đầu
  /// phiên mới / đăng xuất để không lẫn dữ liệu giữa tài khoản.
  void clearCachedChildren() {}

  /// Lấy danh sách cảnh báo "Cần xử lý" của con (hoặc tất cả các con nếu
  /// [childId] là null)
  Future<List<ParentAlertItem>> getAlerts({String? childId});

  /// Lấy lịch học sắp tới
  Future<List<ParentScheduleItem>> getSchedules({String? childId});

  /// Lấy dữ liệu phân tích học tập (đơn lẻ theo [childId])
  Future<ParentAnalyticsData?> getAnalytics({String? childId});

  /// Lấy danh sách phân tích học tập (nhiều con nếu [childId] là null)
  Future<List<ParentAnalyticsData>> getAnalyticsList({String? childId});

  /// Gửi yêu cầu liên kết con bằng email
  Future<void> sendLinkRequest({
    required String studentEmail,
    required String relationship,
    String? message,
  });
}
