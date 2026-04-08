// lib/models/user_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String? profileImage;
  final String? phoneNumber;
  final String language;
  final String country;
  final String timezone;
  final DateTime createdAt;
  final DateTime lastSeen;
  final List<String> contactsList;
  final String? fcmToken;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.profileImage,
    this.phoneNumber,
    required this.language,
    required this.country,
    required this.timezone,
    required this.createdAt,
    required this.lastSeen,
    required this.contactsList,
    this.fcmToken,
  });

  // Convert to Firestore document
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'profileImage': profileImage,
      'phoneNumber': phoneNumber,
      'language': language,
      'country': country,
      'timezone': timezone,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeen': Timestamp.fromDate(lastSeen),
      'contactsList': contactsList,
      'fcmToken': fcmToken,
    };
  }

  // Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      profileImage: map['profileImage'],
      phoneNumber: map['phoneNumber'],
      language: map['language'] ?? 'en',
      country: map['country'] ?? '',
      timezone: map['timezone'] ?? 'UTC',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSeen: (map['lastSeen'] as Timestamp?)?.toDate() ?? DateTime.now(),
      contactsList: List<String>.from(map['contactsList'] ?? []),
      fcmToken: map['fcmToken'],
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? profileImage,
    String? phoneNumber,
    String? language,
    String? country,
    String? timezone,
    DateTime? createdAt,
    DateTime? lastSeen,
    List<String>? contactsList,
    String? fcmToken,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profileImage: profileImage ?? this.profileImage,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      language: language ?? this.language,
      country: country ?? this.country,
      timezone: timezone ?? this.timezone,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
      contactsList: contactsList ?? this.contactsList,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
