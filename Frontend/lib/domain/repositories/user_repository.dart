import 'package:role_based_auth_app/data/models/role_model.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';

abstract class UserRepository {
  Future<List<UserModel>> getUsers();
  Future<UserModel> getUserById(String id);
  Future<void> toggleUserStatus(String id);
  Future<void> deleteUser(String id);
  Future<List<RoleModel>> getRoles();
  Future<void> addRoleToUser(String userId, String roleName);
  Future<void> removeRoleFromUser(String userId, String roleName);
}
