import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/get_profile.dart';

class ProfileAvatarState extends Equatable {
  const ProfileAvatarState({this.avatarId, this.fullName});

  final String? avatarId;
  final String? fullName;

  bool get isRemoteUrl {
    final v = avatarId;
    return v != null && (v.startsWith('http://') || v.startsWith('https://'));
  }

  @override
  List<Object?> get props => [avatarId, fullName];
}

/// Shared cubit keeping the member's profile photo/avatar synchronized
/// between Settings and the top-right `AvatarBellHeader` across all screens.
class ProfileAvatarCubit extends Cubit<ProfileAvatarState> {
  ProfileAvatarCubit({required GetProfile getProfile})
      : _getProfile = getProfile,
        super(const ProfileAvatarState());

  final GetProfile _getProfile;

  Future<void> refresh() async {
    try {
      final result = await _getProfile();
      result.fold(
        (_) {},
        (profile) {
          if (!isClosed) {
            emit(
              ProfileAvatarState(
                avatarId: profile.avatarId,
                fullName: profile.fullName,
              ),
            );
          }
        },
      );
    } catch (_) {
      // Fail-safe: never disrupt navigation if profile fetch fails.
    }
  }

  void updateFromProfile(Profile profile) {
    if (!isClosed) {
      emit(
        ProfileAvatarState(
          avatarId: profile.avatarId,
          fullName: profile.fullName,
        ),
      );
    }
  }

  void reset() {
    if (!isClosed) {
      emit(const ProfileAvatarState());
    }
  }
}
