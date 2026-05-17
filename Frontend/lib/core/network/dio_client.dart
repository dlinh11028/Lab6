import 'package:dio/dio.dart';
import 'package:role_based_auth_app/core/constants/api_constants.dart';
import 'package:role_based_auth_app/core/network/auth_interceptor.dart';
import 'package:role_based_auth_app/core/storage/secure_storage_service.dart';

class DioClient {
  late final Dio dio;
  final SecureStorageService _storageService;

  DioClient(this._storageService) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(dio, _storageService),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
      ),
    ]);
  }
}
