package com.ilyasarafath.firebase_phone_number_verification

import android.app.Activity
import com.google.firebase.pnv.FirebasePhoneNumberVerification
import com.google.firebase.pnv.FirebasePhoneNumberVerificationException
import com.google.firebase.pnv.FirebasePnvStatusCodes
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** Flutter plugin for Firebase Phone Number Verification (Firebase PNV). */
class FirebasePhoneNumberVerificationPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private val fpnv by lazy { FirebasePhoneNumberVerification.getInstance() }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "firebase_phone_number_verification")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "enableTestSession" -> enableTestSession(call, result)
            "getVerificationSupportInfo" -> getVerificationSupportInfo(call, result)
            "getVerifiedPhoneNumber" -> getVerifiedPhoneNumber(result)
            else -> result.notImplemented()
        }
    }

    private fun enableTestSession(call: MethodCall, result: Result) {
        val testNumberId = call.argument<String>("testNumberId")
        if (testNumberId.isNullOrEmpty()) {
            result.error("INVALID_ARGUMENT", "testNumberId is required", null)
            return
        }
        try {
            fpnv.enableTestSession(testNumberId)
            result.success(null)
        } catch (e: Exception) {
            result.error(errorCode(e), e.message, null)
        }
    }

    private fun getVerificationSupportInfo(call: MethodCall, result: Result) {
        val simSlot = call.argument<Int>("simSlot")
        val task = if (simSlot != null) {
            fpnv.getVerificationSupportInfo(simSlot)
        } else {
            fpnv.getVerificationSupportInfo()
        }
        task
            .addOnSuccessListener { supportResults ->
                result.success(
                    supportResults.map {
                        mapOf(
                            "simSlot" to it.getSimSlot(),
                            "carrierId" to it.getCarrierId(),
                            "reason" to it.getReason(),
                            "isSupported" to it.isSupported(),
                        )
                    }
                )
            }
            .addOnFailureListener { e -> result.error(errorCode(e), e.message, null) }
    }

    private fun getVerifiedPhoneNumber(result: Result) {
        val currentActivity = activity
        if (currentActivity == null) {
            result.error("NO_ACTIVITY", "Plugin is not attached to an Activity.", null)
            return
        }
        fpnv.getVerifiedPhoneNumber(currentActivity)
            .addOnSuccessListener { tokenResult ->
                result.success(
                    mapOf(
                        "token" to tokenResult.getToken(),
                        "phoneNumber" to tokenResult.getPhoneNumber(),
                        "nonce" to tokenResult.getNonce(),
                        "issuedAtTimestamp" to tokenResult.getIssuedAtTimestamp(),
                        "expirationTimestamp" to tokenResult.getExpirationTimestamp(),
                    )
                )
            }
            .addOnFailureListener { e -> result.error(errorCode(e), e.message, null) }
    }

    private fun errorCode(e: Exception): String {
        if (e is FirebasePhoneNumberVerificationException) {
            return when (e.errorCode) {
                FirebasePnvStatusCodes.CARRIER_NOT_SUPPORTED -> "CARRIER_NOT_SUPPORTED"
                FirebasePnvStatusCodes.INVALID_DIGITAL_CREDENTIAL_RESPONSE -> "INVALID_DIGITAL_CREDENTIAL_RESPONSE"
                FirebasePnvStatusCodes.INTEGRITY_CHECK_FAILED -> "INTEGRITY_CHECK_FAILED"
                FirebasePnvStatusCodes.PREFLIGHT_CHECK_FAILED -> "PREFLIGHT_CHECK_FAILED"
                FirebasePnvStatusCodes.UNSUPPORTED_OPERATION -> "UNSUPPORTED_OPERATION"
                FirebasePnvStatusCodes.CREDENTIAL_MANAGER_ERROR -> "CREDENTIAL_MANAGER_ERROR"
                FirebasePnvStatusCodes.INVALID_TEST_NUMBER_ID -> "INVALID_TEST_NUMBER_ID"
                FirebasePnvStatusCodes.TEST_SESSION_ALREADY_ENABLED -> "TEST_SESSION_ALREADY_ENABLED"
                FirebasePnvStatusCodes.ACTIVITY_CONTEXT_REQUIRED -> "ACTIVITY_CONTEXT_REQUIRED"
                else -> "UNKNOWN"
            }
        }
        if (e is IllegalArgumentException) {
            return "INVALID_ARGUMENT"
        }
        return "UNKNOWN"
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
