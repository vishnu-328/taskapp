import 'package:bloc/bloc.dart';
import 'package:frontend/features/auth/repository/auth_local_repository.dart';
import 'package:frontend/features/auth/repository/auth_remote_repository.dart';
import 'package:frontend/models/user_model.dart';
import 'package:frontend/services/sp_service.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  final authRepository = AuthRemoteRepository();
  final authLocalRepository = AuthLocalRepository();
  final spService = SpService();

  Future signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      emit(AuthLoading());
      final userModel = await authRepository.signUp(
        name: name,
        email: email,
        password: password,
      );
      if (userModel.token.isEmpty) {
        await spService.setToken(userModel.token);
      }
      emit(AuthSignUp());
    } catch (e) {
      emit(AuthError(error: e.toString()));
    }
  }

  Future login({required String email, required String password}) async {
    try {
      emit(AuthLoading());
      final userModel = await authRepository.login(
        email: email,
        password: password,
      );
      if (userModel.token.isNotEmpty) {
        await spService.setToken(userModel.token);
      }

      await authLocalRepository.insertUser(userModel);

      emit(AuthLoggedIn(userModel));
    } catch (e) {
      emit(AuthError(error: e.toString()));
    }
  }

  Future getUserData() async {
    try {
      emit(AuthLoading());
      final userModel = await authRepository.getUserData();
      if (userModel != null) {
        await authLocalRepository.insertUser(userModel);
        emit(AuthLoggedIn(userModel));
      } else {
        emit(AuthInitial());
      }
    } catch (e) {
      emit(AuthError(error: e.toString()));
    }
  }
}
