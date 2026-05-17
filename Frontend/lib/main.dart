import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:role_based_auth_app/core/di/service_locator.dart';
import 'package:role_based_auth_app/core/router/app_router.dart';
import 'package:role_based_auth_app/core/theme/app_theme.dart';
import 'package:role_based_auth_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_bloc.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  sl.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(sl.authRepository),
        ),
        BlocProvider<UserListBloc>(
          create: (_) => UserListBloc(sl.userRepository),
        ),
      ],
      child: MaterialApp.router(
        title: 'Quản lý Người dùng Phân quyền',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
