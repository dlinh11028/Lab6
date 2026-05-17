import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:role_based_auth_app/core/theme/app_theme.dart';
import 'package:role_based_auth_app/presentation/blocs/auth/auth_bloc.dart';
import 'package:role_based_auth_app/presentation/blocs/auth/auth_event_state.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_bloc.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_event_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<UserListBloc>().add(UserListFetchRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tổng quan')),
      body: BlocBuilder<UserListBloc, UserListState>(
        builder: (context, state) {
          if (state is UserListLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
          }
          if (state is UserListError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 16),
                  Text(state.message, style: const TextStyle(color: AppTheme.textSecondary)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<UserListBloc>().add(UserListFetchRequested()),
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }
          if (state is UserListLoaded) {
            final users = state.users;
            final totalUsers = users.length;
            final activeUsers = users.where((u) => u.isActive).length;
            final inactiveUsers = totalUsers - activeUsers;
            final adminCount = users.where((u) => u.roles.contains('Quản trị viên')).length;
            final managerCount = users.where((u) => u.roles.contains('Quản lý')).length;
            final userCount = users.where((u) => u.roles.contains('Người dùng')).length;

            return RefreshIndicator(
              color: AppTheme.primaryColor,
              onRefresh: () async {
                context.read<UserListBloc>().add(UserListFetchRequested());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Greeting
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, authState) {
                        String name = '';
                        if (authState is AuthAuthenticated) {
                          name = authState.user.fullName;
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Xin chào, $name 👋',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Tổng quan hệ thống',
                              style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),

                    // Stats Cards Row 1
                    Row(
                      children: [
                        Expanded(child: _buildStatCard('Tổng người dùng', '$totalUsers', Icons.people, AppTheme.primaryColor)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildStatCard('Đang hoạt động', '$activeUsers', Icons.check_circle, AppTheme.successColor)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildStatCard('Bị vô hiệu hóa', '$inactiveUsers', Icons.block, AppTheme.errorColor)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildStatCard('Quản trị viên', '$adminCount', Icons.admin_panel_settings, AppTheme.warningColor)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Role breakdown
                    const Text(
                      'Phân bố vai trò',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                    const SizedBox(height: 12),
                    _buildRoleBar('Quản trị viên', adminCount, totalUsers, AppTheme.warningColor),
                    const SizedBox(height: 8),
                    _buildRoleBar('Quản lý', managerCount, totalUsers, AppTheme.primaryColor),
                    const SizedBox(height: 8),
                    _buildRoleBar('Người dùng', userCount, totalUsers, AppTheme.accentColor),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.dividerColor),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildRoleBar(String role, int count, int total, Color color) {
    final ratio = total > 0 ? count / total : 0.0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(role, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500)),
              Text('$count người', style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: AppTheme.dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
