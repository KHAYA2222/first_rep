# FirstRep

## Android authentication setup

1. In Firebase Authentication, enable the **Email/Password** and **Google**
   sign-in providers. Configure the Firebase password policy for new accounts.
2. Register the Android app's debug and release SHA-1 fingerprints in Firebase
   project settings. For the debug fingerprint, run `.\gradlew.bat signingReport`
   from the `android` directory.
3. Download the updated `google-services.json` from Firebase and replace
   `android/app/google-services.json`. It must include a web OAuth client
   (`client_type: 3`) for Google sign-in.
4. Configure Firestore security rules to allow each authenticated user access
   only to their own user data. Deploy the checked-in rules with
   `firebase deploy --only firestore:rules`.
5. Enable Firebase App Check for the required services. Register the Android
   app for Play Integrity, then enable enforcement after observing production
   traffic. Debug builds use an App Check debug token.

Anonymous sign-in is not supported. Existing anonymous sessions are signed out,
and users must sign in or create an account. Anonymous progress is not
transferred; progress is stored separately for each account.
Firebase is currently configured for Android only.

## Production signing and release checklist

Keep the upload key outside Git. Configure `android/key.properties` with
`storeFile`, `storePassword`, `keyAlias`, and `keyPassword`, or provide the
equivalent `ANDROID_KEYSTORE_FILE`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` CI environment variables.
Release builds fail instead of using the debug key when signing is missing.

Before the Play release:

1. Enroll in Play App Signing and register both the upload-key and Play
   app-signing-key SHA-1/SHA-256 fingerprints in the Firebase Android app.
2. Download the regenerated `android/app/google-services.json`; replacing the
   file is required after registering the release fingerprints.
3. Restrict the Google Cloud Android API key to the required Firebase APIs and
   the finalized package name/signing certificates.
4. Build and test a signed release artifact with
   `flutter build appbundle --release --obfuscate
   --split-debug-info=build/symbols`.
5. Keep the generated symbol maps private for crash deobfuscation.
6. Verify in the Firebase Console that Firestore rules are deployed and
   unauthenticated/cross-user access is denied.

## Roadmap schedule

Use **Set your schedule** on the roadmap to choose a start date, program length
(1–52 weeks), a different weekday for each workout, and an optional gym break.
Workouts pause during the break and resume in order on their selected weekdays.
Training phases scale with the chosen length.

Saving a changed schedule resets visible completion progress, after confirmation.
Past progress remains stored separately and is not shown on the new roadmap.
Firestore rules must also allow each user to read and write their own
`users/{uid}/settings/roadmap` document.
