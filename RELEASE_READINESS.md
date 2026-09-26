# Google Play release readiness

## Assessment

**Status: blocked; no Android release can be produced from the current checkout.** The repository has Dart source and planning documents, but no `android/` directory or other Flutter platform scaffolding. The following source references are also unresolved in the checked-in tree:

- `lib/firebase_options.dart` imported by `lib/main.dart`
- Asset and font paths declared in `pubspec.yaml` (`assets/images/`, `assets/animations/`, `assets/icons/`, and `assets/fonts/`)
- Localization resources referenced by generated `AppLocalizations`

Restore or implement these pieces before attempting a release build. Then run dependency resolution, static analysis, tests, and a signed Android App Bundle build in a configured Flutter environment. Flutter is not available in the current environment, so none of those build checks have been performed here.

## Release work, in order

1. **Make the app buildable.** Restore Flutter platform scaffolding and missing Dart files, add valid localization and asset resources (or remove unused declarations), configure Firebase for the Android application ID, and pin a supported toolchain. Confirm a clean checkout builds without locally generated or ignored files.
2. **Fix security before handling real users.** The current `MessageEncryption` serializes its key and IV with the ciphertext, and `ChatService.sendMessage` writes the plaintext message to `chats/{chatId}.lastMessage`. This is not end-to-end encryption. Either implement and independently review a sound key exchange, key storage, authenticated encryption, recovery, and migration design, or remove encryption claims and treat messages as readable by the service/backend. Do not ship the current messaging implementation as private or end-to-end encrypted.
3. **Complete backend protections.** Add and review Firestore/Storage security rules, validate authorization server-side, define abuse reporting/blocking and account deletion behavior, set retention and backup policies, and test rules with separate user accounts. Client-side checks alone do not protect user data.
4. **Finish user-facing behavior.** Verify registration, login, sign-out, chat creation, message delivery, media permissions, location/timezone behavior, notification opt-in, language switching, offline/error states, and accessibility. Remove or finish any UI that implies an unavailable feature. Validate purchase flows only if monetization will ship.
5. **Prepare production operations.** Configure production Firebase, least-privilege access, monitoring/crash reporting, support contact, privacy policy, and an incident response process. Ensure production and development data are separated.
6. **Complete Google Play release materials.** Choose a permanent application ID, app name/icon, versioning and signing-key custody; create a signed Android App Bundle; test an internal/closed track; prepare store listing assets and accurate content/data disclosures; complete any account-specific testing gates; then submit for review.

## Evidence and cautions

- The repository currently has no Android Gradle project, signing setup, Firebase options file, Firebase rules, tests, privacy policy, or store listing materials.
- `pubspec.yaml` lists camera, location, notifications, Firebase, and billing dependencies. Their presence does not establish that features are correctly implemented or that permissions/data disclosures are ready.
- The README and earlier planning documents describe intended capabilities. Verify each claim against working code and backend configuration before using it in a store listing.
- Never put Android signing keys, service account credentials, or private API secrets in the repository.

This document records a repository inspection, not a Play Console review. Publication also depends on the developer account, application details, review outcome, and current Play requirements.
