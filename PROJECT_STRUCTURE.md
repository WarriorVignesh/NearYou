# NearMe Chat App - Project Architecture

## Project Structure

```
NearMe/
├── lib/
│   ├── main.dart
│   ├── config/
│   │   ├── firebase_config.dart
│   │   ├── locale_config.dart
│   │   └── theme_config.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── chat_model.dart
│   │   ├── message_model.dart
│   │   ├── surprise_message_model.dart
│   │   └── heart_bar_model.dart
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── chat_service.dart
│   │   ├── firebase_service.dart
│   │   ├── encryption_service.dart
│   │   ├── notification_service.dart
│   │   ├── in_app_purchase_service.dart
│   │   └── location_service.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   ├── chat_provider.dart
│   │   ├── locale_provider.dart
│   │   ├── surprise_message_provider.dart
│   │   └── in_app_purchase_provider.dart
│   ├── screens/
│   │   ├── splash_screen.dart
│   │   ├── language_country_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── chat_list_screen.dart
│   │   ├── chat_screen.dart
│   │   ├── add_contact_screen.dart
│   │   ├── account_setting_screen.dart
│   │   ├── surprise_message_screen.dart
│   │   ├── surprise_message_reveal_screen.dart
│   │   └── in_app_purchase_screen.dart
│   ├── widgets/
│   │   ├── heart_bar_widget.dart
│   │   ├── message_bubble.dart
│   │   ├── typing_heart_animation.dart
│   │   ├── surprise_message_notification.dart
│   │   └── custom_app_bar.dart
│   ├── utils/
│   │   ├── constants.dart
│   │   ├── validators.dart
│   │   ├── app_localizations.dart
│   │   ├── date_time_utils.dart
│   │   └── color_constants.dart
│   ├── l10n/
│   │   ├── app_en.arb
│   │   ├── app_ta.arb
│   │   ├── app_hi.arb
│   │   └── app_ko.arb
│   └── routes/
│       └── app_routes.dart
├── assets/
│   ├── images/
│   ├── animations/
│   └── icons/
├── pubspec.yaml
├── firebase.json
└── README.md
```

## Technology Stack

### Flutter & Dart
- **flutter_riverpod** - State management
- **go_router** - Navigation
- **firebase_core** - Firebase integration
- **cloud_firestore** - Real-time database
- **firebase_auth** - Authentication
- **firebase_messaging** - Push notifications
- **image_picker** - Camera & gallery access
- **camera** - Surprise message camera capture
- **encrypt** - End-to-end encryption
- **in_app_purchase** - In-app purchases
- **geolocator** - Location/timezone
- **intl** - Localization
- **flutter_gen** - Asset generation
- **flutter_local_notifications** - Local notifications
- **google_sign_in** - Google OAuth

## Firebase Setup

### Firestore Collections Structure

```
users/
  ├── uid (document ID)
  │   ├── email: string
  │   ├── name: string
  │   ├── profileImage: string
  │   ├── phoneNumber: string
  │   ├── language: string (en, ta, hi, ko)
  │   ├── country: string
  │   ├── timezone: string
  │   ├── createdAt: timestamp
  │   ├── lastSeen: timestamp
  │   ├── contactsList: array
  │   └── fcmToken: string

chats/
  ├── chatId (auto-generated)
  │   ├── participants: array [uid1, uid2]
  │   ├── lastMessage: string
  │   ├── lastMessageTime: timestamp
  │   ├── createdAt: timestamp
  │   └── heartDistance: number (0-100)

messages/
  ├── chatId/
  │   ├── messageId (auto-generated)
  │   │   ├── senderId: string
  │   │   ├── receiverId: string
  │   │   ├── encryptedContent: string
  │   │   ├── messageType: string (text, image, surprise)
  │   │   ├── timestamp: timestamp
  │   │   ├── isRead: boolean
  │   │   └── reactions: array

surpriseMessages/
  ├── smId (auto-generated)
  │   ├── senderId: string
  │   ├── receiverId: string
  │   ├── content: string
  │   ├── mediaUrl: string
  │   ├── revealTime: timestamp
  │   ├── isRevealed: boolean
  │   ├── reactionImageUrl: string
  │   ├── createdAt: timestamp
  │   └── lifespan: number (seconds)

heartBars/
  ├── chatId (document ID)
  │   ├── distance: number (0-100)
  │   ├── color: string
  │   ├── frequency: number
  │   ├── lastUpdated: timestamp
  │   └── stage: string (connected, close, intimate)
```

## Navigation Flow

```
Splash Screen
    ↓
Language & Country Selection
    ↓
Onboarding Screen (with animations)
    ↓
Login/Register Screen
    ├─→ Login → Chat List Screen
    ├─→ Register → Login Screen → Chat List
    └─→ Google Sign-In → Chat List Screen

Chat List Screen
├─→ Chat Screen (select contact)
├─→ Add Contact Screen (new message)
├─→ Account Setting Screen (profile, logout)
└─→ Surprise Message Screen (create SM)

Chat Screen
├─→ Send/Receive Messages
├─→ Create Surprise Message
├─→ View Surprise Message Notification
└─→ Real-time Heart Bar Updates

Surprise Message Reveal Screen
└─→ Camera Capture (reaction)
    └─→ Send Reaction
```

## Key Implementation Points

1. **Localization**: Support multiple languages (English, Tamil, Hindi, Korean)
2. **Timezone**: Auto-detect based on country selection
3. **Encryption**: E2E encryption for all messages
4. **Heart Bar**: Dynamic distance calculation based on chat frequency
5. **Real-time**: Firestore listeners for instant message/notification updates
6. **Camera Capture**: Front camera for surprise message reveal reactions
7. **In-app Purchase**: Daily free surprise message + premium purchase option
