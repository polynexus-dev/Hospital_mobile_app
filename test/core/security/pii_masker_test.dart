import 'package:flutter_test/flutter_test.dart';
import 'package:health192_patient/core/security/pii_masker.dart';

void main() {
  group('PiiMasker', () {
    test('masks 10-digit Indian phone numbers correctly', () {
      expect(PiiMasker.maskPhone('9876543210'), '98*****210');
      expect(PiiMasker.maskPhone(''), '');
    });

    test('masks 12-digit Aadhaar/National ID numbers leaving last 4 visible', () {
      expect(PiiMasker.maskNationalId('123456789012'), 'XXXX-XXXX-9012');
      expect(PiiMasker.maskNationalId('1234 5678 9012'), 'XXXX-XXXX-9012');
      expect(PiiMasker.maskNationalId('123'), '123');
    });

    test('masks email address prefix', () {
      expect(PiiMasker.maskEmail('patient@hospital192.com'), 'p***t@hospital192.com');
      expect(PiiMasker.maskEmail('a@b.com'), 'a*@b.com');
    });
  });
}
