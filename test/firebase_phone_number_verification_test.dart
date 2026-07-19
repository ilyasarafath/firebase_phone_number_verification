import 'package:firebase_phone_number_verification/firebase_phone_number_verification.dart';
import 'package:firebase_phone_number_verification/firebase_phone_number_verification_method_channel.dart';
import 'package:firebase_phone_number_verification/firebase_phone_number_verification_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFirebasePhoneNumberVerificationPlatform
    with MockPlatformInterfaceMixin
    implements FirebasePhoneNumberVerificationPlatform {
  String? enabledTestNumberId;
  int? requestedSimSlot;

  List<VerificationSupportResult> supportResults = const [
    VerificationSupportResult(
      simSlot: 0,
      carrierId: 'TestCarrier',
      reason: 0,
      isSupported: true,
    ),
  ];

  @override
  Future<void> enableTestSession(String testNumberId) async {
    enabledTestNumberId = testNumberId;
  }

  @override
  Future<List<VerificationSupportResult>> getVerificationSupportInfo({
    int? simSlot,
  }) async {
    requestedSimSlot = simSlot;
    return supportResults;
  }

  @override
  Future<VerifiedPhoneNumberResult> getVerifiedPhoneNumber() async {
    return const VerifiedPhoneNumberResult(
      token: 'test-token',
      phoneNumber: '+10000000000',
      nonce: 'test-nonce',
      issuedAtTimestamp: 1700000000,
      expirationTimestamp: 1700003600,
    );
  }
}

void main() {
  // These tests run on the host, so Platform.isAndroid is false. They verify
  // the platform-agnostic behavior of the public API; platform delegation is
  // covered by the method channel tests.
  final FirebasePhoneNumberVerificationPlatform initialPlatform =
      FirebasePhoneNumberVerificationPlatform.instance;

  test('$MethodChannelFirebasePhoneNumberVerification is the default instance',
      () {
    expect(
      initialPlatform,
      isInstanceOf<MethodChannelFirebasePhoneNumberVerification>(),
    );
  });

  group('on non-Android platforms', () {
    setUp(() {
      FirebasePhoneNumberVerificationPlatform.instance =
          MockFirebasePhoneNumberVerificationPlatform();
    });

    test('isSupported returns false', () async {
      expect(
        await FirebasePhoneNumberVerification.instance.isSupported(),
        isFalse,
      );
    });

    test('getVerificationSupportInfo returns an empty list', () async {
      expect(
        await FirebasePhoneNumberVerification.instance
            .getVerificationSupportInfo(),
        isEmpty,
      );
    });

    test('getVerifiedPhoneNumber throws unsupportedPlatform', () async {
      expect(
        () => FirebasePhoneNumberVerification.instance.getVerifiedPhoneNumber(),
        throwsA(
          isA<FirebasePnvException>().having(
            (e) => e.code,
            'code',
            FirebasePnvErrorCode.unsupportedPlatform,
          ),
        ),
      );
    });

    test('enableTestSession throws unsupportedPlatform', () async {
      expect(
        () => FirebasePhoneNumberVerification.instance
            .enableTestSession('test-id'),
        throwsA(
          isA<FirebasePnvException>().having(
            (e) => e.code,
            'code',
            FirebasePnvErrorCode.unsupportedPlatform,
          ),
        ),
      );
    });
  });

  group('models', () {
    test('VerifiedPhoneNumberResult.fromMap parses all fields', () {
      final result = VerifiedPhoneNumberResult.fromMap(const {
        'token': 'jwt-token',
        'phoneNumber': '+10000000000',
        'nonce': 'nonce-value',
        'issuedAtTimestamp': 1700000000,
        'expirationTimestamp': 1700003600,
      });

      expect(result.token, 'jwt-token');
      expect(result.phoneNumber, '+10000000000');
      expect(result.nonce, 'nonce-value');
      expect(
        result.issuedAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000 * 1000),
      );
      expect(
        result.expiresAt,
        DateTime.fromMillisecondsSinceEpoch(1700003600 * 1000),
      );
    });

    test('VerificationSupportResult.fromMap parses all fields', () {
      final result = VerificationSupportResult.fromMap(const {
        'simSlot': 1,
        'carrierId': 'Carrier',
        'reason': 3,
        'isSupported': false,
      });

      expect(result.simSlot, 1);
      expect(result.carrierId, 'Carrier');
      expect(result.reason, 3);
      expect(result.isSupported, isFalse);
    });

    test('FirebasePnvErrorCode.fromCode maps native codes', () {
      expect(
        FirebasePnvErrorCode.fromCode('CARRIER_NOT_SUPPORTED'),
        FirebasePnvErrorCode.carrierNotSupported,
      );
      expect(
        FirebasePnvErrorCode.fromCode('CREDENTIAL_MANAGER_ERROR'),
        FirebasePnvErrorCode.credentialManagerError,
      );
      expect(
        FirebasePnvErrorCode.fromCode('TEST_SESSION_ALREADY_ENABLED'),
        FirebasePnvErrorCode.testSessionAlreadyEnabled,
      );
      expect(
        FirebasePnvErrorCode.fromCode('something-else'),
        FirebasePnvErrorCode.unknown,
      );
      expect(
        FirebasePnvErrorCode.fromCode(null),
        FirebasePnvErrorCode.unknown,
      );
    });
  });
}
