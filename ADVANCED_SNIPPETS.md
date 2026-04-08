# NearMe - Advanced Implementation Snippets

## 1. Firebase Security Rules Setup

Place this in Firebase Console → Firestore → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can read/write their own document
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }

    // Chats - both participants can read/write
    match /chats/{chatId} {
      allow read, write: if request.auth.uid in resource.data.participants;
      
      // Messages subcollection
      match /msgs/{messageId} {
        allow read, write: if request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      }
    }

    // Surprise Messages - sender/receiver can read
    match /surpriseMessages/{smId} {
      allow read, write: if 
        request.auth.uid == resource.data.senderId || 
        request.auth.uid == resource.data.receiverId;
    }

    // Heart Bars - both users can read
    match /heartBars/{chatId} {
      allow read: if request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      allow write: if false; // Handle via Cloud Function only
    }
  }
}
```

## 2. Complete Auth Provider Implementation

```dart
// lib/providers/auth_provider.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Stream of auth state
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current user model from Firestore
final currentUserProvider = StreamProvider<UserModel?>((ref) {
  return ref.watch(authStateProvider).when(
    data: (user) {
      if (user == null) return Stream.value(null);
      
      return FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .map((doc) {
        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }
        return null;
      });
    },
    loading: () => Stream.value(null),
    error: (error, stack) => Stream.value(null),
  );
});

// Login notifier
final loginProvider = FutureProvider.family<void, Map<String, String>>((ref, credentials) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.login(
    email: credentials['email']!,
    password: credentials['password']!,
  );
});

// Register notifier
final registerProvider = FutureProvider.family<void, Map<String, String>>((ref, credentials) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.register(
    email: credentials['email']!,
    password: credentials['password']!,
    name: credentials['name']!,
  );
});

// Google sign-in
final googleSignInProvider = FutureProvider<void>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.signInWithGoogle();
});

// Logout
final logoutProvider = FutureProvider<void>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.logout();
});
```

## 3. Real-time Chat Providers

```dart
// lib/providers/chat_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/heart_bar_model.dart';
import '../services/chat_service.dart';

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService();
});

// Get all chats for current user
final userChatsProvider = StreamProvider.family<List<ChatModel>, String>((ref, userId) {
  final chatService = ref.watch(chatServiceProvider);
  
  return chatService.getChatsForUser(userId).map(
    (chats) => chats
        .cast<Map<String, dynamic>>()
        .map((chat) => ChatModel.fromMap(chat, chat['chatId'] ?? ''))
        .toList(),
  );
});

// Get messages for specific chat
final chatMessagesProvider = StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getMessages(chatId);
});

// Get heart bar for chat
final chatHeartBarProvider = StreamProvider.family<HeartBarModel?, String>((ref, chatId) {
  final chatService = ref.watch(chatServiceProvider);
  return chatService.getHeartBar(chatId);
});

// Send message
final sendMessageProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, data) async {
  final chatService = ref.watch(chatServiceProvider);
  return await chatService.sendMessage(
    chatId: data['chatId'],
    senderId: data['senderId'],
    receiverId: data['receiverId'],
    content: data['content'],
    messageType: data['messageType'] ?? 'text',
  );
});

// Mark message as read
final markMessageReadProvider = FutureProvider.family<void, Map<String, String>>((ref, data) async {
  final chatService = ref.watch(chatServiceProvider);
  return await chatService.markMessageAsRead(
    chatId: data['chatId']!,
    messageId: data['messageId']!,
  );
});
```

## 4. Surprise Message Providers

```dart
// lib/providers/surprise_message_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/surprise_message_model.dart';
import '../services/surprise_message_service.dart';

final smServiceProvider = Provider<SurpriseMessageService>((ref) {
  return SurpriseMessageService();
});

// Get pending surprise messages
final pendingSMProvider = StreamProvider.family<List<SurpriseMessageModel>, String>((ref, userId) {
  final smService = ref.watch(smServiceProvider);
  return smService.getPendingSurpriseMessages(userId);
});

// Get ready to reveal messages
final readyToRevealSMProvider = StreamProvider.family<List<SurpriseMessageModel>, String>((ref, userId) {
  final smService = ref.watch(smServiceProvider);
  return smService.getReadyToRevealMessages(userId);
});

// Count unrevealed SM
final unrevealedSMCountProvider = FutureProvider.family<int, String>((ref, userId) async {
  final smService = ref.watch(smServiceProvider);
  return await smService.getUnrevealedSMCount(userId);
});

// Create surprise message
final createSMProvider = FutureProvider.family<String, Map<String, dynamic>>((ref, data) async {
  final smService = ref.watch(smServiceProvider);
  return await smService.createSurpriseMessage(
    senderId: data['senderId'],
    receiverId: data['receiverId'],
    content: data['content'],
    delaySeconds: data['delaySeconds'] ?? 30,
    mediaUrl: data['mediaUrl'],
  );
});

// Reveal surprise message
final revealSMProvider = FutureProvider.family<void, Map<String, dynamic>>((ref, data) async {
  final smService = ref.watch(smServiceProvider);
  return await smService.revealSurpriseMessage(
    smId: data['smId'],
    reactionImageUrl: data['reactionImageUrl'],
  );
});
```

## 5. In-App Purchase Implementation

```dart
// lib/services/in_app_purchase_service.dart
import 'in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

