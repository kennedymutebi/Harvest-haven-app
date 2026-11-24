import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/request_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/verify_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart'
    show AuthStatus;

/// How far the user has got in the reset flow.
enum ResetStep { none, codeSent, codeVerified, passwordChanged }

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = AuthStatus.initial,
    this.step = ResetStep.none,
    this.message,
    this.userId = '',
    this.email = '',
    this.resetToken = '',
  });

  final AuthStatus status;
  final ResetStep step;
  final String? message; // error text, or a notice like "code sent again"
  final String userId;
  final String email;
  final String resetToken;

  /// NOTE: [message] is NOT carried over, so every new state clears it.
  ForgotPasswordState copyWith({
    AuthStatus? status,
    ResetStep? step,
    String? message,
    String? userId,
    String? email,
    String? resetToken,
  }) =>
      ForgotPasswordState(
        status: status ?? this.status,
        step: step ?? this.step,
        message: message,
        userId: userId ?? this.userId,
        email: email ?? this.email,
        resetToken: resetToken ?? this.resetToken,
      );

  @override
  List<Object?> get props =>
      [status, step, message, userId, email, resetToken];
}

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit({
    required RequestResetCode requestResetCode,
    required VerifyResetCode verifyResetCode,
    required ChangePassword changePassword,
  })  : _requestResetCode = requestResetCode,
        _verifyResetCode = verifyResetCode,
        _changePassword = changePassword,
        super(const ForgotPasswordState());

  final RequestResetCode _requestResetCode;
  final VerifyResetCode _verifyResetCode;
  final ChangePassword _changePassword;

  // Each action resets `step` to the previous one when it starts, so the
  // page that waits for the next step always sees a fresh change.

  Future<void> requestCode({
    required String userId,
    required String email,
  }) async {
    emit(state.copyWith(
      status: AuthStatus.loading,
      step: ResetStep.none,
      userId: userId.trim(),
      email: email.trim(),
    ));
    final result = await _requestResetCode(userId: userId, email: email);
    result.fold(
      (f) => emit(
          state.copyWith(status: AuthStatus.failure, message: f.message)),
      (_) => emit(
          state.copyWith(status: AuthStatus.success, step: ResetStep.codeSent)),
    );
  }

  Future<void> resendCode() async {
    emit(state.copyWith(status: AuthStatus.loading));
    final result =
        await _requestResetCode(userId: state.userId, email: state.email);
    result.fold(
      (f) => emit(
          state.copyWith(status: AuthStatus.failure, message: f.message)),
      (_) => emit(state.copyWith(
          status: AuthStatus.success, message: 'A new code has been sent')),
    );
  }

  Future<void> verifyCode(String code) async {
    emit(state.copyWith(status: AuthStatus.loading, step: ResetStep.codeSent));
    final result = await _verifyResetCode(userId: state.userId, code: code);
    result.fold(
      (f) => emit(
          state.copyWith(status: AuthStatus.failure, message: f.message)),
      (token) => emit(state.copyWith(
        status: AuthStatus.success,
        step: ResetStep.codeVerified,
        resetToken: token,
      )),
    );
  }

  Future<void> changePassword({
    required String newPassword,
    required String confirmPassword,
  }) async {
    emit(state.copyWith(
        status: AuthStatus.loading, step: ResetStep.codeVerified));
    final result = await _changePassword(
      resetToken: state.resetToken,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
    result.fold(
      (f) => emit(
          state.copyWith(status: AuthStatus.failure, message: f.message)),
      (_) => emit(state.copyWith(
          status: AuthStatus.success, step: ResetStep.passwordChanged)),
    );
  }
}