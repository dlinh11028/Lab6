import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:role_based_auth_app/core/theme/app_theme.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_bloc.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_event_state.dart';

class UserListPage extends StatefulWidget {
  const UserListPage({super.key});

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  final _searchController = TextEditingController();
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    context.read<UserListBloc>().add(UserListFetchRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách Người dùng')),
      body: Column(
        children: [
          // Search & Filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm theo tên hoặc email...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
                            onPressed: () {
                              _searchController.clear();
                              context.read<UserListBloc>().add(const UserListSearchChanged(''));
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    context.read<UserListBloc>().add(UserListSearchChanged(value));
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Tất cả', null),
                      const SizedBox(width: 8),
                      _buildFilterChip('Quản trị viên', 'Quản trị viên'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Quản lý', 'Quản lý'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Người dùng', 'Người dùng'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // User List
          Expanded(
            child: BlocConsumer<UserListBloc, UserListState>(
              listener: (context, state) {
                if (state is UserListActionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message), backgroundColor: AppTheme.successColor),
                  );
                } else if (state is UserListError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message), backgroundColor: AppTheme.errorColor),
                  );
                }
              },
              builder: (context, state) {
                if (state is UserListLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor));
                }
                if (state is UserListLoaded) {
                  if (state.filteredUsers.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_search, size: 64, color: AppTheme.textSecondary),
                          SizedBox(height: 16),
                          Text('Không tìm thấy người dùng', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppTheme.primaryColor,
                    onRefresh: () async {
                      context.read<UserListBloc>().add(UserListFetchRequested());
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: state.filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = state.filteredUsers[index];
                        return _buildUserCard(user);
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? role) {
    final isSelected = _selectedRole == role;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedRole = selected ? role : null);
        context.read<UserListBloc>().add(UserListRoleFilterChanged(_selectedRole));
      },
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.3),
      checkmarkColor: AppTheme.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildUserCard(UserModel user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push('/users/${user.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: user.isActive
                    ? AppTheme.primaryColor.withValues(alpha: 0.2)
                    : AppTheme.errorColor.withValues(alpha: 0.2),
                child: Text(
                  user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: user.isActive ? AppTheme.primaryColor : AppTheme.errorColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(user.email, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      children: user.roles.map((r) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _roleColor(r).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(r, style: TextStyle(color: _roleColor(r), fontSize: 11, fontWeight: FontWeight.w500)),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              // Status & Actions
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: user.isActive
                          ? AppTheme.successColor.withValues(alpha: 0.15)
                          : AppTheme.errorColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      user.isActive ? 'Hoạt động' : 'Vô hiệu',
                      style: TextStyle(
                        color: user.isActive ? AppTheme.successColor : AppTheme.errorColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: AppTheme.textSecondary),
                    color: AppTheme.cardColor,
                    onSelected: (value) {
                      if (value == 'toggle') {
                        context.read<UserListBloc>().add(UserStatusToggled(user.id));
                      } else if (value == 'delete') {
                        _showDeleteDialog(user);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(user.isActive ? Icons.block : Icons.check_circle, size: 18, color: AppTheme.textSecondary),
                            const SizedBox(width: 8),
                            Text(user.isActive ? 'Vô hiệu hóa' : 'Kích hoạt', style: const TextStyle(color: AppTheme.textPrimary)),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: AppTheme.errorColor),
                            SizedBox(width: 8),
                            Text('Xóa', style: TextStyle(color: AppTheme.errorColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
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

  void _showDeleteDialog(UserModel user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        title: const Text('Xác nhận xóa', style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Bạn có chắc chắn muốn xóa người dùng "${user.fullName}"?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<UserListBloc>().add(UserDeleted(user.id));
            },
            child: const Text('Xóa', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}
