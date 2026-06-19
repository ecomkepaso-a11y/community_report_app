import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole {
  citizen,
  admin,
  moderator,
}

class UserModel {
  final String uid;
  final String? email;
  final String? displayName;
  final String? phoneNumber;
  final String? photoURL;
  final UserRole role;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final Map<String, dynamic>? metadata;
  final int reportsCount;
  final int confirmations;

  UserModel({
    required this.uid,
    this.email,
    this.displayName,
    this.phoneNumber,
    this.photoURL,
    this.role = UserRole.citizen,
    this.isActive = true,
    required this.createdAt,
    this.lastLogin,
    this.metadata,
    this.reportsCount = 0,
    this.confirmations = 0,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,

      email: data['email'] as String?,

      // Accept both name and displayName
      displayName: data['displayName'] as String? ?? data['name'] as String?,

      // Accept both phone and phoneNumber
      phoneNumber: data['phoneNumber'] as String? ?? data['phone'] as String?,

      photoURL: data['photoURL'] as String?,

      role: _stringToRole(data['role'] as String? ?? 'citizen'),

      isActive: data['isActive'] as bool? ?? true,

      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),

      lastLogin: (data['lastLogin'] as Timestamp?)?.toDate(),

      metadata: data['metadata'] != null
          ? Map<String, dynamic>.from(data['metadata'])
          : null,

      reportsCount: data['reportsCount'] as int? ?? 0,

      confirmations: data['confirmations'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': displayName,
      'phone': phoneNumber,
      'photoURL': photoURL,
      'role': roleToString(role),
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLogin': lastLogin != null ? Timestamp.fromDate(lastLogin!) : null,
      'metadata': metadata,
      'reportsCount': reportsCount,
      'confirmations': confirmations,
    };
  }

  static UserRole _stringToRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'moderator':
        return UserRole.moderator;
      default:
        return UserRole.citizen;
    }
  }

  static String roleToString(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.moderator:
        return 'moderator';
      case UserRole.citizen:
        return 'citizen';
    }
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isModerator => role == UserRole.moderator || role == UserRole.admin;
  bool get isCitizen => role == UserRole.citizen;
}