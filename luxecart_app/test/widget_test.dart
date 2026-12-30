import 'package:luxecart/widgets/auth_form.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email validation', () {
    expect(emailField('a@b.com'), isNull);
    expect(emailField('wrong'), isNotNull);
  });
}
