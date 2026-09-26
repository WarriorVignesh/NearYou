// lib/models/message_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String messageId;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String encryptedContent;
  final String? encryptionKey;
  final String? encryptionIV;
  final String messageType; // 'text', 'image', 'surprise'
  final DateTime timestamp;
  final bool isRead;
  final List<Map<String, String>>? reactions; // [{userId, emoji}, ...]
  final String? mediaUrl;

  MessageModel({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.encryptedContent,
    this.encryptionKey,
    this.encryptionIV,
    required this.messageType,
    required this.timestamp,
    required this.isRead,
    this.reactions,
    this.mediaUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'encryptedContent': encryptedContent,
      if (encryptionKey != null) 'encryptionKey': encryptionKey,
      if (encryptionIV != null) 'encryptionIV': encryptionIV,
      'messageType': messageType,
      'timestamp': Timestamp.fromDate(timestamp),
      'isRead': isRead,
      'reactions': reactions,
      'mediaUrl': mediaUrl,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map, String messageId) {
    final rawReactions = map['reactions'];
    final reactions = rawReactions is Iterable
        ? rawReactions
            .whereType<Map>()
            .map((reaction) => reaction.map(
                  (key, value) => MapEntry(key.toString(), value.toString()),
                ))
            .toList()
        : <Map<String, String>>[];
    return MessageModel(
      messageId: messageId,
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      encryptedContent: map['encryptedContent'] ?? '',
      encryptionKey: map['encryptionKey'] as String?,
      encryptionIV: map['encryptionIV'] as String?,
      messageType: map['messageType'] ?? 'text',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] as bool? ?? false,
      reactions: reactions,
      mediaUrl: map['mediaUrl'],
    );
  }

  MessageModel copyWith({
    String? messageId,
    String? chatId,
    String? senderId,
    String? receiverId,
    String? encryptedContent,
    String? encryptionKey,
    String? encryptionIV,
    String? messageType,
    DateTime? timestamp,
    bool? isRead,
    List<Map<String, String>>? reactions,
    String? mediaUrl,
  }) {
    return MessageModel(
      messageId: messageId ?? this.messageId,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      encryptedContent: encryptedContent ?? this.encryptedContent,
      encryptionKey: encryptionKey ?? this.encryptionKey,
      encryptionIV: encryptionIV ?? this.encryptionIV,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      reactions: reactions ?? this.reactions,
      mediaUrl: mediaUrl ?? this.mediaUrl,
    );
  }
}
