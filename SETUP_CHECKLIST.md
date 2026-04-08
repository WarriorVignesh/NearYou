# NearMe - Developer Setup Checklist

Complete this checklist before starting development to ensure your environment is properly configured.

## ✅ Prerequisites

- [ ] Flutter 3.13+ installed
  ```bash
  flutter --version
  ```
- [ ] Android SDK 21+ or iOS 12.0+
- [ ] VS Code or Android Studio
- [ ] Git installed
- [ ] Firebase account created

## ✅ Local Setup

- [ ] Clone repository
- [ ] Run `flutter pub get`
- [ ] Run `flutter doctor` - all green
- [ ] Configure Android SDK path (if needed)
- [ ] Configure iOS deployment target

## ✅ Firebase Configuration

### Android Setup
- [ ] Download `google-services.json` from Firebase Console
- [ ] Place in `android/app/` folder
- [ ] Update `android/build.gradle`:
  ```gradle
  classpath 'com.google.gms:google-services:4.3.15'
  ```
- [ ] Update `android/app/build.gradle`:
  ```gradle
  apply plugin: 'com.google.gms.google-services'
  ```

### iOS Setup
- [ ] Download `GoogleService-Info.plist` from Firebase Console
- [ ] Place in `ios/Runner/` folder
- [ ] Open Xcode and add to Runner target

### Firebase Project Setup
- [ ] Enable Authentication (Email/Password, Google)
- [ ] Create Firestore database in production mode
- [ ] Set up Firebase Security Rules (see ADVANCED_SNIPPETS.md)
- [ ] Enable Firebase Storage
- [ ] Set up Cloud Messaging (FCM)
- [ ] Create service account for Cloud Functions (optional)

## ✅ Dependencies Setup

- [ ] Run `flutter pub get`
- [ ] Verify no pub.dev errors
- [ ] Run `flutter pub upgrade` (optional, for latest versions)

## ✅ Code Generation

- [ ] Run `flutter gen-l10n` for localization
- [ ] Run `flutter pub run build_runner build` (if using code generation)
- [ ] Verify generated files in `.dart_tool/`

## ✅ IDE Configuration

### VS Code
- [ ] Install Flutter extension
- [ ] Install Dart extension
- [ ] Install Firebase extension (optional)
- [ ] Configure format on save
- [ ] Set linter rules in `analysis_options.yaml`

### Android Studio
- [ ] Install Flutter plugin
- [ ] Install Dart plugin
- [ ] Set Android SDK path
- [ ] Configure emulator

## ✅ Emulator/Device Setup

### Android
- [ ] Create virtual device (API 21+)
- [ ] Start emulator: `flutter emulators --launch <emulator_name>`
- [ ] Or connect physical device

### iOS
- [ ] Boot simulator: `open -a Simulator`
- [ ] Or connect physical device
- [ ] Trust developer certificate

## ✅ First Run

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Generate code
flutter gen-l10n

# Run app
flutter run

# Or run with specific device
flutter run -d chrome  # Web browser
flutter run -d <device_id>
```

## ✅ Firebase Emulator Setup (Optional but Recommended)

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Verify Firebase setup
firebase projects:list

# Start emulator suite
firebase emulators:start

# In another terminal, connect app to emulator
# Update AndroidManifest.xml and Info.plist
```

## ✅ Git Configuration

- [ ] Initialize git (if not already done)
  ```bash
  git init
  ```
- [ ] Create `.gitignore` with Flutter entries
- [ ] Add remote origin
- [ ] Create initial commit

## ✅ Environment Variables (if using)

Create `.env` file (if needed):
```
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_API_KEY=your_api_key
```

Load with `flutter_dotenv` package.

## ✅ Testing Setup

- [ ] Create `test/` directory
- [ ] Create mock files if needed
- [ ] Run: `flutter test`

## ✅ Build Configuration

### Android Release Build
```bash
# Key store creation (first time only)
keytool -genkey -v -keystore ~/nearme.key.keystore -keyalg RSA -keysize 2048 -validity 10000 -alias nearme

# Create android/key.properties
storePassword=<store_password>
keyPassword=<key_password>
keyAlias=nearme
storeFile=<keystore_path>

# Build
flutter build apk --release
```

### iOS Release Build
```bash
# Update version in pubspec.yaml
# Update iOS deployment target in Xcode
# Build
flutter build ios --release
```

## ✅ Code Quality

- [ ] Configure linter in `analysis_options.yaml`
- [ ] Run: `flutter analyze`
- [ ] Fix all warnings before pushing code

## ✅ Documentation

- [ ] Read `README.md`
- [ ] Review `PROJECT_STRUCTURE.md`
- [ ] Study `IMPLEMENTATION_GUIDE.md`
- [ ] Reference `ADVANCED_SNIPPETS.md` as needed

## ✅ Development Workflow

1. Create feature branch
2. Implement feature with code generation if needed
3. Run tests: `flutter test`
4. Format code: `dart format .`
5. Analyze code: `flutter analyze`
6. Create pull request
7. Merge after review

## 🚀 Ready to Start Development!

Once all checkboxes are complete, you're ready to:

1. Focus on screen implementation
2. Connect services to UI
3. Test with Firebase
4. Build and deploy

## 📞 Troubleshooting

### Issue: "Unable to install app"
```bash
flutter clean
flutter pub get
flutter run -d <device_id>
```

### Issue: "Gradle sync failed"
- Update Android Studio
- Clear `.gradle` cache
- Sync again

### Issue: "Pod install failed" (iOS)
```bash
cd ios
rm -rf Pods
pod deintegrate
pod install
cd ..
flutter run
```

### Issue: "Firestore rules error"
- Update Firebase Security Rules
- Re-initialize Firestore database
- Verify authentication state

### Issue: "Messages not decrypting"
- Check encryption key/IV are base64 encoded
- Verify encryption service initialization
- Log encrypted data for debugging

## 📝 Quick Commands

```bash
# View logs
flutter logs

# Format code
dart format .

# Analyze code
flutter analyze

# Run tests with coverage
flutter test --coverage

# Update dependencies
flutter pub upgrade

# Check for issues
flutter doctor -v

# Verbose logging
flutter run -v

# Profile app
flutter run --profile

# Release build
flutter run --release
```

## ✨ Pro Tips

1. Use `flutter pub global activate` for useful tools
2. Enable "Hot Restart" for faster development
3. Use device preview widget during development
4. Test on real device before production
5. Keep dependencies updated regularly
6. Use `.dart_tool/` for build artifacts
7. Install VS Code shortcuts for productivity

---

**Estimated Setup Time**: 30-45 minutes

After completion, proceed with feature implementation using code snippets from `ADVANCED_SNIPPETS.md`
