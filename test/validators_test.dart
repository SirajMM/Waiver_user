import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/helper/validators.dart';

void main() {
  group('Validators.isOptionalEmail', () {
    test('SIGNUP-001: empty, null or blank email is accepted', () {
      expect(Validators.isOptionalEmail(value: null), isNull);
      expect(Validators.isOptionalEmail(value: ''), isNull);
      expect(Validators.isOptionalEmail(value: '   '), isNull);
    });

    test('SIGNUP-002: a valid email is accepted', () {
      expect(Validators.isOptionalEmail(value: 'rider@example.com'), isNull);
      expect(Validators.isOptionalEmail(value: ' rider@example.com '), isNull);
    });

    test('SIGNUP-003: a malformed email is rejected', () {
      expect(Validators.isOptionalEmail(value: 'not-an-email'), 'Please enter a valid email');
    });
  });
}
