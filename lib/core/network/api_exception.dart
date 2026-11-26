import 'package:dio/dio.dart';

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException({
    this.statusCode,
    required this.message,
  });

  factory ApiException.fromDioException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    String? serverMessage;
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String && msg.isNotEmpty) {
        serverMessage = msg;
      } else if (msg is List && msg.isNotEmpty) {
        serverMessage = msg.join(', ');
      }
    }

    if (serverMessage != null) {
      return ApiException(statusCode: status, message: serverMessage);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          statusCode: status,
          message: 'Koneksi ke server timeout. Periksa jaringan lalu coba lagi.',
        );
      case DioExceptionType.connectionError:
        return ApiException(
          statusCode: status,
          message:
              'Tidak dapat terhubung ke server Poseidon. Pastikan server aktif.',
        );
      case DioExceptionType.badResponse:
        if (status == 401) {
          return const ApiException(
            statusCode: 401,
            message: 'Sesi login berakhir atau kredensial tidak valid.',
          );
        }
        return ApiException(
          statusCode: status,
          message: 'Terjadi kesalahan pada server (${status ?? 'unknown'}).',
        );
      default:
        return ApiException(
          statusCode: status,
          message: error.message ?? 'Terjadi kesalahan jaringan.',
        );
    }
  }

  @override
  String toString() => message;
}
