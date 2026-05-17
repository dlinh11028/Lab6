import 'package:equatable/equatable.dart';
import 'package:role_based_auth_app/data/models/role_model.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';

// ==================== EVENTS ====================
abstract class UserDetailEvent extends Equatable {
  const UserDetailEvent();
  @override
  List<Object?> get props => [];
}

class UserDetailFetchRequested extends UserDetailEvent {
  final String userId;
  const UserDetailFetchRequested(this.userId);
  @override
  List<Object?> get props => [userId];
}

class UserRoleAdded extends UserDetailEvent {
  final String userId;
  final String roleName;
  const UserRoleAdded({required this.userId, required this.roleName});
  @override
  List<Object?> get props => [userId, roleName];
}

class UserRoleRemoved extends UserDetailEvent {
  final String userId;
  final String roleName;
  const UserRoleRemoved({required this.userId, required this.roleName});
  @override
  List<Object?> get props => [userId, roleName];
}

// ==================== STATES ====================
abstract class UserDetailState extends Equatable {
  const UserDetailState();
  @override
  List<Object?> get props => [];
}

class UserDetailInitial extends UserDetailState {}

class UserDetailLoading extends UserDetailState {}

class UserDetailLoaded extends UserDetailState {
  final UserModel user;
  final List<RoleModel> allRoles;
  const UserDetailLoaded({required this.user, required this.allRoles});
  @override
  List<Object?> get props => [user, allRoles];
}

class UserDetailError extends UserDetailState {
  final String message;
  const UserDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class UserDetailActionSuccess extends UserDetailState {
  final String message;
  const UserDetailActionSuccess(this.message);
  @override
  List<Object?> get props => [message];
}
