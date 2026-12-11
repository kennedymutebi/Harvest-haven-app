import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/settings/data/models/profile_model.dart';

void main() {
  test('ProfileModel.fromJson reads all fields accurately', () {
    final model = ProfileModel.fromJson({
      'customer_id': 'AMT0989',
      'full_name': 'Mutebi Kennedy',
      'avatar_url': 'preset_green',
      'language': 'Luganda',
    });

    expect(model.customerId, 'AMT0989');
    expect(model.fullName, 'Mutebi Kennedy');
    expect(model.avatarId, 'preset_green');
    expect(model.language, 'Luganda');
  });

  test('ProfileModel.fromJson defaults language to English', () {
    final model = ProfileModel.fromJson({
      'customer_id': 989,
      'full_name': 'Mutebi Kennedy',
    });

    expect(model.customerId, '989');
    expect(model.avatarId, isNull);
    expect(model.language, 'English');
  });
}
