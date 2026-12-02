// Android'deki DataState karşılığı. Repository'ler her zaman bunu döner, asla throw etmez.

sealed class DataState<T> {
  const DataState();
}

class DataInitial<T> extends DataState<T> {
  const DataInitial();
}

class DataLoading<T> extends DataState<T> {
  const DataLoading();
}

class DataSuccess<T> extends DataState<T> {
  final T data;
  const DataSuccess(this.data);
}

class DataError<T> extends DataState<T> {
  /// Backend'in kullanıcıya gösterilebilir mesajı (`{"error": "..."}`). Yoksa null.
  final String? message;
  final Exception? exception;
  final int? statusCode;

  const DataError({this.message, this.exception, this.statusCode});

  /// İstek sunucuya hiç ulaşamadı (internet yok, sunucu kapalı, timeout).
  bool get isConnectionError => exception is NetworkException;

  /// Aynı hatayı başka bir veri tipiyle döndürmek için
  /// (ör. repository'de `DataError<LoginResponse>` → `DataError<User>`).
  DataError<R> retype<R>() =>
      DataError<R>(message: message, exception: exception, statusCode: statusCode);
}

/// Sunucuya ulaşılamadığında DataError.exception olarak kullanılır.
class NetworkException implements Exception {
  final Object? cause;
  const NetworkException([this.cause]);

  @override
  String toString() => 'NetworkException: $cause';
}
