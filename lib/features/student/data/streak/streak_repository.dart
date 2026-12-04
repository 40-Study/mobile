import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/streak/learning_streak.dart';

export 'package:study/features/student/data/streak/learning_streak.dart';

int _int(Object? value) =>
    value is int && value >= 0 ? value : throw const FormatException();

/// GET /gamification/streak/me (dto.StreakMeResponse).
final class StreakInfo extends Equatable {
  const StreakInfo({
    required this.current,
    required this.longest,
    required this.freezeCount,
    required this.freezePrice,
  });

  final int current;
  final int longest;
  final int freezeCount;

  /// Giá 1 lượt đóng băng (xu), luôn lấy từ backend.
  final int freezePrice;

  static StreakInfo fromJson(Object? value) {
    if (value is! Map<String, dynamic>) throw const FormatException();
    final price = _int(value['freeze_price_coins']);
    if (price <= 0) throw const FormatException();
    return StreakInfo(
      current: _int(value['current_streak']),
      longest: _int(value['longest_streak']),
      freezeCount: _int(value['freeze_count']),
      freezePrice: price,
    );
  }

  StreakInfo withFreezeCount(int count) => StreakInfo(
    current: current,
    longest: longest,
    freezeCount: count,
    freezePrice: freezePrice,
  );

  @override
  List<Object?> get props => [current, longest, freezeCount, freezePrice];
}

/// POST /gamification/streak/freeze/purchase (dto.StreakFreezePurchaseResponse).
typedef StreakFreezeReceipt = ({int freezeCount, int coinBalance});

class StreakRepository {
  StreakRepository(this._dio);

  final Dio _dio;

  Future<ApiResult<StreakInfo>> mine() => _run(
    () => _dio.get<dynamic>('/api/gamification/streak/me'),
    StreakInfo.fromJson,
  );

  /// Chỉ học viên đang hoạt động (403 NOT_STUDENT với vai trò khác).
  Future<ApiResult<LearningStreak>> learning() => _run(
    () => _dio.get<dynamic>('/api/student/learning-streak'),
    LearningStreak.fromJson,
  );

  /// [idempotencyKey] giữ nguyên khi retry để không trừ xu hai lần.
  Future<ApiResult<StreakFreezeReceipt>> purchaseFreeze(
    String idempotencyKey,
  ) => _run(
    () => _dio.post<dynamic>(
      '/api/gamification/streak/freeze/purchase',
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
    ),
    (data) {
      if (data is! Map<String, dynamic>) throw const FormatException();
      return (
        freezeCount: _int(data['freeze_count']),
        coinBalance: _int(data['coin_balance']),
      );
    },
  );

  Future<ApiResult<T>> _run<T>(
    Future<Response<dynamic>> Function() call,
    T Function(Object?) parse,
  ) async {
    try {
      final body = (await call()).data;
      if (body is! Map<String, dynamic> || !body.containsKey('data')) {
        return const Result.failure(UnknownFailure());
      }
      return Result.success(parse(body['data']));
    } on DioException catch (error) {
      final mapped = error.error;
      return Result.failure(
        mapped is Failure ? mapped : DioErrorMapper.map(error),
      );
    } on FormatException {
      return const Result.failure(UnknownFailure());
    } on TypeError {
      return const Result.failure(UnknownFailure());
    }
  }
}
