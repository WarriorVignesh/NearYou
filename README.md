# NearMe - Real Emotions. Real Connection.

A Flutter + Firebase chat application with emotional connection tracking through the unique "Heart Bar" feature and innovative "Surprise Message" functionality.

## 🎯 Project Overview

NearMe revolutionizes one-on-one communication by:
- **Capturing emotional moments** through real-time reactions
- **Tracking connection depth** with the dynamic Heart Bar
- **Adding surprise & excitement** with time-locked surprise messages
- **Supporting multiple languages & timezones** for global users
- **Ensuring privacy** with end-to-end encryption

## 📱 Features

### Core Messaging
- ✅ Real-time message synchronization
- ✅ End-to-end encryption (AES-256)
- ✅ Message reactions/emojis
- ✅ Read receipts
- ✅ Media sharing (images, documents)

### Heart Bar (Unique Feature)
- ✅ Visual connection depth indicator (0-100%)
- ✅ Three connection stages: Connected → Close → Intimate
- ✅ Dynamic color changes based on relationship depth
- ✅ Animated heart beats on typing
- ✅ Frequency-based distance calculation

### Surprise Messages
- ✅ Time-locked messages (up to 60 seconds)
- ✅ Front camera reaction capture
- ✅ Encrypted storage with auto-cleanup
- ✅ Real-time reveal notifications
- ✅ In-app purchase system (1 free daily, premium packs)

### Localization & Timezone
- ✅ English, Tamil, Hindi, Korean support
- ✅ Auto-detection based on country
- ✅ Dynamic UI translation
- ✅ Timezone-aware timestamps

### Authentication
- ✅ Email/Password registration & login
- ✅ Google Sign-In
- ✅ Secure session management
- ✅ Profile customization

## 🚀 Quick Start

### Prerequisites
```bash
# Install Flutter 3.13+
flutter doctor

# Verify all green checkmarks
```

### Setup Steps

1. **Clone and configure:**
   ```bash
   cd "d:\dev learning\NearMe"
   flutter pub get
   ```

