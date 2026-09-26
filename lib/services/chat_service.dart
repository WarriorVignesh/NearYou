// lib/services/chat_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../models/heart_bar_model.dart';
import 'encryption_service.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const uuid = Uuid();

  // Create or get a chat between two users
  Future<String> createOrGetChat({
    required String userId1,
    required String userId2,
  }) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null ||
          ![userId1, userId2].contains(currentUserId) ||
          userId1 == userId2) {
        throw StateError('A signed-in participant is required to create a chat.');
      }
      // Ensure consistent chat ID regardless of user order
      final chatId =
          userId1.compareTo(userId2) < 0 ? '$userId1-$userId2' : '$userId2-$userId1';

      DocumentSnapshot chatDoc =
          await _firestore.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        // Create new chat
        await _firestore.collection('chats').doc(chatId).set({
          'chatId': chatId,
          'participants': [userId1, userId2],
          'createdAt': Timestamp.now(),
          'lastMessage': '',
          'lastMessageTime': Timestamp.now(),
          'heartDistance': 0.0,
        });

        // Create heart bar for this chat
        await _firestore.collection('heartBars').doc(chatId).set({
          'chatId': chatId,
          'distance': 0.0,
          'heartColor': 0xFFEF5350,
          'frequency': 0,
          'lastUpdated': Timestamp.now(),
          'stage': 'connected',
        });
      }

      return chatId;
    } catch (e) {
      throw Exception('Failed to create/get chat: $e');
    }
  }

  // Send a message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String content,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserId == null || currentUserId != senderId) {
        throw StateError('The sender must be the signed-in user.');
      }
      final chatRef = _firestore.collection('chats').doc(chatId);
      final chatSnapshot = await chatRef.get();
      final participants = List<String>.from(
        (chatSnapshot.data()?['participants'] as List<dynamic>?) ?? const [],
      );
      if (!chatSnapshot.exists ||
          !participants.contains(senderId) ||
          !participants.contains(receiverId)) {
        throw StateError('Both users must belong to this chat.');
      }

      final messageId = uuid.v4();
      
      // Encrypt message content
      final messageEncryption = MessageEncryption.fromPlaintext(content);

      // Create message document
      final messageData = {
        'messageId': messageId,
        'chatId': chatId,
        'senderId': senderId,
        'receiverId': receiverId,
        'encryptedContent': messageEncryption.encryptedContent,
        'encryptionKey': messageEncryption.encryptionKey,
        'encryptionIV': messageEncryption.encryptionIV,
        'messageType': messageType,
        'timestamp': Timestamp.now(),
        'isRead': false,
        'reactions': [],
        'mediaUrl': mediaUrl,
      };

      // Save message to subcollection
      final batch = _firestore.batch();
      batch.set(
        _firestore.collection('messages').doc(chatId).collection('msgs').doc(messageId),
        messageData,
      );
      batch.update(chatRef, {
        'lastMessage': content.length > 50
            ? '${content.substring(0, 50)}...'
            : content,
        'lastMessageTime': Timestamp.now(),
      });
      await batch.commit();

      // The message is already committed. A failed indicator update must not
      // report the send as failed and encourage the user to send a duplicate.
      try {
        await _updateHeartBarFrequency(chatId);
      } catch (_) {
        // The heart bar can recover on the next successful message.
      }
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  // Get messages for a chat (real-time)
  Stream<List<MessageModel>> getMessages(String chatId) {
    return _firestore
        .collection('messages')
        .doc(chatId)
        .collection('msgs')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Mark message as read
  Future<void> markMessageAsRead({
    required String chatId,
    required String messageId,
  }) async {
    try {
      await _firestore
          .collection('messages')
          .doc(chatId)
          .collection('msgs')
          .doc(messageId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  // Update heart bar frequency
  Future<void> _updateHeartBarFrequency(String chatId) async {
    try {
      final heartBarRef = _firestore.collection('heartBars').doc(chatId);
      await _firestore.runTransaction((transaction) async {
        final heartBarDoc = await transaction.get(heartBarRef);
        if (!heartBarDoc.exists) return;

        final data = heartBarDoc.data() ?? <String, dynamic>{};
        final currentFrequency = (data['frequency'] as num?)?.toInt() ?? 0;
        final currentDistance = (data['distance'] as num?)?.toDouble() ?? 0.0;
        final newFrequency = currentFrequency + 1;
        final newDistance = (currentDistance + 2.0).clamp(0.0, 100.0).toDouble();
        final newStage = HeartBarModel.calculateStage(newDistance, newFrequency);
        final newColor = HeartBarModel.getHeartColorForStage(newStage);

        transaction.update(heartBarRef, {
          'distance': newDistance,
          'frequency': newFrequency,
          'stage': newStage,
          'heartColor': newColor.value,
          'lastUpdated': Timestamp.now(),
        });
      });
    } catch (e) {
      throw Exception('Failed to update heart bar: $e');
    }
  }

  // Get heart bar for a chat
  Stream<HeartBarModel?> getHeartBar(String chatId) {
    return _firestore
        .collection('heartBars')
        .doc(chatId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return HeartBarModel.fromMap(snapshot.data() as Map<String, dynamic>, chatId);
      }
      return null;
    });
  }

  // Get all chats for a user
  Stream<List<ChatModel>> getChatsForUser(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      final chats = snapshot.docs
          .map((doc) => ChatModel.fromMap(doc.data(), doc.id))
          .toList();
      chats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      return chats;
    });
  }

  // Search for existing chat
  Future<String?> searchChatsByPhoneNumber(String phoneNumber) async {
    try {
      // Query users by phone number
      QuerySnapshot userQuery = await _firestore
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        return userQuery.docs.first.id;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to search user: $e');
    }
  }

  // Add a reaction to a message
  Future<void> addReaction({
    required String chatId,
    required String messageId,
    required String userId,
    required String emoji,
  }) async {
    try {
      await _firestore
          .collection('messages')
          .doc(chatId)
          .collection('msgs')
          .doc(messageId)
          .update({
        'reactions': FieldValue.arrayUnion([
          {'userId': userId, 'emoji': emoji}
        ])
      });
    } catch (e) {
      throw Exception('Failed to add reaction: $e');
    }
  }
}
