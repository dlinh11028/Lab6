import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:role_based_auth_app/domain/repositories/user_repository.dart';
import 'package:role_based_auth_app/presentation/blocs/user_detail/user_detail_event_state.dart';

class UserDetailBloc extends Bloc<UserDetailEvent, UserDetailState> {
  final UserRepository _userRepository;

  UserDetailBloc(this._userRepository) : super(UserDetailInitial()) {
    on<UserDetailFetchRequested>(_onFetchRequested);
    on<UserRoleAdded>(_onRoleAdded);
    on<UserRoleRemoved>(_onRoleRemoved);
  }

  Future<void> _onFetchRequested(UserDetailFetchRequested event, Emitter<UserDetailState> emit) async {
    emit(UserDetailLoading());
    try {
      final results = await Future.wait([
        _userRepository.getUserById(event.userId),
        _userRepository.getRoles(),
      ]);
      final user = results[0];
      final roles = results[1];
      emit(UserDetailLoaded(user: user as dynamic, allRoles: roles as dynamic));
    } catch (e) {
      emit(UserDetailError(e.toString()));
    }
  }

  Future<void> _onRoleAdded(UserRoleAdded event, Emitter<UserDetailState> emit) async {
    try {
      await _userRepository.addRoleToUser(event.userId, event.roleName);
      emit(const UserDetailActionSuccess('Gán vai trò thành công'));
      add(UserDetailFetchRequested(event.userId));
    } catch (e) {
      emit(UserDetailError(e.toString()));
    }
  }

  Future<void> _onRoleRemoved(UserRoleRemoved event, Emitter<UserDetailState> emit) async {
    try {
      await _userRepository.removeRoleFromUser(event.userId, event.roleName);
      emit(const UserDetailActionSuccess('Xóa vai trò thành công'));
      add(UserDetailFetchRequested(event.userId));
    } catch (e) {
      emit(UserDetailError(e.toString()));
    }
  }
}
