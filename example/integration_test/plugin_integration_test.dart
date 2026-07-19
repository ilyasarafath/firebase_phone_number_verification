// Integration tests run in a full Flutter application and can interact with
// the host side of the plugin implementation.
//
// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:firebase_phone_number_verification/firebase_phone_number_verification.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('isSupported completes without throwing',
      (WidgetTester tester) async {
    // isSupported never throws; it returns false when the device, carrier,
    // or platform is unsupported or when Firebase is not configured.
    final supported =
        await FirebasePhoneNumberVerification.instance.isSupported();
    expect(supported, isA<bool>());
  });
}