2. **Configure Firebase:**
   - Create Firebase project at [firebase.google.com](https://firebase.google.com)
   - Download `google-services.json` (Android)
   - Download `GoogleService-Info.plist` (iOS)
   - Place in respective folders

3. **Generate localization:**
   ```bash
   flutter gen-l10n
   ```

4. **Run app:**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
NearMe/
├── lib/
│   ├── config/              # Theme, Firebase, Locale settings
│   ├── models/              # Data models
│   ├── services/            # Business logic (Auth, Chat, etc.)
│   ├── providers/           # Riverpod state management
│   ├── screens/             # UI screens
│   ├── widgets/             # Reusable components
│   ├── utils/               # Utilities & constants
│   ├── l10n/                # Localization files
│   ├── routes/              # Navigation
│   └── main.dart            # Entry point
├── assets/                  # Images, animations, icons
├── pubspec.yaml             # Dependencies
└── README.md                # This file
```

## 🏗️ Architecture

### Technology Stack
- **UI Framework**: Flutter 3.13+
- **State Management**: Riverpod 2.4+
- **Navigation**: GoRouter 12.0+
- **Backend**: Firebase (Auth, Firestore, Storage, Messaging)
- **Encryption**: AES-256 via `encrypt` package
- **Localization**: `intl` + ARB files
- **Camera**: `camera` package

### Data Flow
```
UI (Screens & Widgets)
    ↓
Riverpod Providers (State Management)
    ↓
Services (Business Logic)
    ↓
Firebase (Backend)
```

## 🔐 Security Features

1. **End-to-End Encryption**
   - All messages encrypted before storage
   - Unique key+IV per message
   - Client-side only decryption

2. **Firebase Security Rules**
   - User can only access their own data
   - Chat participants can read/write messages
   - Surprise messages restricted to sender/receiver

3. **Secure Storage**
   - Use `flutter_secure_storage` for sensitive data
   - Firebase Auth tokens auto-managed
   - No passwords stored locally

## 🗄️ Firebase Collections

```
users/{uid}
├── Email, Name, Phone
├── Language, Country, Timezone
├── Contact List
└── Last Seen

chats/{chatId}
├── Participants
├── Last Message
└── Heart Distance

messages/{chatId}/msgs/{messageId}
├── Encrypted Content
├── Sender/Receiver
├── Timestamp
└── Reactions

surpriseMessages/{smId}
├── Content, Media
├── Reveal Time
├── Reaction Image
└── Lifespan

heartBars/{chatId}
├── Distance (0-100)
├── Frequency
├── Stage
└── Color
```

## 🎨 UI/UX Highlights

- **Language Selection**: Interactive language carousel
- **Heart Bar Animation**: Smooth scaling hearts at 0-100%
- **Typing Hearts**: Animated hearts for typing indicator
- **Gradient Backgrounds**: Red gradient for login/register
- **Real-time Updates**: Instant message delivery via Firestore
- **Camera Integration**: Front camera for SM reactions

## 📊 Implementation Status

| Feature | Status | File(s) |
|---------|--------|---------|
| Core Architecture | ✅ Complete | main.dart, routes/ |
| Authentication | ✅ Complete | auth_service.dart |
| Chat Messaging | ✅ Complete | chat_service.dart |
| Heart Bar System | ✅ Complete | heart_bar_model.dart |
| Surprise Messages | ✅ Complete | surprise_message_service.dart |
| E2E Encryption | ✅ Complete | encryption_service.dart |
| Localization | ✅ Complete | l10n/, locale_provider.dart |
| UI Screens | ✅ In Progress | screens/ |
| In-App Purchase | 📋 To Do | in_app_purchase_service.dart |
| Cloud Functions | 📋 To Do | (Firebase) |

## 🔄 User Flow

```
[Start]
  ↓
[Splash Screen] → Check Auth
  ↓
[Language/Country] → Select Preferences
  ↓
[Login/Register] → Authenticate
  ↓
[Chat List] → View Conversations
  ├─ [Chat Screen] → Text & Send Messages
  │   ├─ Heart Bar Animation
  │   ├─ Create Surprise Message
  │   └─ Receive Real-time Updates
  ├─ [Surprise Messages] → Create/Reveal
  │   └─ Capture Reaction
  └─ [Account Settings]
      ├─ Edit Profile
      ├─ Change Language
      ├─ Privacy Settings
      └─ Logout
```

## 📋 Configuration Files

### Android (build.gradle)
```
minSdkVersion: 21
targetSdkVersion: 34
```

### iOS (Pods)
```
platform :ios, '12.0'
```

### pubspec.yaml
See `/pubspec.yaml` for all dependencies

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/services/auth_service_test.dart

# Generate coverage report
flutter test --coverage
```

## 🚢 Deployment

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
# Then use Xcode to upload to App Store
```

## 📚 Documentation Files

- **PROJECT_STRUCTURE.md** - Detailed folder structure
- **IMPLEMENTATION_GUIDE.md** - Complete implementation reference
- **ADVANCED_SNIPPETS.md** - Advanced code examples & Firebase setups

## 🐛 Common Issues

| Issue | Solution |
|-------|----------|
| Messages not showing | Update Firebase Security Rules |
| Heart bar not updating | Ensure real-time listener is active |
| SM notification missing | Update FCM token on app launch |
| Encryption errors | Check key/IV are base64 encoded |
| Locale not changing | Restart app and check SharedPreferences |

## 📞 Support & Resources

- **Flutter Docs**: https://flutter.dev/docs
- **Firebase Docs**: https://firebase.google.com/docs
- **Riverpod Docs**: https://riverpod.dev
- **GoRouter Docs**: https://pub.dev/packages/go_router

## 🎓 Learning Path

1. Start with `main.dart` to understand app structure
2. Review authentication flow in `auth_service.dart`
3. Study message encryption in `encryption_service.dart`
4. Explore Riverpod providers in `providers/`
5. Build UI screens based on templates
6. Test with Firebase emulator

## 🔮 Future Enhancements

- [ ] Voice messages with emotion detection
- [ ] Video calls with real-time reaction capture
- [ ] Group chats with collective heart bar
- [ ] AI-powered message suggestions
- [ ] Offline message queue
- [ ] Message search functionality
- [ ] Stickers & animated reactions
- [ ] Dark mode improvements

## 📄 License

Private project - NearYou

## 🙏 Acknowledgments

- Flutter team for amazing framework
- Firebase for reliable backend
- Open-source community libraries

---

**Last Updated**: April 2026
**App Version**: 1.0.0
**Flutter Version**: 3.13+

For detailed implementation guidance, refer to **IMPLEMENTATION_GUIDE.md** and **ADVANCED_SNIPPETS.md**
