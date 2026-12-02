import 'package:dio/dio.dart';

import 'data_state.dart';

/// Repository'lerdeki tekrar eden try/catch kalıbının tek hâli.
///
/// Yaver backend'i cevabı zarfsız döner:
/// - Başarı: 2xx + doğrudan model (`{"id":1,"title":"..."}`)
/// - Hata: 4xx/5xx + `{"error": "Kullanıcıya gösterilecek mesaj"}`
///
/// Kullanım:
/// ```dart
/// Future<DataState<List<Task>>> getTasks() => safeApiCall(() => _apiClient.getTasks());
/// ```
Future<DataState<T>> safeApiCall<T>(Future<T> Function() call) async {
  try {
    return DataSuccess(await call());
  } on DioException catch (e) {
    return _mapDioException<T>(e);
  } catch (e) {
    // JSON parse hatası (TypeError vb.) gibi Exception olmayan hatalar da DataError'a dönüşür
    return DataError(exception: e is Exception ? e : Exception(e.toString()));
  }
}

DataError<T> _mapDioException<T>(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.connectionError:
      return DataError(exception: NetworkException(e));
    case DioExceptionType.badResponse:
      return DataError(
        message: _extractErrorMessage(e.response?.data),
        exception: e,
        statusCode: e.response?.statusCode,
      );
    default:
      return DataError(exception: e);
  }
}

String? _extractErrorMessage(Object? data) {
  if (data is Map && data['error'] is String) {
    final message = data['error'] as String;
    return message.isEmpty ? null : message;
  }
  return null;
}
