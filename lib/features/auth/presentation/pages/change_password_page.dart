import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/change_password.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart'
    show AuthStatus;
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, required this.onChanged});

  final VoidCallback onChanged;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _newPassword.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordCubit>().changePassword(
          newPassword: _newPassword.text,
          confirmPassword: _confirm.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.step != curr.step,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent == false) return;

        if (state.status == AuthStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? 'Something went wrong')),
          );
        } else if (state.status == AuthStatus.success &&
            state.step == ResetStep.passwordChanged) {
          widget.onChanged();
        }
      },
      builder: (context, state) {
        return AppScaffold(
          title: 'Change password',
          showWave: true,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _newPassword,
                        label: 'Type your new password',
                        hint: 'New password',
                        isPassword: true,
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            Validators.required(v, 'Enter a new password') ??
                            Validators.minLength(
                                v,
                                ChangePassword.minPasswordLength,
                                'Password must be at least '
                                '${ChangePassword.minPasswordLength} characters'),
                      ),
                      const SizedBox(height: AppDimens.s16),
                      AppTextField(
                        controller: _confirm,
                        label: 'Confirm password',
                        hint: 'Confirm password',
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.matches(
                            v, _newPassword.text, 'Passwords do not match'),
                      ),
                      const SizedBox(height: AppDimens.s24),
                      AppButton(
                        label: 'Change Password',
                        isLoading: state.status == AuthStatus.loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 120), // room for the wave
              ],
            ),
          ),
        );
      },
    );
  }
}