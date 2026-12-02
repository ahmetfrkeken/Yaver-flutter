import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaver/core/network/data_state.dart';
import 'package:yaver/core/network/safe_api_call.dart';

void main() {
  final options = RequestOptions(path: 'tasks');

  test('başarılı çağrı DataSuccess döner', () async {
    final result = await safeApiCall(() async => 42);
    expect(result, isA<DataSuccess<int>>());
    expect((result as DataSuccess<int>).data, 42);
  });

  test('backend {"error"} mesajı ve status code DataError içine alınır', () async {
    final result = await safeApiCall<int>(() async {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: options, statusCode: 409, data: {'error': 'Bu e-posta zaten kayıtlı'}),
      );
    });
    final error = result as DataError<int>;
    expect(error.message, 'Bu e-posta zaten kayıtlı');
    expect(error.statusCode, 409);
    expect(error.isConnectionError, isFalse);
  });

  test('bağlantı hatası NetworkException olarak işaretlenir', () async {
    final result = await safeApiCall<int>(() async {
      throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
    });
    final error = result as DataError<int>;
    expect(error.isConnectionError, isTrue);
    expect(error.message, isNull);
  });

  test('Exception olmayan hatalar (TypeError vb.) çökmeden DataError olur', () async {
    final result = await safeApiCall<int>(() async => throw TypeError());
    expect(result, isA<DataError<int>>());
  });
}
