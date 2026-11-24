import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/domain/entities/user.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_in.dart';

// ---------- events ----------
sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class SignInSubmitted extends AuthEvent {
  const SignInSubmitted({required this.username, required this.password});
  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

// ---------- state ----------
enum AuthStatus { initial, loading, success, failure }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.message,
  });

  final AuthStatus status;
  final User? user;
  final String? message;

  @override
  List<Object?> get props => [status, user, message];
}

// ---------- bloc ----------
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required SignIn signIn})
      : _signIn = signIn,
        super(const AuthState()) {
    on<SignInSubmitted>(_onSignInSubmitted);
  }

  final SignIn _signIn;

  Future<void> _onSignInSubmitted(
      SignInSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthState(status: AuthStatus.loading));
    final result =
        await _signIn(username: event.username, password: event.password);
    result.fold(
      (failure) => emit(
          AuthState(status: AuthStatus.failure, message: failure.message)),
      (user) => emit(AuthState(status: AuthStatus.success, user: user)),
    );
  }
}