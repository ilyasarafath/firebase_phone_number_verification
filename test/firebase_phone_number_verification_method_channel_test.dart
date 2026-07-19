import 'package:firebase_phone_number_verification/firebase_phone_number_verification.dart';
import 'package:firebase_phone_number_verification/firebase_phone_number_verification_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelFirebasePhoneNumberVerification();
  const channel = MethodChannel('firebase_phone_number_verification');

  final log = <MethodCall>[];

  void setHandler(Future<Object?>? Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) {
      log.add(call);
      return handler(call);
    });
  }

  setUp(log.clear);

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('enableTestSession passes the testNumberId', () async {
    setHandler((call) async => null);

    await platform.enableTestSession('my-test-id');

    expect(log, hasLength(1));
    expect(log.single.method, 'enableTestSession');
    expect(log.single.arguments, {'testNumberId': 'my-test-id'});
  });

  test('getVerificationSupportInfo parses results', () async {
    setHandler((call) async => [
          {
            'simSlot': 0,
            'carrierId': 'TestCarrier',
            'reason': 0,
            'isSupported': true,
          },
          {
            'simSlot': 1,
            'carrierId': 'OtherCarrier',
            'reason': 2,
            'isSupported': false,
          },
        ]);

    final results = await platform.getVerificationSupportInfo();

    expect(results, hasLength(2));
    expect(results[0].simSlot, 0);
    expect(results[0].carrierId, 'TestCarrier');
    expect(results[0].isSupported, isTrue);
    expect(results[1].simSlot, 1);
    expect(results[1].reason, 2);
    expect(results[1].isSupported, isFalse);
  });

  test('getVerificationSupportInfo passes simSlot when provided', () async {
    setHandler((call) async => []);

    await platform.getVerificationSupportInfo(simSlot: 1);

    expect(log.single.arguments, {'simSlot': 1});
  });

  test('getVerifiedPhoneNumber parses the token result', () async {
    setHandler((call) async => {
          'token': 'jwt-token',
          'phoneNumber': '+10000000000',
          'nonce': 'nonce-value',
          'issuedAtTimestamp': 1700000000,
          'expirationTimestamp': 1700003600,
        });

    final result = await platform.getVerifiedPhoneNumber();

    expect(result.token, 'jwt-token');
    expect(result.phoneNumber, '+10000000000');
    expect(result.nonce, 'nonce-value');
    expect(result.issuedAtTimestamp, 1700000000);
    expect(result.expirationTimestamp, 1700003600);
  });

  test('PlatformException is converted to FirebasePnvException', () async {
    setHandler((call) async {
      throw PlatformException(
        code: 'CARRIER_NOT_SUPPORTED',
        message: 'The carrier is not supported',
      );
    });

    expect(
      () => platform.getVerifiedPhoneNumber(),
      throwsA(
        isA<FirebasePnvException>()
            .having(
              (e) => e.code,
              'code',
              FirebasePnvErrorCode.carrierNotSupported,
            )
            .having(
              (e) => e.message,
              'message',
              'The carrier is not supported',
            ),
      ),
    );
  });
}
