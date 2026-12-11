import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';
import 'package:harvest_haven_mobile/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockSettingsRemoteDataSource remote;
  late SettingsRepositoryImpl repo;

  const profileModel = ProfileModel(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_green',
  );

  setUp(() {
    remote = MockSettingsRemoteDataSource();
    repo = SettingsRepositoryImpl(remote: remote);
  });

  test('getProfile returns profile on success', () async {
    when(() => remote.getProfile()).thenAnswer((_) async => profileModel);

    final result = await repo.getProfile();

    expect(result, const Right<Failure, Profile>(profileModel));
  });

  test('getProfile maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getProfile())
        .thenThrow(UnimplementedError('pending profile endpoint'));

    final result = await repo.getProfile();

    expect(
      result,
      const Left<Failure, Profile>(ServerFailure('pending profile endpoint')),
    );
  });

  test('updateAvatar returns updated profile on success', () async {
    when(() => remote.updateAvatar('preset_teal'))
        .thenAnswer((_) async => profileModel);

    final result = await repo.updateAvatar('preset_teal');

    expect(result, const Right<Failure, Profile>(profileModel));
  });

  test('changePassword maps UnauthorizedException to UnauthorizedFailure',
      () async {
    when(
      () => remote.changePassword(
        currentPassword: 'old',
        newPassword: 'newpassword',
      ),
    ).thenThrow(const UnauthorizedException('Wrong current password'));

    final result = await repo.changePassword(
      currentPassword: 'old',
      newPassword: 'newpassword',
    );

    expect(
      result,
      const Left<Failure, Unit>(UnauthorizedFailure('Wrong current password')),
    );
  });

  test('changePassword returns unit on success', () async {
    when(
      () => remote.changePassword(
        currentPassword: 'oldpassword',
        newPassword: 'newpassword',
      ),
    ).thenAnswer((_) async {});

    final result = await repo.changePassword(
      currentPassword: 'oldpassword',
      newPassword: 'newpassword',
    );

    expect(result, const Right<Failure, Unit>(unit));
  });
}
