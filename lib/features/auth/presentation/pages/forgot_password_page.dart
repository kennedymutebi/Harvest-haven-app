import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart'
    show AuthStatus;
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.onCodeSent});

  final VoidCallback onCodeSent;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _userId = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _userId.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordCubit>().requestCode(
          userId: _userId.text.trim(),
          email: _email.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.step != curr.step,
      listener: (context, state) {
        // Pages lower in the stack also hear the cubit; ignore them.
        if (ModalRoute.of(context)?.isCurrent == false) return;

        if (state.status == AuthStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? 'Something went wrong')),
          );
        } else if (state.status == AuthStatus.success &&
            state.step == ResetStep.codeSent) {
          widget.onCodeSent();
        }
      },
      builder: (context, state) {
        return AppScaffold(
          title: 'Forgot password',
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
                        controller: _userId,
                        label: 'Type your User ID',
                        hint: 'e.g. IM077',
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            Validators.required(v, 'Enter your user ID'),
                      ),
                      const SizedBox(height: AppDimens.s16),
                      AppTextField(
                        controller: _email,
                        label: 'Type your Email',
                        hint: 'name@example.com',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.email(
                            v, 'Enter a valid email address'),
                      ),
                      const SizedBox(height: AppDimens.s16),
                      const Text(
                        'We will send you a code to verify your email',
                        style: AppText.paragraphMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.s20),
                AppButton(
                  label: 'Send',
                  isLoading: state.status == AuthStatus.loading,
                  onPressed: _submit,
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