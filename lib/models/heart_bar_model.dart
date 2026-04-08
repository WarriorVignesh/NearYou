// lib/models/heart_bar_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HeartBarModel {
  final String chatId;
  final double distance; // 0-100
  final Color heartColor;
  final int frequency; // number of messages
  final DateTime lastUpdated;
  final String stage; // 'connected', 'close', 'intimate'

  HeartBarModel({
    required this.chatId,
    required this.distance,
    required this.heartColor,
    required this.frequency,
    required this.lastUpdated,
    required this.stage,
  });

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'distance': distance,
      'heartColor': heartColor.value,
      'frequency': frequency,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'stage': stage,
    };
  }

  factory HeartBarModel.fromMap(Map<String, dynamic> map, String chatId) {
    return HeartBarModel(
      chatId: chatId,
      distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
      heartColor: Color(map['heartColor'] ?? Colors.red.value),
      frequency: map['frequency'] ?? 0,
      lastUpdated: (map['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      stage: map['stage'] ?? 'connected',
    );
  }

  // Calculate stage based on distance and frequency
  static String calculateStage(double distance, int frequency) {
    if (frequency < 5) {
      return 'connected';
    } else if (distance > 50 || frequency < 20) {
      return 'close';
    } else {
      return 'intimate';
    }
  }

  // Calculate heart color based on stage
  static Color getHeartColorForStage(String stage) {
    switch (stage) {
      case 'intimate':
        return const Color(0xFFFF1744); // Deep red
      case 'close':
        return const Color(0xFFFF5252); // Medium red
      default:
        return const Color(0xFFEF5350); // Light red
    }
  }

  HeartBarModel copyWith({
    String? chatId,
    double? distance,
    Color? heartColor,
    int? frequency,
    DateTime? lastUpdated,
    String? stage,
  }) {
    return HeartBarModel(
      chatId: chatId ?? this.chatId,
      distance: distance ?? this.distance,
      heartColor: heartColor ?? this.heartColor,
      frequency: frequency ?? this.frequency,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      stage: stage ?? this.stage,
    );
  }
}
