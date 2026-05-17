import 'package:role_based_auth_app/data/models/auth_models.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';

abstract class AuthRepository {
  Future<TokenResponse> login(LoginRequest request);
  Future<void> register(RegisterRequest request);
  Future<TokenResponse> refreshToken(RefreshTokenRequest request);
  Future<void> logout();
  Future<UserModel> getMyProfile();
  Future<void> updateMyProfile(String fullName);
  Future<void> changePassword(String currentPassword, String newPassword);
  Future<bool> isLoggedIn();
}
