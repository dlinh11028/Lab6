import 'package:role_based_auth_app/core/network/dio_client.dart';
import 'package:role_based_auth_app/core/storage/secure_storage_service.dart';
import 'package:role_based_auth_app/data/repositories/auth_repository_impl.dart';
import 'package:role_based_auth_app/data/repositories/user_repository_impl.dart';
import 'package:role_based_auth_app/domain/repositories/auth_repository.dart';
import 'package:role_based_auth_app/domain/repositories/user_repository.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  late final SecureStorageService secureStorageService;
  late final DioClient dioClient;
  late final AuthRepository authRepository;
  late final UserRepository userRepository;

  void init() {
    secureStorageService = SecureStorageService();
    dioClient = DioClient(secureStorageService);
    authRepository = AuthRepositoryImpl(dioClient, secureStorageService);
    userRepository = UserRepositoryImpl(dioClient);
  }
}

final sl = ServiceLocator();
