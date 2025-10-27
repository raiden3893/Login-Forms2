import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  String _email = "test@javerage.com";
  String _password = "5ecret0";

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    emit(AuthLoading());
    // Simula una llamada de red de 2 segundos
    await Future.delayed(const Duration(seconds: 2));

    if (email == _email && password == _password) {
      emit(Authenticated());
    } else {
      emit(
        AuthFailure("Credenciales inválidas. Por favor, inténtalo de nuevo."),
      );
    }
  }

  void changePassword(String newPassword) {
    _password = newPassword;
  }

  void logout() {
    emit(Unauthenticated());
  }
}
