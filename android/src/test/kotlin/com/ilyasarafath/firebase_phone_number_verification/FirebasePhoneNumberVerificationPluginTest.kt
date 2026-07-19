package com.ilyasarafath.firebase_phone_number_verification

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.mockito.Mockito
import kotlin.test.Test

/*
 * Unit tests for the Kotlin portion of the plugin.
 *
 * Once you have built the plugin's example app, you can run these tests from
 * the command line by running `./gradlew testDebugUnitTest` in the
 * `example/android/` directory, or directly from IDEs that support JUnit.
 */
internal class FirebasePhoneNumberVerificationPluginTest {
    @Test
    fun onMethodCall_unknownMethod_returnsNotImplemented() {
        val plugin = FirebasePhoneNumberVerificationPlugin()

        val call = MethodCall("someUnknownMethod", null)
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).notImplemented()
    }

    @Test
    fun onMethodCall_enableTestSessionWithoutId_returnsInvalidArgument() {
        val plugin = FirebasePhoneNumberVerificationPlugin()

        val call = MethodCall("enableTestSession", mapOf<String, Any?>())
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).error(
            Mockito.eq("INVALID_ARGUMENT"),
            Mockito.anyString(),
            Mockito.isNull(),
        )
    }

    @Test
    fun onMethodCall_getVerifiedPhoneNumberWithoutActivity_returnsNoActivity() {
        val plugin = FirebasePhoneNumberVerificationPlugin()

        val call = MethodCall("getVerifiedPhoneNumber", null)
        val mockResult: MethodChannel.Result = Mockito.mock(MethodChannel.Result::class.java)
        plugin.onMethodCall(call, mockResult)

        Mockito.verify(mockResult).error(
            Mockito.eq("NO_ACTIVITY"),
            Mockito.anyString(),
            Mockito.isNull(),
        )
    }
}
