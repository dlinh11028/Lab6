import 'package:equatable/equatable.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';

// ==================== EVENTS ====================
abstract class UserListEvent extends Equatable {
  const UserListEvent();
  @override
  List<Object?> get props => [];
}

class UserListFetchRequested extends UserListEvent {}

class UserListSearchChanged extends UserListEvent {
  final String query;
  const UserListSearchChanged(this.query);
  @override
  List<Object?> get props => [query];
}

class UserListRoleFilterChanged extends UserListEvent {
  final String? role;
  const UserListRoleFilterChanged(this.role);
  @override
  List<Object?> get props => [role];
}

class UserStatusToggled extends UserListEvent {
  final String userId;
  const UserStatusToggled(this.userId);
  @override
  List<Object?> get props => [userId];
}

class UserDeleted extends UserListEvent {
  final String userId;
  const UserDeleted(this.userId);
  @override
  List<Object?> get props => [userId];
}

// ==================== STATES ====================
abstract class UserListState extends Equatable {
  const UserListState();
  @override
  List<Object?> get props => [];
}

class UserListInitial extends UserListState {}

class UserListLoading extends UserListState {}

class UserListLoaded extends UserListState {
  final List<UserModel> users;
  final List<UserModel> filteredUsers;
  final String searchQuery;
  final String? roleFilter;

  const UserListLoaded({
    required this.users,
    required this.filteredUsers,
    this.searchQuery = '',
    this.roleFilter,
  });

  @override
  List<Object?> get props => [users, filteredUsers, searchQuery, roleFilter];
}

class UserListError extends UserListState {
  final String message;
  const UserListError(this.message);
  @override
  List<Object?> get props => [message];
}

class UserListActionSuccess extends UserListState {
  final String message;
  const UserListActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}
