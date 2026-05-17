import 'package:equatable/equatable.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';

// ==================== EVENTS ====================
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String fullName;
  final String password;
  const AuthRegisterRequested({
    required this.email,
    required this.fullName,
    required this.password,
  });
  @override
  List<Object?> get props => [email, fullName, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthProfileUpdateRequested extends AuthEvent {
  final String fullName;
  const AuthProfileUpdateRequested({required this.fullName});
  @override
  List<Object?> get props => [fullName];
}

class AuthChangePasswordRequested extends AuthEvent {
  final String currentPassword;
  final String newPassword;
  const AuthChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class AuthProfileFetchRequested extends AuthEvent {}

// ==================== STATES ====================
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  const AuthAuthenticated({required this.user});
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}

class AuthRegistered extends AuthState {}

class AuthProfileUpdated extends AuthState {
  final String message;
  const AuthProfileUpdated({required this.message});
  @override
  List<Object?> get props => [message];
}

class AuthPasswordChanged extends AuthState {
  final String message;
  const AuthPasswordChanged({required this.message});
  @override
  List<Object?> get props => [message];
}
