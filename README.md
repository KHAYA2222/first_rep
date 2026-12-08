# FirstRep

## Android authentication setup

1. In Firebase Authentication, enable the **Email/Password** and **Google**
   sign-in providers.
2. Register the Android app's debug and release SHA-1 fingerprints in Firebase
   project settings. For the debug fingerprint, run `.\gradlew.bat signingReport`
   from the `android` directory.
3. Download the updated `google-services.json` from Firebase and replace
   `android/app/google-services.json`. It must include a web OAuth client
   (`client_type: 3`) for Google sign-in.
4. Configure Firestore security rules to allow each authenticated user access
   only to their own `users/{uid}/completed_workouts` documents.

Existing anonymous users must sign in or create an account. Their anonymous
progress is not transferred; progress is stored separately for each account.
Firebase is currently configured for Android only.

## Roadmap schedule

Use **Set your schedule** on the roadmap to choose a start date, program length
(1–52 weeks), a different weekday for each workout, and an optional gym break.
Workouts pause during the break and resume in order on their selected weekdays.
Training phases scale with the chosen length.

Saving a changed schedule resets visible completion progress, after confirmation.
Past progress remains stored separately and is not shown on the new roadmap.
Firestore rules must also allow each user to read and write their own
`users/{uid}/settings/roadmap` document.
