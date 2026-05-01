import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/api_constants.dart';

// Riverpod provider for DioClient
final dioProvider = Provider<Dio>((ref) {
  return DioClient().dio;
});

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 40), // 15 seconds
        receiveTimeout: const Duration(seconds: 40),
        responseType: ResponseType.json,
      ),
    );

    // Adding Interceptors for Premium Logic
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Har request mein apiKey automatic add ho jayegi
          options.queryParameters.addAll({
            'apiKey': ApiConstants.apiKey,
          });

          // Debugging ke liye print (Production mein hata dain)
          print("🌐 REQUEST[${options.method}] => PATH: ${options.path}");
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print("✅ RESPONSE[${response.statusCode}] => DATA: ${response.data != null}");
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          // Global Error Handling
          String errorMessage = _handleDioError(e);
          print("❌ ERROR[${e.response?.statusCode}] => MESSAGE: $errorMessage");

          // Aap custom error class bhi return kar sakte hain
          return handler.next(e);
        },
      ),
    );
  }

  // Getter for dio instance
  Dio get dio => _dio;

  // Helper function to handle errors
  String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return "Connection timeout with API server";
      case DioExceptionType.receiveTimeout:
        return "Receive timeout in connection with API server";
      case DioExceptionType.badResponse:
        return "Unexpected status code: ${e.response?.statusCode}";
      case DioExceptionType.connectionError:
        return "No internet connection";
      default:
        return "Something went wrong";
    }
  }
}