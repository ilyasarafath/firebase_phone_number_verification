import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'firebase_phone_number_verification_platform_interface.dart';
import 'src/models.dart';

/// An implementation of [FirebasePhoneNumberVerificationPlatform] that uses
/// method channels.
class MethodChannelFirebasePhoneNumberVerification
    extends FirebasePhoneNumberVerificationPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel(
    'firebase_phone_number_verification',
  );

  @override
  Future<void> enableTestSession(String testNumberId) async {
    try {
      await methodChannel.invokeMethod<void>('enableTestSession', {
        'testNumberId': testNumberId,
      });
    } on PlatformException catch (e) {
      throw _toPnvException(e);
    }
  }

  @override
  Future<List<VerificationSupportResult>> getVerificationSupportInfo({
    int? simSlot,
  }) async {
    try {
      final results = await methodChannel.invokeListMethod<Map>(
        'getVerificationSupportInfo',
        {'simSlot': ?simSlot},
      );
      return (results ?? const [])
          .map(VerificationSupportResult.fromMap)
          .toList();
    } on PlatformException catch (e) {
      throw _toPnvException(e);
    }
  }

  @override
  Future<VerifiedPhoneNumberResult> getVerifiedPhoneNumber() async {
    try {
      final result = await methodChannel.invokeMapMethod<dynamic, dynamic>(
        'getVerifiedPhoneNumber',
      );
      if (result == null) {
        throw const FirebasePnvException(
          code: FirebasePnvErrorCode.unknown,
          message: 'Verification returned an empty payload.',
        );
      }
      return VerifiedPhoneNumberResult.fromMap(result);
    } on PlatformException catch (e) {
      throw _toPnvException(e);
    }
  }

  FirebasePnvException _toPnvException(PlatformException e) {
    return FirebasePnvException(
      code: FirebasePnvErrorCode.fromCode(e.code),
      message: e.message,
      details: e.details,
    );
  }
}
