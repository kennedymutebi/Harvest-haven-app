import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/features/auth/data/models/user_model.dart';

void main() {
  test('fromJson reads token and nested user', () {
    final model = UserModel.fromJson({
      'token': 'abc',
      'user': {'id': 7, 'username': 'kennedy', 'full_name': 'Mutebi Kennedy'},
    });

    expect(model.id, '7');
    expect(model.username, 'kennedy');
    expect(model.fullName, 'Mutebi Kennedy');
    expect(model.token, 'abc');
  });
}