import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_up.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';

/// Reuses AuthState / AuthStatus from auth_bloc.dart.
class SignUpCubit extends Cubit<AuthState> {
  SignUpCubit({required SignUp signUp})
      : _signUp = signUp,
        super(const AuthState());

  final SignUp _signUp;

  Future<void> signUp({
    required String username,
    required String userId,
    required String code,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) async {
    emit(const AuthState(status: AuthStatus.loading));
    final result = await _signUp(
      username: username,
      userId: userId,
      code: code,
      password: password,
      confirmPassword: confirmPassword,
      acceptedTerms: acceptedTerms,
    );
    result.fold(
      (failure) => emit(
          AuthState(status: AuthStatus.failure, message: failure.message)),
      (user) => emit(AuthState(status: AuthStatus.success, user: user)),
    );
  }
}
