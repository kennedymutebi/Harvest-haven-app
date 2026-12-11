import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/widgets/padlock_illustration.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({
    super.key,
    required this.onSuccess,
    required this.onSignUp,
    required this.onForgotPassword,
  });

  final VoidCallback onSuccess;
  final VoidCallback onSignUp;
  final VoidCallback onForgotPassword;

  static const lockAsset = 'assets/images/sign_in_lock.png';

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(SignInSubmitted(
          username: _username.text.trim(),
          password: _password.text,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        if (state.status == AuthStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message ?? 'Something went wrong')),
          );
        } else if (state.status == AuthStatus.success) {
          widget.onSuccess();
        }
      },
      builder: (context, state) {
        return AppScaffold(
          title: 'Sign in',
          showBottomBand: true,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome Back', style: AppText.h1),
                const SizedBox(height: AppDimens.s4),
                Text('Hello there, sign in to continue',
                    style: AppText.paragraphMedium),
                const SizedBox(height: AppDimens.s24),
                const Center(
                  child: AuthIllustration(
                    assetPath: SignInPage.lockAsset,
                    fallbackIcon: Icons.lock_outline_rounded,
                    fallbackWidget: PadlockIllustration(size: 96),
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                AppTextField(
                  controller: _username,
                  hint: 'user name',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, 'Enter your username'),
                ),
                const SizedBox(height: AppDimens.s20),
                AppTextField(
                  controller: _password,
                  hint: 'Password',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      Validators.required(v, 'Enter your password'),
                ),
                const SizedBox(height: AppDimens.s12),
                Align(
                  alignment: Alignment.centerRight,
                  child: AppTextLink(
                    'Forgot your password ?',
                    onPressed: widget.onForgotPassword,
                    style: AppText.link.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                AppButton(
                  label: 'Sign in',
                  isLoading: state.status == AuthStatus.loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppDimens.s20),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppDimens.s8,
                    children: [
                      const Text("Don't have an account?",
                          style: AppText.paragraphMedium),
                      AppTextLink(
                        'Sign Up',
                        onPressed: widget.onSignUp,
                        style: AppText.paragraphMediumBold
                            .copyWith(color: AppColors.primaryDeep),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.s32),
              ],
            ),
          ),
        );
      },
    );
  }
}