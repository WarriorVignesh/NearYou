// lib/models/surprise_message_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class SurpriseMessageModel {
  final String smId;
  final String senderId;
  final String receiverId;
  final String content;
  final String? mediaUrl;
  final DateTime revealTime;
  final bool isRevealed;
  final String? reactionImageUrl;
  final DateTime createdAt;
  final int lifespan; // in seconds

  SurpriseMessageModel({
    required this.smId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.mediaUrl,
    required this.revealTime,
    required this.isRevealed,
    this.reactionImageUrl,
    required this.createdAt,
    required this.lifespan,
  });

  Map<String, dynamic> toMap() {
    return {
      'smId': smId,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'mediaUrl': mediaUrl,
      'revealTime': Timestamp.fromDate(revealTime),
      'isRevealed': isRevealed,
      'reactionImageUrl': reactionImageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lifespan': lifespan,
    };
  }

  factory SurpriseMessageModel.fromMap(
      Map<String, dynamic> map, String smId) {
    return SurpriseMessageModel(
      smId: smId,
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      content: map['content'] ?? '',
      mediaUrl: map['mediaUrl'],
      revealTime: (map['revealTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRevealed: map['isRevealed'] ?? false,
      reactionImageUrl: map['reactionImageUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lifespan: map['lifespan'] ?? 60,
    );
  }

  bool get isExpired {
    return DateTime.now().isAfter(createdAt.add(Duration(seconds: lifespan)));
  }

  bool get isReadyToReveal {
    return DateTime.now().isAfter(revealTime) && !isRevealed;
  }

  Duration get timeUntilReveal {
    final now = DateTime.now();
    if (now.isAfter(revealTime)) {
      return Duration.zero;
    }
    return revealTime.difference(now);
  }
}
