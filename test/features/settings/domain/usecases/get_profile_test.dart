import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/settings/domain/entities/profile.dart';
import 'package:harvest_haven_mobile/features/settings/domain/usecases/get_profile.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockSettingsRepository repo;
  late GetProfile usecase;

  const profile = Profile(customerId: 'AMT0989', fullName: 'Mutebi Kennedy');

  setUp(() {
    repo = MockSettingsRepository();
    usecase = GetProfile(repo);
  });

  test('delegates to SettingsRepository.getProfile', () async {
    when(() => repo.getProfile()).thenAnswer((_) async => const Right(profile));

    final result = await usecase();

    expect(result, const Right<Failure, Profile>(profile));
    verify(() => repo.getProfile()).called(1);
  });
}
