import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'firebase_phone_number_verification_method_channel.dart';
import 'src/models.dart';

/// The interface that platform-specific implementations of
/// `firebase_phone_number_verification` must implement.
abstract class FirebasePhoneNumberVerificationPlatform
    extends PlatformInterface {
  /// Constructs a FirebasePhoneNumberVerificationPlatform.
  FirebasePhoneNumberVerificationPlatform() : super(token: _token);

  static final Object _token = Object();

  static FirebasePhoneNumberVerificationPlatform _instance =
      MethodChannelFirebasePhoneNumberVerification();

  /// The default instance of [FirebasePhoneNumberVerificationPlatform] to use.
  ///
  /// Defaults to [MethodChannelFirebasePhoneNumberVerification].
  static FirebasePhoneNumberVerificationPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends
  /// [FirebasePhoneNumberVerificationPlatform] when they register themselves.
  static set instance(FirebasePhoneNumberVerificationPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Enables a test session using a test number ID generated in the
  /// Firebase console.
  Future<void> enableTestSession(String testNumberId) {
    throw UnimplementedError('enableTestSession() has not been implemented.');
  }

  /// Checks whether Firebase PNV is supported, per SIM slot.
  Future<List<VerificationSupportResult>> getVerificationSupportInfo({
    int? simSlot,
  }) {
    throw UnimplementedError(
      'getVerificationSupportInfo() has not been implemented.',
    );
  }

  /// Runs the end-to-end verification flow and returns the verified phone
  /// number and signed token.
  Future<VerifiedPhoneNumberResult> getVerifiedPhoneNumber() {
    throw UnimplementedError(
      'getVerifiedPhoneNumber() has not been implemented.',
    );
  }
}
