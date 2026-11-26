import 'package:dio/dio.dart';
import 'package:poseidon/core/config/api_config.dart';
import 'package:poseidon/core/network/api_exception.dart';
import 'package:poseidon/core/network/auth_interceptor.dart';
import 'package:poseidon/core/storage/token_storage.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._internal();

  final TokenStorage tokenStorage;
  late final AuthInterceptor authInterceptor;
  late final Dio dio;

  ApiClient._internal({TokenStorage? tokenStorage})
    : tokenStorage = tokenStorage ?? TokenStorage() {
    authInterceptor = AuthInterceptor(tokenStorage: this.tokenStorage);
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 12),
        sendTimeout: const Duration(seconds: 15),
        headers: const {
          'Accept': 'application/json',
        },
      ),
    );
    dio.interceptors.add(authInterceptor);
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Options? options,
  }) async {
    try {
      return await dio.post<T>(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
  }) async {
    try {
      return await dio.patch<T>(path, data: data);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    try {
      return await dio.delete<T>(path);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
