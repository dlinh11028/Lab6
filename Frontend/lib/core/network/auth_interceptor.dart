import 'package:dio/dio.dart';
import 'package:role_based_auth_app/core/constants/api_constants.dart';
import 'package:role_based_auth_app/core/storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final Dio _dio;
  final SecureStorageService _storageService;

  AuthInterceptor(this._dio, this._storageService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Thử làm mới token
      try {
        final accessToken = await _storageService.getAccessToken();
        final refreshToken = await _storageService.getRefreshToken();

        if (accessToken == null || refreshToken == null) {
          return handler.next(err);
        }

        // Tạo Dio mới để tránh interceptor loop
        final refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
        final response = await refreshDio.post(
          ApiConstants.refreshToken,
          data: {
            'token': accessToken,
            'refreshToken': refreshToken,
          },
        );

        if (response.statusCode == 200 && response.data['succeeded'] == true) {
          final newAccessToken = response.data['data']['accessToken'];
          final newRefreshToken = response.data['data']['refreshToken'];

          await _storageService.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );

          // Thử lại request ban đầu với token mới
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $newAccessToken';
          final retryResponse = await _dio.fetch(options);
          return handler.resolve(retryResponse);
        }
      } catch (e) {
        // Nếu refresh thất bại, xóa token và trả về lỗi gốc
        await _storageService.deleteTokens();
      }
    }
    handler.next(err);
  }
}
