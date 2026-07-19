/// Error codes surfaced by Firebase Phone Number Verification.
///
/// These mirror the status codes of the native Firebase PNV Android SDK
/// (`FirebasePnvStatusCodes`), plus a few plugin-level codes.
enum FirebasePnvErrorCode {
  /// The carrier of the SIM is not supported by Firebase PNV.
  carrierNotSupported,

  /// The digital credential response is invalid.
  invalidDigitalCredentialResponse,

  /// The device integrity check failed.
  integrityCheckFailed,

  /// The preflight check failed.
  preflightCheckFailed,

  /// The API is not supported on this device.
  unsupportedOperation,

  /// The Android Credential Manager threw an error. This also happens when
  /// the user dismisses the consent sheet without approving.
  credentialManagerError,

  /// The test number ID is invalid, expired, or not found.
  invalidTestNumberId,

  /// `enableTestSession` was called more than once on the same session.
  testSessionAlreadyEnabled,

  /// The verification flow was started without a foreground Activity.
  activityContextRequired,

  /// The plugin was not attached to an Android Activity.
  noActivity,

  /// An invalid argument was passed to the plugin.
  invalidArgument,

  /// Firebase PNV is only available on Android.
  unsupportedPlatform,

  /// An unknown error occurred.
  unknown;

  /// Parses a native error code string into a [FirebasePnvErrorCode].
  static FirebasePnvErrorCode fromCode(String? code) {
    switch (code) {
      case 'CARRIER_NOT_SUPPORTED':
        return FirebasePnvErrorCode.carrierNotSupported;
      case 'INVALID_DIGITAL_CREDENTIAL_RESPONSE':
        return FirebasePnvErrorCode.invalidDigitalCredentialResponse;
      case 'INTEGRITY_CHECK_FAILED':
        return FirebasePnvErrorCode.integrityCheckFailed;
      case 'PREFLIGHT_CHECK_FAILED':
        return FirebasePnvErrorCode.preflightCheckFailed;
      case 'UNSUPPORTED_OPERATION':
        return FirebasePnvErrorCode.unsupportedOperation;
      case 'CREDENTIAL_MANAGER_ERROR':
        return FirebasePnvErrorCode.credentialManagerError;
      case 'INVALID_TEST_NUMBER_ID':
        return FirebasePnvErrorCode.invalidTestNumberId;
      case 'TEST_SESSION_ALREADY_ENABLED':
        return FirebasePnvErrorCode.testSessionAlreadyEnabled;
      case 'ACTIVITY_CONTEXT_REQUIRED':
        return FirebasePnvErrorCode.activityContextRequired;
      case 'NO_ACTIVITY':
        return FirebasePnvErrorCode.noActivity;
      case 'INVALID_ARGUMENT':
        return FirebasePnvErrorCode.invalidArgument;
      case 'UNSUPPORTED_PLATFORM':
        return FirebasePnvErrorCode.unsupportedPlatform;
      default:
        return FirebasePnvErrorCode.unknown;
    }
  }
}

/// An exception thrown by Firebase Phone Number Verification.
class FirebasePnvException implements Exception {
  /// Creates a [FirebasePnvException].
  const FirebasePnvException({required this.code, this.message, this.details});

  /// The error code describing the failure.
  final FirebasePnvErrorCode code;

  /// A human-readable error message, if available.
  final String? message;

  /// Additional error details, if available.
  final Object? details;

  @override
  String toString() =>
      'FirebasePnvException(${code.name}${message != null ? ': $message' : ''})';
}

/// The result of a verification support check for a single SIM slot.
class VerificationSupportResult {
  /// Creates a [VerificationSupportResult].
  const VerificationSupportResult({
    required this.simSlot,
    required this.carrierId,
    required this.reason,
    required this.isSupported,
  });

  /// Creates a [VerificationSupportResult] from a map produced by the
  /// platform implementation.
  factory VerificationSupportResult.fromMap(Map<dynamic, dynamic> map) {
    return VerificationSupportResult(
      simSlot: map['simSlot'] as int,
      carrierId: map['carrierId'] as String? ?? '',
      reason: map['reason'] as int? ?? 0,
      isSupported: map['isSupported'] as bool? ?? false,
    );
  }

  /// The index of the SIM slot that was checked.
  final int simSlot;

  /// The operator name of the SIM card.
  final String carrierId;

  /// The native capability status code of the SIM card.
  final int reason;

  /// Whether Firebase PNV is supported for this SIM.
  final bool isSupported;

  @override
  String toString() =>
      'VerificationSupportResult(simSlot: $simSlot, carrierId: $carrierId, '
      'reason: $reason, isSupported: $isSupported)';
}

/// The result of a successful phone number verification.
///
/// Contains the verified phone number and a signed token. If you use the
/// phone number outside the app client (for example on your backend), pass
/// the [token] around instead of the raw phone number so its integrity can
/// be verified server-side.
class VerifiedPhoneNumberResult {
  /// Creates a [VerifiedPhoneNumberResult].
  const VerifiedPhoneNumberResult({
    required this.token,
    required this.phoneNumber,
    required this.nonce,
    required this.issuedAtTimestamp,
    required this.expirationTimestamp,
  });

  /// Creates a [VerifiedPhoneNumberResult] from a map produced by the
  /// platform implementation.
  factory VerifiedPhoneNumberResult.fromMap(Map<dynamic, dynamic> map) {
    return VerifiedPhoneNumberResult(
      token: map['token'] as String,
      phoneNumber: map['phoneNumber'] as String,
      nonce: map['nonce'] as String? ?? '',
      issuedAtTimestamp: (map['issuedAtTimestamp'] as num?)?.toInt() ?? 0,
      expirationTimestamp: (map['expirationTimestamp'] as num?)?.toInt() ?? 0,
    );
  }

  /// The signed Firebase PNV token (a JWT). Send this to your backend and
  /// verify its signature before trusting the phone number.
  final String token;

  /// The verified phone number in E.164 format. In test mode this is a valid
  /// country code followed by all zeros.
  final String phoneNumber;

  /// The nonce embedded in the token.
  final String nonce;

  /// The issued-at timestamp of the token, in seconds since the epoch.
  final int issuedAtTimestamp;

  /// The expiration timestamp of the token, in seconds since the epoch.
  final int expirationTimestamp;

  /// The issued-at time of the token.
  DateTime get issuedAt =>
      DateTime.fromMillisecondsSinceEpoch(issuedAtTimestamp * 1000);

  /// The expiration time of the token.
  DateTime get expiresAt =>
      DateTime.fromMillisecondsSinceEpoch(expirationTimestamp * 1000);

  @override
  String toString() =>
      'VerifiedPhoneNumberResult(phoneNumber: $phoneNumber, nonce: $nonce, '
      'issuedAt: $issuedAt, expiresAt: $expiresAt)';
}
