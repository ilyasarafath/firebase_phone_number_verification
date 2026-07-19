# firebase_phone_number_verification_example

Demonstrates how to use the `firebase_phone_number_verification` plugin.

## Running the example

Firebase PNV requires a configured Firebase project:

1. Create (or reuse) a Firebase project and register an Android app with the
   application ID `com.ilyasarafath.firebase_phone_number_verification_example`
   (or change the ID in `android/app/build.gradle.kts` to your own).
2. Download `google-services.json` into `android/app/`.
3. Apply the Google services Gradle plugin in
   `android/settings.gradle.kts` and `android/app/build.gradle.kts`
   (see the [Firebase Android setup guide](https://firebase.google.com/docs/android/setup)).
4. In the Firebase console, complete the Phone Number Verification onboarding
   under **Security > Phone Verification**.
5. To test without a real SIM, generate a test number ID under
   **Security > Phone Verification > Testing** and paste it into the app's
   "Test number ID" field. The device must be enrolled in the
   [Google system services public beta](https://developers.google.com/android/guides/beta-program).

Then run:

```sh
flutter run
```
