import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Apple/Google accounts have no password', () {
    final social = AuthUser.fromJson({'id': 5, 'email': 'a@b.kz', 'has_password': false});
    expect(social.hasPassword, isFalse);
  });

  test('older server without the field means a password account', () {
    final user = AuthUser.fromJson({'id': 5, 'email': 'a@b.kz'});
    expect(user.hasPassword, isTrue);
    expect(AuthUser.fromJson(user.toJson()).hasPassword, isTrue);
  });
}
