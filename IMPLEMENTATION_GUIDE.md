# NearMe - Implementation Guide

## Overview
This is a comprehensive Flutter + Firebase implementation guide for the NearMe chat application with emotional connection tracking through the unique "Heart Bar" feature and surprise message functionality.

## Getting Started

### Prerequisites
- Flutter 3.13+ installed
- Xcode (for iOS) / Android Studio (for Android)
- Firebase project created
- Google Play Services and Google Sign-In setup

### Installation Steps

1. **Clone the project and get dependencies:**
   ```bash
   cd NearMe
   flutter pub get
   ```

2. **Configure Firebase:**
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the appropriate folders:
     - Android: `android/app/`
     - iOS: `ios/Runner/`

3. **Generate localization files:**
   ```bash
   flutter gen-l10n
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

## Project Architecture Overview

### Folder Structure Explanation

```
lib/
├── main.dart                          # Entry point
├── config/                            # Configuration files
│   ├── firebase_config.dart          # Firebase setup
│   ├── locale_config.dart            # Localization setup
│   └── theme_config.dart             # App theme
├── models/                            # Data models
│   ├── user_model.dart               # User information
│   ├── message_model.dart            # Chat messages
│   ├── surprise_message_model.dart   # Surprise messages
│   ├── heart_bar_model.dart          # Heart bar data
│   └── chat_model.dart               # Chat sessions
├── services/                          # Business logic
│   ├── auth_service.dart             # Authentication
│   ├── chat_service.dart             # Chat operations
│   ├── encryption_service.dart       # E2E encryption
│   ├── surprise_message_service.dart # Surprise messages
│   ├── notification_service.dart     # Notifications
│   ├── location_service.dart         # Timezone & country
│   └── in_app_purchase_service.dart  # In-app purchases
├── providers/                         # Riverpod providers
│   ├── auth_provider.dart            # Auth state
│   ├── chat_provider.dart            # Chat state
│   ├── locale_provider.dart          # Locale state
│   ├── surprise_message_provider.dart# SM state
│   └── in_app_purchase_provider.dart # Purchase state
├── screens/                           # UI Screens
│   ├── splash_screen.dart            # Initial splash
│   ├── language_country_screen.dart  # Language/country
│   ├── login_screen.dart             # Login
│   ├── register_screen.dart          # Registration
│   ├── chat_list_screen.dart         # Chat list
│   ├── chat_screen.dart              # Chat interface
│   ├── add_contact_screen.dart       # Add new contact
│   ├── account_setting_screen.dart   # Settings
│   ├── surprise_message_screen.dart  # Create SM
│   └── surprise_message_reveal_screen.dart # Reveal SM
├── widgets/                           # Reusable UI components
│   ├── heart_bar_widget.dart         # Heart bar animation
│   ├── message_bubble.dart           # Message styling
│   ├── typing_heart_animation.dart   # Typing indicator
│   ├── surprise_message_notification.dart # SM notification
│   └── custom_app_bar.dart           # App bar
├── utils/                             # Utility functions
│   ├── constants.dart                # App constants
│   ├── validators.dart               # Input validation
│   ├── app_localizations.dart        # Localization
│   ├── date_time_utils.dart          # Date/time helpers
│   └── color_constants.dart          # Colors
├── l10n/                              # Localization files
│   ├── app_en.arb                    # English
│   ├── app_ta.arb                    # Tamil
│   ├── app_hi.arb                    # Hindi
│   └── app_ko.arb                    # Korean
└── routes/                            # Navigation
    └── app_routes.dart               # Route definitions
```

## Key Features Implementation

### 1. Authentication Flow
```
Splash Screen
    ↓
Check Firebase Auth State
    ↓
    ├─ Logged In → Chat List Screen
    └─ Not Logged In → Language Selection
         ↓
    Language/Country Selection
         ↓
    Login/Register Screen
         ↓
    Google Sign-In (optional)
         ↓
    Chat List Screen
```

**Key Files:**
- `auth_service.dart` - Authentication logic
- `login_screen.dart` - Login UI
- `register_screen.dart` - Registration UI

### 2. End-to-End Encryption
All messages are encrypted using AES-256-CBC:

```dart
// Encrypt a message
final encryption = MessageEncryption.fromPlaintext("Hello");
// Send encrypted data with key and IV to Firestore

