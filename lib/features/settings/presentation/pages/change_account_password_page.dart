import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';
import 'package:harvest_haven_mobile/core/widgets/app_card.dart';
import 'package:harvest_haven_mobile/core/widgets/app_text_field.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/change_account_password.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';

/// Authenticated In-App Change Password screen matching Figma
/// `Group 12350.png` (white surface, 3 password fields inside an elevated card,
/// submit button disabled until the form is valid).
class ChangeAccountPasswordPage extends StatefulWidget {
  const ChangeAccountPasswordPage({
    super.key,
    required this.onChanged,
    this.onBack,
  });

  final VoidCallback onChanged;
  final VoidCallback? onBack;

  @override
  State<ChangeAccountPasswordPage> createState() =>
      _ChangeAccountPasswordPageState();
}

class _ChangeAccountPasswordPageState extends State<ChangeAccountPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirm = TextEditingController();

  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _current.addListener(_recomputeValidity);
    _newPassword.addListener(_recomputeValidity);
    _confirm.addListener(_recomputeValidity);
  }

  @override
  void dispose() {
    _current
      ..removeListener(_recomputeValidity)
      ..dispose();
    _newPassword
      ..removeListener(_recomputeValidity)
      ..dispose();
    _confirm
      ..removeListener(_recomputeValidity)
      ..dispose();
    super.dispose();
  }

  void _recomputeValidity() {
    final valid = _validateCurrent(_current.text) == null &&
        _validateNew(_newPassword.text) == null &&
        _validateConfirm(_confirm.text) == null;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  String? _validateCurrent(String? value) =>
      Validators.required(value, 'Enter your recent password');

  String? _validateNew(String? value) =>
      Validators.required(value, 'Enter a new password') ??
      Validators.minLength(
        value,
        ChangeAccountPassword.minPasswordLength,
        'Password must be at least '
        '${ChangeAccountPassword.minPasswordLength} characters',
      );

  String? _validateConfirm(String? value) =>
      Validators.required(value, 'Confirm your new password') ??
      Validators.matches(
        value,
        _newPassword.text,
        'Passwords do not match',
      );

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<SettingsBloc>().add(
          AccountPasswordChangeRequested(
            currentPassword: _current.text,
            newPassword: _newPassword.text,
            confirmPassword: _confirm.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<SettingsBloc, SettingsState>(
        listenWhen: (prev, curr) => prev.passwordStatus != curr.passwordStatus,
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent == false) return;
          final bloc = context.read<SettingsBloc>();

          if (state.passwordStatus == ViewStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Something went wrong')),
            );
            bloc.add(const PasswordChangeStatusCleared());
          } else if (state.passwordStatus == ViewStatus.success) {
            final messenger = ScaffoldMessenger.of(context);
            bloc.add(const PasswordChangeStatusCleared());
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  state.message ?? 'Password changed successfully',
                ),
              ),
            );
            widget.onChanged();
          }
        },
        builder: (context, state) {
          final loading = state.passwordStatus == ViewStatus.loading;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.s24,
              AppDimens.s16,
              AppDimens.s24,
              AppDimens.s24,
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeader(
                    title: 'Change password',
                    onBack: widget.onBack,
                  ),
                  const SizedBox(height: AppDimens.s24),
                  AppCard(
                    padding: const EdgeInsets.all(AppDimens.summaryPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          key: const Key('recent_password_field'),
                          controller: _current,
                          label: 'Recent password',
                          hint: 'Recent password',
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: _validateCurrent,
                        ),
                        const SizedBox(height: AppDimens.s16),
                        AppTextField(
                          key: const Key('new_password_field'),
                          controller: _newPassword,
                          label: 'New password',
                          hint: 'New password',
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: _validateNew,
                        ),
                        const SizedBox(height: AppDimens.s16),
                        AppTextField(
                          key: const Key('confirm_password_field'),
                          controller: _confirm,
                          label: 'Confirm password',
                          hint: 'Confirm new password',
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: _validateConfirm,
                        ),
                        const SizedBox(height: AppDimens.s32),
                        AppButton(
                          key: const Key('change_account_password_submit'),
                          label: 'Change password',
                          disabledColor: AppColors.inactive,
                          isLoading: loading,
                          onPressed: _isFormValid ? _submit : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
