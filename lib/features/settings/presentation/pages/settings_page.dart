import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/theme/app_dimens.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/theme/text_styles.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/core/widgets/loading_view.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/widgets/profile_avatar_picker.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/widgets/settings_tile.dart';
import 'package:image_picker/image_picker.dart';

typedef PickedPhoto = ({List<int> bytes, String filename});
typedef ProfilePhotoPickerFn = Future<PickedPhoto?> Function(ImageSource source);

/// Settings and Profile screen matching Figma `Setting #1.png`.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onChangePassword,
    this.onBack,
    this.onSignOut,
    this.onPickPhoto,
  });

  final VoidCallback onChangePassword;
  final VoidCallback? onBack;
  final VoidCallback? onSignOut;
  final ProfilePhotoPickerFn? onPickPhoto;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocConsumer<SettingsBloc, SettingsState>(
        listenWhen: (prev, curr) =>
            prev.avatarStatus != curr.avatarStatus ||
            (curr.message != null && curr.message != prev.message),
        listener: (context, state) {
          if (ModalRoute.of(context)?.isCurrent == false) return;
          if (state.message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message!)),
            );
          }
        },
        builder: (context, state) {
          final profile = state.profile;
          final bloc = context.read<SettingsBloc>();

          if (profile == null) {
            if (state.status == ViewStatus.failure) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.s24,
                      AppDimens.s16,
                      AppDimens.s24,
                      AppDimens.s8,
                    ),
                    child: PageHeader(
                      title: 'Settings',
                      showBack: onBack != null,
                      onBack: onBack,
                    ),
                  ),
                  Expanded(
                    child: ErrorView(
                      message: state.message ?? 'Something went wrong',
                      onRetry: () => bloc.add(const SettingsRequested()),
                    ),
                  ),
                ],
              );
            }
            return const LoadingView();
          }

          return RefreshIndicator(
            onRefresh: () async {
              bloc.add(const SettingsRequested());
              await bloc.stream.firstWhere(
                (s) => s.status != ViewStatus.loading,
              );
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppDimens.s24,
                AppDimens.s16,
                AppDimens.s24,
                AppDimens.s24,
              ),
              children: [
                PageHeader(
                  title: 'Settings',
                  showBack: onBack != null,
                  onBack: onBack,
                ),
                const SizedBox(height: AppDimens.s24),
                Center(
                  child: ProfileAvatarPicker(
                    fullName: profile.fullName,
                    avatarId: profile.avatarId,
                    isUpdating: state.avatarStatus == ViewStatus.loading,
                    onEditTap: () => _openAvatarSheet(context, bloc, profile),
                  ),
                ),
                const SizedBox(height: AppDimens.s16),
                Text(
                  profile.fullName,
                  textAlign: TextAlign.center,
                  style: AppText.h3.copyWith(
                    color: AppColors.primaryDeep,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimens.s24),
                SettingsTile(
                  key: const Key('settings_password_tile'),
                  title: 'Password',
                  onTap: onChangePassword,
                ),
                SettingsTile(
                  key: const Key('settings_languages_tile'),
                  title: 'Languages',
                  trailingValue: profile.language,
                  onTap: () => _openLanguageSheet(context, bloc, profile),
                ),
                SettingsTile(
                  key: const Key('settings_app_info_tile'),
                  title: 'App information',
                  onTap: () => _openAppInfoSheet(context),
                ),
                SettingsTile(
                  key: const Key('settings_customer_id_tile'),
                  title: 'Customer ID',
                  trailingValue: profile.customerId,
                  showChevron: false,
                ),
                if (onSignOut != null)
                  SettingsTile(
                    key: const Key('settings_sign_out_tile'),
                    title: 'Sign out',
                    onTap: onSignOut,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickAndUploadPhoto(
    BuildContext context,
    SettingsBloc bloc,
    ImageSource source,
  ) async {
    try {
      final PickedPhoto? picked;
      if (onPickPhoto != null) {
        picked = await onPickPhoto!(source);
      } else {
        final file = await ImagePicker().pickImage(
          source: source,
          maxWidth: 1024,
          imageQuality: 80,
        );
        if (file == null) return;
        final bytes = await file.readAsBytes();
        final name = file.name.isNotEmpty ? file.name : 'avatar.jpg';
        picked = (bytes: bytes, filename: name);
      }
      if (picked == null || picked.bytes.isEmpty) return;
      bloc.add(
        AvatarPhotoUploadRequested(
          bytes: picked.bytes,
          filename: picked.filename,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not select photo')),
        );
      }
    }
  }

  void _openAvatarSheet(
    BuildContext context,
    SettingsBloc bloc,
    Profile profile,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profile Photo', style: AppText.h3),
              const SizedBox(height: AppDimens.s12),
              ListTile(
                key: const Key('avatar_pick_camera'),
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryDeep,
                  ),
                ),
                title: const Text(
                  'Take a Photo',
                  style: AppText.paragraphMediumBold,
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickAndUploadPhoto(context, bloc, ImageSource.camera);
                },
              ),
              ListTile(
                key: const Key('avatar_pick_gallery'),
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryDeep,
                  ),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: AppText.paragraphMediumBold,
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickAndUploadPhoto(context, bloc, ImageSource.gallery);
                },
              ),
              const Divider(height: AppDimens.s24),
              const Text('Or choose a preset avatar', style: AppText.paragraphSmallBold),
              const SizedBox(height: AppDimens.s8),
              for (final preset in ProfileAvatarPicker.presets)
                ListTile(
                  key: Key('avatar_preset_${preset.$1}'),
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: preset.$3,
                    child: Icon(Icons.person, color: preset.$4),
                  ),
                  title: Text(preset.$2, style: AppText.paragraphMediumBold),
                  trailing: profile.avatarId == preset.$1
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primaryDeep,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    bloc.add(AvatarUpdateRequested(preset.$1));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openLanguageSheet(
    BuildContext context,
    SettingsBloc bloc,
    Profile profile,
  ) {
    const languages = ['English', 'Luganda'];
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select Language', style: AppText.h3),
              const SizedBox(height: AppDimens.s12),
              for (final lang in languages)
                ListTile(
                  key: Key('language_option_$lang'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(lang, style: AppText.paragraphMediumBold),
                  trailing: profile.language == lang
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primaryDeep,
                        )
                      : null,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    bloc.add(LanguageChanged(lang));
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAppInfoSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Harvest Haven', style: AppText.h2),
              const SizedBox(height: AppDimens.s4),
              const Text(
                'Twezimbe Development Group savings app.',
                style: AppText.paragraphMedium,
              ),
              const SizedBox(height: AppDimens.s12),
              Text(
                'Version 1.0.0+1 • '
                '${Env.useFakeApi ? 'Development sample data' : 'Live API'}',
                style: AppText.paragraphSmall
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
