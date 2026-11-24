import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/di/injection.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/change_password_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/password_changed_page.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/verify_code_page.dart';

/// Opens the 4 reset pages with ONE shared cubit.
/// Temporary: when go_router is added, this becomes routes.
class ForgotPasswordFlow {
  ForgotPasswordFlow._();

  /// Name of the Sign in route (set in main.dart); the flow returns to it.
  static const signInRouteName = 'sign_in';

  static void start(BuildContext context) {
    final cubit = sl<ForgotPasswordCubit>();
    _push(
      context,
      cubit,
      (ctx) => ForgotPasswordPage(onCodeSent: () => _verify(ctx, cubit)),
    ).then((_) => cubit.close());
  }

  static void _verify(BuildContext context, ForgotPasswordCubit cubit) {
    _push(
      context,
      cubit,
      (ctx) => VerifyCodePage(
        onVerified: () => _change(ctx, cubit),
        onChangeContact: () => Navigator.of(ctx).pop(),
      ),
    );
  }

  static void _change(BuildContext context, ForgotPasswordCubit cubit) {
    _push(
      context,
      cubit,
      (ctx) => ChangePasswordPage(onChanged: () => _done(ctx, cubit)),
    );
  }

  static void _done(BuildContext context, ForgotPasswordCubit cubit) {
    _push(
      context,
      cubit,
      (ctx) => PasswordChangedPage(
        onDone: () => Navigator.of(ctx).popUntil(
          (route) => route.settings.name == signInRouteName,
        ),
      ),
    );
  }

  static Future<void> _push(
    BuildContext context,
    ForgotPasswordCubit cubit,
    WidgetBuilder page,
  ) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: Builder(builder: page),
        ),
      ),
    );
  }
}