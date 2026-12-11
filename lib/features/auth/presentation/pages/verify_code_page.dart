import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/app_scaffold.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/features/auth/domain/usecases/verify_reset_code.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/auth_bloc.dart'
    show AuthStatus;
import 'package:harvest_haven_mobile/features/auth/presentation/bloc/forgot_password_cubit.dart';

class VerifyCodePage extends StatefulWidget {
  const VerifyCodePage({
    super.key,
    required this.onVerified,
    required this.onChangeContact,
  });

  final VoidCallback onVerified;
  final VoidCallback onChangeContact;

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ForgotPasswordCubit>().verifyCode(_code.text.trim());
  }

  String? _validateCode(String? value) {
    final text = (value ?? '').trim();
    return text.length == VerifyResetCode.codeLength
        ? null
        : 'Enter the ${VerifyResetCode.codeLength}-digit code';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
      listenWhen: (prev, curr) =>
          prev.status != curr.status || prev.step != curr.step,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent == false) return;

        final messenger = ScaffoldMessenger.of(context);
        if (state.status == AuthStatus.failure) {
          messenger.showSnackBar(
              SnackBar(content: Text(state.message ?? 'Something went wrong')));
        } else if (state.status == AuthStatus.success) {
          if (state.step == ResetStep.codeVerified) {
            widget.onVerified();
          } else if (state.message != null) {
            messenger.showSnackBar(SnackBar(content: Text(state.message!)));
          }
        }
      },
      builder: (context, state) {
        final loading = state.status == AuthStatus.loading;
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
                      Text('Type a code',
                          style: AppText.link
                              .copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppDimens.s8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _code,
                              hint: '4-digit code',
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(
                                    VerifyResetCode.codeLength),
                              ],
                              validator: _validateCode,
                            ),
                          ),
                          const SizedBox(width: AppDimens.s12),
                          AppButton(
                            label: 'Resend',
                            width: 100,
                            solidColor: AppColors.primaryDark,
                            onPressed: loading
                                ? null
                                : () => context
                                    .read<ForgotPasswordCubit>()
                                    .resendCode(),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimens.s16),
                      Text('We sent a code to verify your email',
                          style: AppText.paragraphMedium
                              .copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: AppDimens.s4),
                      Text(
                        state.email,
                        style: AppText.paragraphMediumBold
                            .copyWith(color: AppColors.link),
                      ),
                      const SizedBox(height: AppDimens.s12),
                      Text(
                        'This code will expire 10 minutes after this '
                        "message. If you don't get a message, tap Resend.",
                        style: AppText.paragraphMedium
                            .copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppDimens.s16),
                      AppButton(
                        label: 'Change Password',
                        isLoading: loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AppTextLink(
                    'Change your phone number',
                    onPressed: widget.onChangeContact,
                    style: AppText.link.copyWith(color: AppColors.link),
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