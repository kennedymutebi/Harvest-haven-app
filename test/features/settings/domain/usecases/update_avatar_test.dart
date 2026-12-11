import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/update_avatar.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSettingsRepository repo;
  late UpdateAvatar usecase;

  const updated = Profile(
    customerId: 'AMT0989',
    fullName: 'Mutebi Kennedy',
    avatarId: 'preset_teal',
  );

  setUp(() {
    repo = MockSettingsRepository();
    usecase = UpdateAvatar(repo);
  });

  test('rejects blank avatar id without calling repository', () async {
    final result = await usecase('  ');

    expect(
      result,
      const Left<Failure, Profile>(ValidationFailure('Select an avatar')),
    );
    verifyNever(() => repo.updateAvatar(any()));
  });

  test('delegates valid avatar id to repository', () async {
    when(() => repo.updateAvatar('preset_teal'))
        .thenAnswer((_) async => const Right(updated));

    final result = await usecase(' preset_teal ');

    expect(result, const Right<Failure, Profile>(updated));
    verify(() => repo.updateAvatar('preset_teal')).called(1);
  });
}
