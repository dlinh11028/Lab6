import 'package:go_router/go_router.dart';
import 'package:role_based_auth_app/presentation/pages/dashboard_page.dart';
import 'package:role_based_auth_app/presentation/pages/login_page.dart';
import 'package:role_based_auth_app/presentation/pages/profile_page.dart';
import 'package:role_based_auth_app/presentation/pages/register_page.dart';
import 'package:role_based_auth_app/presentation/pages/shell_page.dart';
import 'package:role_based_auth_app/presentation/pages/splash_page.dart';
import 'package:role_based_auth_app/presentation/pages/user_detail_page.dart';
import 'package:role_based_auth_app/presentation/pages/user_list_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),

      // Admin shell with bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdminShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/users',
                builder: (context, state) => const UserListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // User detail (pushed on top, not in shell)
      GoRoute(
        path: '/users/:id',
        builder: (context, state) {
          final userId = state.pathParameters['id']!;
          return UserDetailPage(userId: userId);
        },
      ),
    ],
  );
}