class InAppPurchaseService {
  static const String _freeTextKey = 'lastFreeSmDate';
  static const String _premiumTextKey = 'premiumSmCount';

  // Check if user has free SM available today
  Future<bool> canUseFreeSmToday() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString(_freeTextKey);
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    return lastDate != today;
  }

  // Claim free SM
  Future<void> claimFreeSm() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    await prefs.setString(_freeTextKey, today);
  }

  // Check premium SM count
  Future<int> getPremiumSmCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_premiumSmTextKey) ?? 0;
  }

  // Add premium SM (after purchase)
  Future<void> addPremiumSm(int quantity) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getPremiumSmCount();
    await prefs.setInt(_premiumSmKey, current + quantity);
  }

  // Use one SM
  Future<void> useOneSm() async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getPremiumSmCount();
    if (current > 0) {
      await prefs.setInt(_premiumSmKey, current - 1);
    }
  }
}
```

## 6. Advanced Message Encryption with Shared Secret

```dart
// Alternative implementation for E2E with shared secret
class PairwiseEncryption {
  static String generateSharedSecret(String userId1, String userId2) {
    // Ensure consistent ordering
    List<String> ids = [userId1, userId2]..sort();
    String combined = ids.join('|');
    
    // Derive a stable key from the combined IDs
    // In production, use proper KDF (Key Derivation Function)
    return combined.hashCode.toString().padLeft(32, '0').substring(0, 32);
  }

  // All messages in a chat use the same shared secret
  static String encryptWithSharedSecret({
    required String plaintext,
    required String userId1,
    required String userId2,
  }) {
    final secret = generateSharedSecret(userId1, userId2);
    final iv = EncryptionService.generateIV();
    
    return EncryptionService.encryptMessage(
      plaintext: plaintext,
      keyBase64: secret,
      ivBase64: iv,
    );
  }
}
```

## 7. Cloud Function for Heart Bar Updates

```javascript
// deploy to Firebase Cloud Functions
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Update heart bar on message written
exports.updateHeartBarOnMessage = functions.firestore
    .document('messages/{chatId}/msgs/{messageId}')
    .onCreate(async (snap, context) => {
  const { chatId } = context.params;
  const db = admin.firestore();
  
  try {
    const heartBarRef = db.collection('heartBars').doc(chatId);
    const heartBarSnap = await heartBarRef.get();
    
    let distance = 0;
    let frequency = 0;
    
    if (heartBarSnap.exists) {
      distance = (heartBarSnap.data().distance || 0) + 2;
      frequency = (heartBarSnap.data().frequency || 0) + 1;
    } else {
      distance = 2;
      frequency = 1;
    }
    
    // Ensure distance doesn't exceed 100
    distance = Math.min(distance, 100);
    
    // Recalculate stage
    let stage = 'connected';
    if (frequency >= 5 && distance > 50) {
      stage = 'close';
    } else if (frequency >= 20 && distance > 75) {
      stage = 'intimate';
    }
    
    await heartBarRef.update({
      distance: distance,
      frequency: frequency,
      stage: stage,
      lastUpdated: admin.firestore.FieldValue.serverTimestamp()
    });
    
  } catch (error) {
    console.error('Error updating heart bar:', error);
  }
});

// Cleanup expired surprise messages
exports.cleanupExpiredSM = functions.pubsub
    .schedule('every 1 hours')
    .onRun(async (context) => {
  const db = admin.firestore();
  const now = admin.firestore.Timestamp.now();
  
  const snapshot = await db.collection('surpriseMessages')
      .where('createdAt', '<', new Date(now.toDate().getTime() - 3600000))
      .where('isRevealed', '==', false)
      .get();
  
  const batch = db.batch();
  snapshot.docs.forEach(doc => {
    batch.delete(doc.ref);
  });
  
  await batch.commit();
});
```

## 8. Complete Example: Sending a Message with All Features

```dart
Future<void> sendCompleteMessage(
  String chatId,
  String currentUserId,
  String receiverId,
  String messageText,
) async {
  try {
    // 1. Create encryption
    final messageEncryption = MessageEncryption.fromPlaintext(messageText);
    
    // 2. Send via service
    await chatService.sendMessage(
      chatId: chatId,
      senderId: currentUserId,
      receiverId: receiverId,
      content: messageText,
      messageType: 'text',
    );
    
    // 3. Update UI (triggers via Riverpod listeners)
    // Stream providers automatically update
    
    // 4. Show typing indicator
    updateTypingStatus(chatId, currentUserId, true);
    
    // 5. Dismiss after completion
    await Future.delayed(const Duration(milliseconds: 300));
    updateTypingStatus(chatId, currentUserId, false);
    
  } catch (e) {
    print('Error: $e');
    rethrow;
  }
}
```

## Firebase Rules Best Practices

1. **Validate data at write time**
2. **Use conditions for sensitive operations**
3. **Rate limit requests**
4. **Archive old messages periodically**
5. **Encrypt sensitive fields**

## Performance Optimization Tips

1. Use pagination for chat list (first 20 chats)
2. Cache recent messages locally on device
3. Compress images before upload
4. Use Firestore offline persistence
5. Limit real-time listeners to active screen only
