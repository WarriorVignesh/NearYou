// lib/services/surprise_message_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/surprise_message_model.dart';

class SurpriseMessageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const uuid = Uuid();

  // Create a surprise message
  Future<String> createSurpriseMessage({
    required String senderId,
    required String receiverId,
    required String content,
    required int delaySeconds,
    String? mediaUrl,
  }) async {
    try {
      final smId = uuid.v4();
      final now = DateTime.now();
      final revealTime = now.add(Duration(seconds: delaySeconds));

      final surpriseMessageData = {
        'smId': smId,
        'senderId': senderId,
        'receiverId': receiverId,
        'content': content,
        'mediaUrl': mediaUrl,
        'revealTime': Timestamp.fromDate(revealTime),
        'isRevealed': false,
        'reactionImageUrl': null,
        'createdAt': Timestamp.now(),
        'lifespan': 3600, // 1 hour lifetime
      };

      await _firestore
          .collection('surpriseMessages')
          .doc(smId)
          .set(surpriseMessageData);

      return smId;
    } catch (e) {
      throw Exception('Failed to create surprise message: $e');
    }
  }

  // Get pending surprise messages for a user
  Stream<List<SurpriseMessageModel>> getPendingSurpriseMessages(String userId) {
    return _firestore
        .collection('surpriseMessages')
        .where('receiverId', isEqualTo: userId)
        .where('isRevealed', isEqualTo: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              SurpriseMessageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .where((sm) => !sm.isExpired)
          .toList();
    });
  }

  // Get surprise messages ready to reveal
  Stream<List<SurpriseMessageModel>> getReadyToRevealMessages(String userId) {
    return _firestore
        .collection('surpriseMessages')
        .where('receiverId', isEqualTo: userId)
        .where('isRevealed', isEqualTo: false)
        .snapshots()
        .asyncMap((snapshot) async {
      final messages = <SurpriseMessageModel>[];
      
      for (var doc in snapshot.docs) {
        final sm =
            SurpriseMessageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        if (sm.isReadyToReveal && !sm.isExpired) {
          messages.add(sm);
        }
      }
      
      return messages;
    });
  }

  // Reveal surprise message (mark as revealed and optionally add reaction)
  Future<void> revealSurpriseMessage({
    required String smId,
    String? reactionImageUrl,
  }) async {
    try {
      await _firestore.collection('surpriseMessages').doc(smId).update({
        'isRevealed': true,
        'reactionImageUrl': reactionImageUrl,
      });
    } catch (e) {
      throw Exception('Failed to reveal surprise message: $e');
    }
  }

  // Get surprise message by ID
  Future<SurpriseMessageModel?> getSurpriseMessageById(String smId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('surpriseMessages').doc(smId).get();
      
      if (doc.exists) {
        return SurpriseMessageModel.fromMap(
            doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get surprise message: $e');
    }
  }

  // Get count of unrevealed surprise messages
  Future<int> getUnrevealedSMCount(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('surpriseMessages')
          .where('receiverId', isEqualTo: userId)
          .where('isRevealed', isEqualTo: false)
          .get();

      // Filter out expired messages
      int count = 0;
      for (var doc in snapshot.docs) {
        final sm =
            SurpriseMessageModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        if (!sm.isExpired) {
          count++;
        }
      }

      return count;
    } catch (e) {
      throw Exception('Failed to get SM count: $e');
    }
  }

  // Delete expired surprise messages (cleanup)
  Future<void> deleteExpiredMessages() async {
    try {
      final now = Timestamp.now();
      
      QuerySnapshot snapshot = await _firestore
          .collection('surpriseMessages')
          .where('createdAt', isLessThan: now)
          .get();

      for (var doc in snapshot.docs) {
        doc.reference.delete();
      }
    } catch (e) {
      throw Exception('Failed to delete expired messages: $e');
    }
  }

  // Get surprise message statistics
  Future<Map<String, dynamic>> getSurpriseMessageStats(String userId) async {
    try {
      QuerySnapshot sent = await _firestore
          .collection('surpriseMessages')
          .where('senderId', isEqualTo: userId)
          .get();

      QuerySnapshot received = await _firestore
          .collection('surpriseMessages')
          .where('receiverId', isEqualTo: userId)
          .get();

      QuerySnapshot revealed = await _firestore
          .collection('surpriseMessages')
          .where('receiverId', isEqualTo: userId)
          .where('isRevealed', isEqualTo: true)
          .get();

      return {
        'sentCount': sent.docs.length,
        'receivedCount': received.docs.length,
        'revealedCount': revealed.docs.length,
      };
    } catch (e) {
      throw Exception('Failed to get SM stats: $e');
    }
  }
}
