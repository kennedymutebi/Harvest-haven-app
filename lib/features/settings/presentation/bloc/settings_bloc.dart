import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/change_account_password.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/get_profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_avatar.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_language.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/upload_profile_photo.dart';
import 'package:harvest_haven_mobile/features/settings/presentation/bloc/profile_avatar_cubit.dart';

// ---------- events ----------
sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class SettingsRequested extends SettingsEvent {
  const SettingsRequested();
}

class AvatarUpdateRequested extends SettingsEvent {
  const AvatarUpdateRequested(this.avatarId);
  final String avatarId;

  @override
  List<Object?> get props => [avatarId];
}

class AvatarPhotoUploadRequested extends SettingsEvent {
  const AvatarPhotoUploadRequested({
    required this.bytes,
    required this.filename,
  });

  final List<int> bytes;
  final String filename;

  @override
  List<Object?> get props => [bytes, filename];
}

class LanguageChanged extends SettingsEvent {
  const LanguageChanged(this.language);
  final String language;

  @override
  List<Object?> get props => [language];
}

class AccountPasswordChangeRequested extends SettingsEvent {
  const AccountPasswordChangeRequested({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  @override
  List<Object?> get props => [currentPassword, newPassword, confirmPassword];
}

class PasswordChangeStatusCleared extends SettingsEvent {
  const PasswordChangeStatusCleared();
}

// ---------- state ----------
class SettingsState extends Equatable {
  const SettingsState({
    this.status = ViewStatus.initial,
    this.profile,
    this.avatarStatus = ViewStatus.initial,
    this.passwordStatus = ViewStatus.initial,
    this.message,
  });

  final ViewStatus status;
  final Profile? profile;
  final ViewStatus avatarStatus;
  final ViewStatus passwordStatus;
  final String? message;

  /// [message] is not carried forward so stale errors/notices clear.
  SettingsState copyWith({
    ViewStatus? status,
    Profile? profile,
    ViewStatus? avatarStatus,
    ViewStatus? passwordStatus,
    String? message,
  }) =>
      SettingsState(
        status: status ?? this.status,
        profile: profile ?? this.profile,
        avatarStatus: avatarStatus ?? this.avatarStatus,
        passwordStatus: passwordStatus ?? this.passwordStatus,
        message: message,
      );

  @override
  List<Object?> get props => [
        status,
        profile,
        avatarStatus,
        passwordStatus,
        message,
      ];
}

// ---------- bloc ----------
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({
    required GetProfile getProfile,
    required UpdateAvatar updateAvatar,
    required ChangeAccountPassword changeAccountPassword,
    UpdateLanguage? updateLanguage,
    UploadProfilePhoto? uploadProfilePhoto,
    ProfileAvatarCubit? profileAvatarCubit,
  })  : _getProfile = getProfile,
        _updateAvatar = updateAvatar,
        _changeAccountPassword = changeAccountPassword,
        _updateLanguage = updateLanguage,
        _uploadProfilePhoto = uploadProfilePhoto,
        _profileAvatarCubit = profileAvatarCubit,
        super(const SettingsState()) {
    on<SettingsRequested>(_onSettingsRequested);
    on<AvatarUpdateRequested>(_onAvatarUpdateRequested);
    on<AvatarPhotoUploadRequested>(_onAvatarPhotoUploadRequested);
    on<LanguageChanged>(_onLanguageChanged);
    on<AccountPasswordChangeRequested>(_onPasswordChangeRequested);
    on<PasswordChangeStatusCleared>(_onPasswordStatusCleared);
  }

  final GetProfile _getProfile;
  final UpdateAvatar _updateAvatar;
  final ChangeAccountPassword _changeAccountPassword;
  final UpdateLanguage? _updateLanguage;
  final UploadProfilePhoto? _uploadProfilePhoto;
  final ProfileAvatarCubit? _profileAvatarCubit;

  Future<void> _onSettingsRequested(
    SettingsRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(status: ViewStatus.loading));
    final result = await _getProfile();
    result.fold(
      (failure) => emit(
        state.copyWith(status: ViewStatus.failure, message: failure.message),
      ),
      (profile) {
        _profileAvatarCubit?.updateFromProfile(profile);
        emit(
          state.copyWith(status: ViewStatus.success, profile: profile),
        );
      },
    );
  }

  Future<void> _onAvatarUpdateRequested(
    AvatarUpdateRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(avatarStatus: ViewStatus.loading));
    final result = await _updateAvatar(event.avatarId);
    result.fold(
      (failure) => emit(
        state.copyWith(
          avatarStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (profile) {
        _profileAvatarCubit?.updateFromProfile(profile);
        emit(
          state.copyWith(
            avatarStatus: ViewStatus.success,
            profile: profile,
            message: 'Profile avatar updated',
          ),
        );
      },
    );
  }

  Future<void> _onAvatarPhotoUploadRequested(
    AvatarPhotoUploadRequested event,
    Emitter<SettingsState> emit,
  ) async {
    final uploader = _uploadProfilePhoto;
    if (uploader == null) {
      emit(
        state.copyWith(
          avatarStatus: ViewStatus.failure,
          message: 'Photo upload is not configured.',
        ),
      );
      return;
    }
    emit(state.copyWith(avatarStatus: ViewStatus.loading));
    final result = await uploader(
      bytes: event.bytes,
      filename: event.filename,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          avatarStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (profile) {
        _profileAvatarCubit?.updateFromProfile(profile);
        emit(
          state.copyWith(
            avatarStatus: ViewStatus.success,
            profile: profile,
            message: 'Profile photo updated',
          ),
        );
      },
    );
  }

  Future<void> _onLanguageChanged(
    LanguageChanged event,
    Emitter<SettingsState> emit,
  ) async {
    final current = state.profile;
    if (current == null) return;
    final useCase = _updateLanguage;
    if (useCase == null) {
      emit(
        state.copyWith(
          profile: current.copyWith(language: event.language),
          message: 'Language set to ${event.language}',
        ),
      );
      return;
    }
    final result = await useCase(event.language);
    result.fold(
      (failure) => emit(state.copyWith(message: failure.message)),
      (profile) => emit(
        state.copyWith(
          profile: profile,
          message: 'Language set to ${profile.language}',
        ),
      ),
    );
  }

  Future<void> _onPasswordChangeRequested(
    AccountPasswordChangeRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(passwordStatus: ViewStatus.loading));
    final result = await _changeAccountPassword(
      currentPassword: event.currentPassword,
      newPassword: event.newPassword,
      confirmPassword: event.confirmPassword,
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          passwordStatus: ViewStatus.failure,
          message: failure.message,
        ),
      ),
      (_) => emit(
        state.copyWith(
          passwordStatus: ViewStatus.success,
          message: 'Password changed successfully',
        ),
      ),
    );
  }

  void _onPasswordStatusCleared(
    PasswordChangeStatusCleared event,
    Emitter<SettingsState> emit,
  ) {
    emit(state.copyWith(passwordStatus: ViewStatus.initial));
  }
}
