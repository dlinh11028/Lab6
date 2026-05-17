class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android emulator → localhost:5000
  // static const String baseUrl = 'http://localhost:5000/api'; // iOS simulator / web
  
  // Auth
  static const String register = '/auth/dang-ky';
  static const String login = '/auth/dang-nhap';
  static const String refreshToken = '/auth/lam-moi-token';
  static const String logout = '/auth/dang-xuat';
  
  // User
  static const String users = '/nguoi-dung';
  static const String myProfile = '/nguoi-dung/toi';
  static const String changePassword = '/nguoi-dung/toi/doi-mat-khau';
  
  // Role
  static const String roles = '/vai-tro';
  
  // User Role (use with userId)
  static String userRole(String userId) => '/nguoi-dung/$userId/vai-tro';
  static String toggleUserStatus(String userId) => '/nguoi-dung/$userId/trang-thai';
  static String userById(String userId) => '/nguoi-dung/$userId';
}
