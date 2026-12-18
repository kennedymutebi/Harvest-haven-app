import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/sign_up.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/widgets/terms_checkbox.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
    required this.onSuccess,
    required this.onSignIn,
    this.onTermsTap,
  });

  final VoidCallback onSuccess;
  final VoidCallback onSignIn;
  final VoidCallback? onTermsTap;

  static const phoneAsset = 'assets/images/sign_up_phone.png';

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _userId = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _accepted = false;
  String? _termsError;

  @override
  void dispose() {
    _username.dispose();
    _userId.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() => _termsError =
        _accepted ? null : 'Accept the Terms and Conditions to continue');
    if (!formOk || !_accepted) return;

    context.read<SignUpCubit>().signUp(
          username: _username.text.trim(),
          userId: _userId.text.trim(),
          code: _code.text.trim(),
          password: _password.text,
          confirmPassword: _confirm.text,
          acceptedTerms: _accepted,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpCubit, AuthState>(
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
          title: 'Sign up',
          showWave: true,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome to us,', style: AppText.h1),
                const SizedBox(height: AppDimens.s4),
                const Text('Hello there, create New account',
                    style: AppText.paragraphMedium),
                const SizedBox(height: AppDimens.s24),
                const Center(
                  child: AuthIllustration(
                    assetPath: SignUpPage.phoneAsset,
                    fallbackIcon: Icons.phone_iphone_rounded,
                    circleColor: Color(0xFFF0F0F8), // ESTIMATED
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                AppTextField(
                  controller: _username,
                  hint: 'username given by admin',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(
                      v, 'Enter the username given by admin'),
                ),
                const SizedBox(height: AppDimens.s20),
                AppTextField(
                  controller: _userId,
                  hint: 'user ID given by admin',
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(
                      v, 'Enter the user ID given by admin'),
                ),
                const SizedBox(height: AppDimens.s20),
                AppTextField(
                  key: const Key('sign_up_code_field'),
                  controller: _code,
                  hint: 'activation code given by admin',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.required(
                      v, 'Enter the activation code given by admin'),
                ),
                const SizedBox(height: AppDimens.s20),
                AppTextField(
                  controller: _password,
                  hint: 'Password',
                  isPassword: true,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      Validators.required(v, 'Enter a password') ??
                      Validators.minLength(
                          v,
                          SignUp.minPasswordLength,
                          'Password must be at least '
                          '${SignUp.minPasswordLength} characters'),
                ),
                const SizedBox(height: AppDimens.s20),
                AppTextField(
                  controller: _confirm,
                  hint: 'confirm password',
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: (v) => Validators.matches(
                      v, _password.text, 'Passwords do not match'),
                ),
                const SizedBox(height: AppDimens.s20),
                TermsCheckbox(
                  value: _accepted,
                  errorText: _termsError,
                  onChanged: (v) => setState(() {
                    _accepted = v;
                    if (v) _termsError = null;
                  }),
                  onTermsTap: widget.onTermsTap ?? () {},
                ),
                const SizedBox(height: AppDimens.s20),
                AppButton(
                  label: 'Sign up',
                  isLoading: state.status == AuthStatus.loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: AppDimens.s16),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppDimens.s8,
                    children: [
                      const Text('Have an account?',
                          style: AppText.paragraphMedium),
                      AppTextLink(
                        'Sign In',
                        onPressed: widget.onSignIn,
                        style: AppText.paragraphMediumBold
                            .copyWith(color: AppColors.primaryDeep),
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
