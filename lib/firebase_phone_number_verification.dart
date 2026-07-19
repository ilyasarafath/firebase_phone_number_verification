/// A Flutter plugin for Firebase Phone Number Verification (Firebase PNV).
///
/// Firebase PNV verifies the phone number assigned to the SIM in the device
/// directly from the connected carrier with a single tap, without sending
/// an SMS.
///
/// Firebase PNV is currently available on Android only.
library;

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

import 'firebase_phone_number_verification_platform_interface.dart';
import 'src/models.dart';

export 'src/models.dart'
    show
        FirebasePnvErrorCode,
        FirebasePnvException,
        VerificationSupportResult,
        VerifiedPhoneNumberResult;

/// The entry point for Firebase Phone Number Verification.
///
/// Obtain the singleton via [FirebasePhoneNumberVerification.instance]:
///
/// ```dart
/// final fpnv = FirebasePhoneNumberVerification.instance;
///
/// if (await fpnv.isSupported()) {
///   final result = await fpnv.getVerifiedPhoneNumber();
///   print(result.phoneNumber);
///   // Send result.token to your backend and verify it there.
/// } else {
///   // Fall back to SMS OTP verification.
/// }
/// ```
class FirebasePhoneNumberVerification {
  FirebasePhoneNumberVerification._();

  /// The singleton instance of [FirebasePhoneNumberVerification].
  static final FirebasePhoneNumberVerification instance =
      FirebasePhoneNumberVerification._();

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  FirebasePhoneNumberVerificationPlatform get _platform =>
      FirebasePhoneNumberVerificationPlatform.instance;

  /// Enables a test session for local development and testing.
  ///
  /// Generate a test number ID in the Firebase console under
  /// **Security > Phone Verification > Testing**, then pass it here before
  /// calling any other method. While a test session is active, the
  /// verification flow simulates the end-to-end flow with a fake phone
  /// number and does not perform real SIM checks.
  ///
  /// Must be called at most once per app session; calling it again throws a
  /// [FirebasePnvException] with
  /// [FirebasePnvErrorCode.testSessionAlreadyEnabled]. Test number IDs have
  /// a 7-day TTL.
  Future<void> enableTestSession(String testNumberId) {
    _ensureAndroid();
    return _platform.enableTestSession(testNumberId);
  }

  /// Checks whether Firebase PNV is supported for each SIM in the device.
  ///
  /// This is a pre-check that does not require user consent. Pass [simSlot]
  /// (0 or 1) to check a specific SIM slot only.
  ///
  /// On non-Android platforms this returns an empty list.
  Future<List<VerificationSupportResult>> getVerificationSupportInfo({
    int? simSlot,
  }) async {
    if (!_isAndroid) return const [];
    return _platform.getVerificationSupportInfo(simSlot: simSlot);
  }

  /// Returns `true` if at least one SIM in the device supports Firebase PNV.
  ///
  /// Use this on app launch to decide whether to start the Firebase PNV flow
  /// or fall back to another verification method such as SMS OTP. Returns
  /// `false` on non-Android platforms and when the support check fails.
  Future<bool> isSupported() async {
    if (!_isAndroid) return false;
    try {
      final results = await _platform.getVerificationSupportInfo();
      return results.any((result) => result.isSupported);
    } on FirebasePnvException {
      return false;
    }
  }

  /// Initiates the end-to-end phone number verification flow.
  ///
  /// This triggers the system consent UI (via the Android Credential
  /// Manager), contacts the carrier through the Firebase PNV backend, and
  /// returns a [VerifiedPhoneNumberResult] containing the verified phone
  /// number and a signed token.
  ///
  /// Throws a [FirebasePnvException] if verification fails, for example when
  /// the user declines consent ([FirebasePnvErrorCode.credentialManagerError])
  /// or the carrier is not supported
  /// ([FirebasePnvErrorCode.carrierNotSupported]).
  Future<VerifiedPhoneNumberResult> getVerifiedPhoneNumber() {
    _ensureAndroid();
    return _platform.getVerifiedPhoneNumber();
  }

  void _ensureAndroid() {
    if (!_isAndroid) {
      throw const FirebasePnvException(
        code: FirebasePnvErrorCode.unsupportedPlatform,
        message:
            'Firebase Phone Number Verification is only available on Android.',
      );
    }
  }
}
