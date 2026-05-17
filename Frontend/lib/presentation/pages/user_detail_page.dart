import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:role_based_auth_app/core/di/service_locator.dart';
import 'package:role_based_auth_app/core/theme/app_theme.dart';
import 'package:role_based_auth_app/presentation/blocs/user_detail/user_detail_bloc.dart';
import 'package:role_based_auth_app/presentation/blocs/user_detail/user_detail_event_state.dart';

class UserDetailPage extends StatelessWidget {
  final String userId;
  const UserDetailPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserDetailBloc(sl.userRepository)..add(UserDetailFetchRequested(userId)),
      child: _UserDetailView(userId: userId),
    );
  }
}

class _UserDetailView extends StatelessWidget {
  final String userId;
  const _UserDetailView({required this.userId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết Người dùng')),
      body: BlocConsumer<UserDetailBloc, UserDetailState>(
        listener: (context, state) {
          if (state is UserDetailActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.successColor),
            );
          } else if (state is UserDetailError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.errorColor),
            );
          }
        },
        builder: (context, state) {
          if (state is UserDetailLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
          }
          if (state is UserDetailLoaded) {
            final user = state.user;
            final allRoles = state.allRoles;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // User Avatar & Info Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.primaryColor.withValues(alpha: 0.2),
                          AppTheme.cardColor,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.dividerColor),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.3),
                          child: Text(
                            user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.primaryColor),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(user.fullName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text(user.email, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            color: user.isActive
                                ? AppTheme.successColor.withValues(alpha: 0.15)
                                : AppTheme.errorColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            user.isActive ? '● Đang hoạt động' : '● Bị vô hiệu hóa',
                            style: TextStyle(
                              color: user.isActive ? AppTheme.successColor : AppTheme.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Roles Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.badge, color: AppTheme.primaryColor),
                            SizedBox(width: 8),
                            Text(
                              'Vai trò',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: allRoles.map((role) {
                            final hasRole = user.roles.contains(role.name);
                            return FilterChip(
                              label: Text(role.name),
                              selected: hasRole,
                              onSelected: (selected) {
                                if (selected) {
                                  context.read<UserDetailBloc>().add(
                                    UserRoleAdded(userId: userId, roleName: role.name),
                                  );
                                } else {
                                  context.read<UserDetailBloc>().add(
                                    UserRoleRemoved(userId: userId, roleName: role.name),
                                  );
                                }
                              },
                              selectedColor: _roleColor(role.name).withValues(alpha: 0.3),
                              checkmarkColor: _roleColor(role.name),
                              avatar: Icon(
                                hasRole ? Icons.check_circle : Icons.circle_outlined,
                                size: 18,
                                color: hasRole ? _roleColor(role.name) : AppTheme.textSecondary,
                              ),
                              labelStyle: TextStyle(
                                color: hasRole ? _roleColor(role.name) : AppTheme.textSecondary,
                                fontWeight: hasRole ? FontWeight.w600 : FontWeight.normal,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Info Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.info_outline, color: AppTheme.primaryColor),
                            SizedBox(width: 8),
                            Text(
                              'Thông tin',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoRow('ID', user.id),
                        const Divider(color: AppTheme.dividerColor),
                        _buildInfoRow('Email', user.email),
                        const Divider(color: AppTheme.dividerColor),
                        _buildInfoRow('Họ và tên', user.fullName),
                        const Divider(color: AppTheme.dividerColor),
                        _buildInfoRow('Trạng thái', user.isActive ? 'Hoạt động' : 'Vô hiệu hóa'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('Đang tải...', style: TextStyle(color: AppTheme.textSecondary)));
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Color _roleColor(String role) {
    switch (role) {
      case 'Quản trị viên':
        return AppTheme.warningColor;
      case 'Quản lý':
        return AppTheme.primaryColor;
      default:
        return AppTheme.accentColor;
    }
  }
}
