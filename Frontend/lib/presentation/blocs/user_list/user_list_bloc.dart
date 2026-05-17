import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:role_based_auth_app/data/models/user_model.dart';
import 'package:role_based_auth_app/domain/repositories/user_repository.dart';
import 'package:role_based_auth_app/presentation/blocs/user_list/user_list_event_state.dart';

class UserListBloc extends Bloc<UserListEvent, UserListState> {
  final UserRepository _userRepository;

  UserListBloc(this._userRepository) : super(UserListInitial()) {
    on<UserListFetchRequested>(_onFetchRequested);
    on<UserListSearchChanged>(_onSearchChanged);
    on<UserListRoleFilterChanged>(_onRoleFilterChanged);
    on<UserStatusToggled>(_onStatusToggled);
    on<UserDeleted>(_onDeleted);
  }

  Future<void> _onFetchRequested(UserListFetchRequested event, Emitter<UserListState> emit) async {
    emit(UserListLoading());
    try {
      final users = await _userRepository.getUsers();
      emit(UserListLoaded(users: users, filteredUsers: users));
    } catch (e) {
      emit(UserListError(e.toString()));
    }
  }

  void _onSearchChanged(UserListSearchChanged event, Emitter<UserListState> emit) {
    final currentState = state;
    if (currentState is UserListLoaded) {
      final filtered = _applyFilters(currentState.users, event.query, currentState.roleFilter);
      emit(UserListLoaded(
        users: currentState.users,
        filteredUsers: filtered,
        searchQuery: event.query,
        roleFilter: currentState.roleFilter,
      ));
    }
  }

  void _onRoleFilterChanged(UserListRoleFilterChanged event, Emitter<UserListState> emit) {
    final currentState = state;
    if (currentState is UserListLoaded) {
      final filtered = _applyFilters(currentState.users, currentState.searchQuery, event.role);
      emit(UserListLoaded(
        users: currentState.users,
        filteredUsers: filtered,
        searchQuery: currentState.searchQuery,
        roleFilter: event.role,
      ));
    }
  }

  Future<void> _onStatusToggled(UserStatusToggled event, Emitter<UserListState> emit) async {
    try {
      await _userRepository.toggleUserStatus(event.userId);
      emit(const UserListActionSuccess('Cập nhật trạng thái thành công'));
      add(UserListFetchRequested());
    } catch (e) {
      emit(UserListError(e.toString()));
    }
  }

  Future<void> _onDeleted(UserDeleted event, Emitter<UserListState> emit) async {
    try {
      await _userRepository.deleteUser(event.userId);
      emit(const UserListActionSuccess('Xóa người dùng thành công'));
      add(UserListFetchRequested());
    } catch (e) {
      emit(UserListError(e.toString()));
    }
  }

  List<UserModel> _applyFilters(List<UserModel> users, String query, String? role) {
    return users.where((u) {
      final matchesQuery = query.isEmpty ||
          u.fullName.toLowerCase().contains(query.toLowerCase()) ||
          u.email.toLowerCase().contains(query.toLowerCase());
      final matchesRole = role == null || role.isEmpty || u.roles.contains(role);
      return matchesQuery && matchesRole;
    }).toList();
  }
}
