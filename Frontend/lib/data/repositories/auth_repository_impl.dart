import 'package:dio/dio.dart';
import 'package:role_based_auth_app/core/constants/api_constants.dart';
import 'package:role_based_auth_app/core/network/dio_client.dart';
import 'package:role_based_auth_app/core/storage/secure_storage_service.dart';
import 'package:role_based_auth_app/data/models/auth_models.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';
import 'package:role_based_auth_app/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _dioClient;
  final SecureStorageService _storageService;

  AuthRepositoryImpl(this._dioClient, this._storageService);

  @override
  Future<TokenResponse> login(LoginRequest request) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );
      final tokenResponse = TokenResponse.fromJson(response.data['data']);
      await _storageService.saveTokens(
        accessToken: tokenResponse.accessToken,
        refreshToken: tokenResponse.refreshToken,
      );
      return tokenResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> register(RegisterRequest request) async {
    try {
      await _dioClient.dio.post(
        ApiConstants.register,
        data: request.toJson(),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<TokenResponse> refreshToken(RefreshTokenRequest request) async {
    try {
      final response = await _dioClient.dio.post(
        ApiConstants.refreshToken,
        data: request.toJson(),
      );
      final tokenResponse = TokenResponse.fromJson(response.data['data']);
      await _storageService.saveTokens(
        accessToken: tokenResponse.accessToken,
        refreshToken: tokenResponse.refreshToken,
      );
      return tokenResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dioClient.dio.post(ApiConstants.logout);
    } catch (_) {
      // Bỏ qua lỗi khi đăng xuất
    } finally {
      await _storageService.deleteTokens();
    }
  }

  @override
  Future<UserModel> getMyProfile() async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.myProfile);
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> updateMyProfile(String fullName) async {
    try {
      await _dioClient.dio.put(
        ApiConstants.myProfile,
        data: {'fullName': fullName},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      await _dioClient.dio.put(
        ApiConstants.changePassword,
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return await _storageService.hasToken();
  }

  String _handleError(DioException e) {
    if (e.response?.data != null && e.response?.data is Map) {
      final data = e.response!.data as Map<String, dynamic>;
      if (data['message'] != null) {
        return data['message'];
      }
      if (data['errors'] != null && (data['errors'] as List).isNotEmpty) {
        return (data['errors'] as List).first.toString();
      }
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Hết thời gian kết nối. Vui lòng thử lại.';
      case DioExceptionType.receiveTimeout:
        return 'Hết thời gian nhận dữ liệu. Vui lòng thử lại.';
      case DioExceptionType.connectionError:
        return 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra kết nối mạng.';
      default:
        return 'Đã xảy ra lỗi. Vui lòng thử lại.';
    }
  }
}