// Decrypt a message
final decrypted = encryption.toPlaintext();
```

**Key File:** `encryption_service.dart`

### 3. Heart Bar System
The heart bar tracks emotional connection through:
- **Distance (0-100%)**: Based on message frequency
- **Color**: Changes based on connection stage
- **Stages**: Connected → Close → Intimate

```dart
// Update heart bar on each message
// Distance increases by 2% per message
// Stage changes based on distance + frequency
```

**Key Files:**
- `heart_bar_model.dart` - Data model
- `heart_bar_widget.dart` - UI component

### 4. Surprise Messages Feature
Time-locked messages that reveal themselves:
1. User creates SM with content/image and timer (up to 60 seconds)
2. SM is stored encrypted in Firestore
3. At reveal time, front camera captures user's reaction
4. Reaction is sent to sender

**Key File:** `surprise_message_service.dart`

### 5. Multi-Language Support
- English, Tamil, Hindi, Korean
- Localization files in `l10n/` folder
- Uses `intl` package for formatting

**Key Files:**
- `app_*.arb` - Translation files
- `locale_provider.dart` - Locale management

### 6. Timezone Management
Automatically detects:
- User's country based on GPS
- Timezone based on location
- Used for message timestamps

**Key File:** `location_service.dart`

## Firebase Firestore Structure

### Collections & Documents

```javascript
// Users Collection
users/{uid}
{
  uid: string,
  email: string,
  name: string,
  profileImage: string,
  phoneNumber: string,
  language: string (en, ta, hi, ko),
  country: string,
  timezone: string,
  createdAt: timestamp,
  lastSeen: timestamp,
  contactsList: array,
  fcmToken: string
}

// Chats Collection
chats/{chatId}
{
  participants: array [uid1, uid2],
  lastMessage: string,
  lastMessageTime: timestamp,
  createdAt: timestamp,
  heartDistance: number (0-100)
}

// Messages Subcollection
messages/{chatId}/msgs/{messageId}
{
  messageId: string,
  chatId: string,
  senderId: string,
  receiverId: string,
  encryptedContent: string,
  encryptionKey: string,
  encryptionIV: string,
  messageType: string (text, image, surprise),
  timestamp: timestamp,
  isRead: boolean,
  reactions: array,
  mediaUrl: string
}

// Surprise Messages Collection
surpriseMessages/{smId}
{
  smId: string,
  senderId: string,
  receiverId: string,
  content: string,
  mediaUrl: string,
  revealTime: timestamp,
  isRevealed: boolean,
  reactionImageUrl: string,
  createdAt: timestamp,
  lifespan: number (seconds)
}

// Heart Bars Collection
heartBars/{chatId}
{
  chatId: string,
  distance: number (0-100),
  heartColor: number,
  frequency: number,
  lastUpdated: timestamp,
  stage: string (connected, close, intimate)
}
```

## State Management with Riverpod

### Available Providers

```dart
// Authentication
final authProvider = StreamProvider<User?>
final currentUserProvider = FutureProvider<UserModel?>

// Chat & Messages
final chatListProvider = StreamProvider<List<ChatModel>>
final messagesProvider = StreamProvider<List<MessageModel>>
final heartBarProvider = StreamProvider<HeartBarModel>

// Surprise Messages
final surpriseMessagesProvider = StreamProvider<List<SurpriseMessageModel>>
final smCountProvider = FutureProvider<int>

// Locale
final localeProvider = StateNotifierProvider<LocaleNotifier, String>
final countryProvider = StateNotifierProvider<CountryNotifier, String>
final timezoneProvider = StateNotifierProvider<TimezoneNotifier, String>

// In-App Purchase
final purchaseProvider = StateNotifierProvider<PurchaseNotifier, bool>
```

## Important Implementation Notes

### 1. Message Encryption
- Each message has unique key + IV
- Store encrypted content + key + IV separately
- Decrypt on UI side (client-side only)

### 2. Heart Bar Updates
- Update on every message sent/received
- Recalculate stage when frequency >= threshold
- Animate color changes smoothly

### 3. Surprise Messages
- Timer starts immediately on creation
- Delete expired messages via cleanup function
- Capture front camera image on reveal

### 4. Notifications
- Real-time Firebase Cloud Messaging (FCM)
- Local notifications for SM reveals
- Badge counts for unread SMs

### 5. In-App Purchase
- Daily free surprise message
- Track free usage with date verification
- Premium tiers for additional SMs

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Security Best Practices

1. **End-to-End Encryption**: All messages encrypted before storage
2. **Secure Storage**: Use flutter_secure_storage for tokens
3. **Firebase Security Rules**: Restrict access to user's own data
4. **Camera Permissions**: Request only when needed
5. **Location Permissions**: Request with proper explanation

## Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage
```

## Common Issues & Solutions

### Issue: Messages not showing
- **Cause**: Firestore security rules missing
- **Solution**: Update Firebase Security Rules to allow read/write for authenticated users

### Issue: Heart bar not updating
- **Cause**: Real-time listener not active
- **Solution**: Ensure StreamProvider is properly watched in UI

### Issue: SM notification not received
- **Cause**: FCM token not updated
- **Solution**: Update FCM token in user document on app launch

## Next Steps

1. **Configure Firebase Security Rules** for data access
2. **Set up Cloud Functions** for automated SM cleanup
3. **Implement In-App Purchase** integration
4. **Add Analytics** for user behavior tracking
5. **Set up CI/CD** pipeline for automated builds

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Go Router Documentation](https://pub.dev/packages/go_router)

## Support

For issues or questions regarding the implementation, refer to:
- Project structure documentation
- Service layer comments
- Model class documentation
- Screen implementation guides
