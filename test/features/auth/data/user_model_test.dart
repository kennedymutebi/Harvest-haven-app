import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';

void main() {
  test('fromJson reads token, refresh, membership_id and nested user', () {
    final model = UserModel.fromJson({
      'token': 'abc',
      'access': 'abc',
      'refresh': 'ref-xyz',
      'user': {
        'id': 7,
        'membership_id': 'MEM007',
        'username': 'member7',
        'full_name': 'Member Seven',
        'role': 'member',
      },
    });

    expect(model.id, '7');
    expect(model.membershipId, 'MEM007');
    expect(model.username, 'member7');
    expect(model.fullName, 'Member Seven');
    expect(model.token, 'abc');
    expect(model.refreshToken, 'ref-xyz');
  });

  test('fromJson falls back to access when token is absent', () {
    final model = UserModel.fromJson({
      'access': 'acc-only',
      'user': {'id': '9', 'username': 'u9'},
    });

    expect(model.token, 'acc-only');
    expect(model.fullName, 'u9');
    expect(model.refreshToken, isNull);
  });
}
