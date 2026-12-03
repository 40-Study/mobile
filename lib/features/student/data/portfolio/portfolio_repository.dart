import 'package:dio/dio.dart';
import 'package:study/core/error/failures.dart';
import 'package:study/core/error/result.dart';
import 'package:study/core/network/dio_error_mapper.dart';
import 'package:study/features/student/data/portfolio/portfolio_models.dart';

/// Code gắn cho 429 của RateLimiter (body chỉ có `error`, `retry_after`).
const portfolioChatLimitedCode = 'PORTFOLIO_CHAT_LIMITED';

/// Field trong `ServerFailure.errors` giữ thời điểm làm mới (epoch ms).
const portfolioRetryAtField = 'retry_at';

/// Lấy thời điểm dùng lại AI từ failure 429; null nếu không phải.
DateTime? portfolioRetryAt(Failure failure) {
  if (failure is! ServerFailure || failure.code != portfolioChatLimitedCode) {
    return null;
  }
  for (final e in failure.errors ?? const <ValidationError>[]) {
    if (e.field == portfolioRetryAtField) {
      final ms = int.tryParse(e.message);
      if (ms != null) return DateTime.fromMillisecondsSinceEpoch(ms);
    }
  }
  return null;
}

abstract interface class PortfolioRepository {
  Future<ApiResult<PortfolioMe>> getMe();

  Future<ApiResult<PortfolioDocument>> save(PortfolioDocument document);

  Future<ApiResult<PortfolioChatResult>> chat({
    required String message,
    required List<PortfolioChatTurn> history,
    required PortfolioDocument current,
  });
}

class DioPortfolioRepository implements PortfolioRepository {
  DioPortfolioRepository(this._dio, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// Backend chỉ giữ 12 lượt hội thoại gần nhất.
  static const historyLimit = 12;

  final Dio _dio;
  final DateTime Function() _now;

  @override
  Future<ApiResult<PortfolioMe>> getMe() async {
    try {
      final res = await _dio.get<Object?>('/api/portfolio/me');
      return _parse(res.data, PortfolioMe.tryParse);
    } on DioException catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<PortfolioDocument>> save(PortfolioDocument document) async {
    try {
      final res = await _dio.put<Object?>(
        '/api/portfolio/me',
        data: document.toJson(),
      );
      return _parse(res.data, PortfolioDocument.tryParse);
    } on DioException catch (e) {
      return Result.failure(_failure(e));
    }
  }

  @override
  Future<ApiResult<PortfolioChatResult>> chat({
    required String message,
    required List<PortfolioChatTurn> history,
    required PortfolioDocument current,
  }) async {
    final recent = history.length > historyLimit
        ? history.sublist(history.length - historyLimit)
        : history;
    try {
      final res = await _dio.post<Object?>(
        '/api/portfolio/chat',
        data: {
          'message': message.trim(),
          'history': [for (final t in recent) t.toJson()],
          'current': current.toJson(),
          'force_generate': false,
        },
      );
      final quota = PortfolioChatQuota.fromHeaders(
        res.headers.value('x-ratelimit-limit'),
        res.headers.value('x-ratelimit-remaining'),
        res.headers.value('x-ratelimit-reset'),
      );
      return _parse(
        res.data,
        PortfolioChatReply.tryParse,
      ).map((reply) => PortfolioChatResult(reply: reply, quota: quota));
    } on DioException catch (e) {
      return Result.failure(_failure(e));
    }
  }

  ApiResult<T> _parse<T>(Object? body, T? Function(Object?) parse) {
    final value = parse(body is Map<String, dynamic> ? body['data'] : null);
    return value == null
        ? const Result.failure(UnknownFailure())
        : Result.success(value);
  }

  Failure _failure(DioException error) {
    final response = error.response;
    // 429 của RateLimiter: tính giờ làm mới từ retry_after / Retry-After
    final body = response?.data;
    final hasCode = body is Map<String, dynamic> && body['code'] is String;
    if (response?.statusCode == 429 && !hasCode) {
      final seconds =
          (body is Map<String, dynamic> && body['retry_after'] is int
              ? body['retry_after'] as int
              : null) ??
          int.tryParse(response?.headers.value('retry-after') ?? '');
      final retryAt = seconds == null
          ? null
          : _now().add(Duration(seconds: seconds));
      return ServerFailure(
        code: portfolioChatLimitedCode,
        statusCode: 429,
        errors: [
          if (retryAt != null)
            ValidationError(
              field: portfolioRetryAtField,
              message: '${retryAt.millisecondsSinceEpoch}',
            ),
        ],
      );
    }
    final mapped = error.error;
    return mapped is Failure ? mapped : DioErrorMapper.map(error);
  }
}
