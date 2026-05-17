import 'package:dio/dio.dart';
import 'package:role_based_auth_app/core/constants/api_constants.dart';
import 'package:role_based_auth_app/core/network/dio_client.dart';
import 'package:role_based_auth_app/data/models/role_model.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';
import 'package:role_based_auth_app/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final DioClient _dioClient;

  UserRepositoryImpl(this._dioClient);

  @override
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.users);
      final List<dynamic> data = response.data['data'];
      return data.map((json) => UserModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserModel> getUserById(String id) async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.userById(id));
      return UserModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> toggleUserStatus(String id) async {
    try {
      await _dioClient.dio.put(ApiConstants.toggleUserStatus(id));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> deleteUser(String id) async {
    try {
      await _dioClient.dio.delete(ApiConstants.userById(id));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<List<RoleModel>> getRoles() async {
    try {
      final response = await _dioClient.dio.get(ApiConstants.roles);
      final List<dynamic> data = response.data['data'];
      return data.map((json) => RoleModel.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> addRoleToUser(String userId, String roleName) async {
    try {
      await _dioClient.dio.post(
        ApiConstants.userRole(userId),
        data: {'roleName': roleName},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<void> removeRoleFromUser(String userId, String roleName) async {
    try {
      await _dioClient.dio.delete(
        ApiConstants.userRole(userId),
        data: {'roleName': roleName},
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response?.data != null && e.response?.data is Map) {
      final data = e.response!.data as Map<String, dynamic>;
      if (data['message'] != null) {
        return data['message'];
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
