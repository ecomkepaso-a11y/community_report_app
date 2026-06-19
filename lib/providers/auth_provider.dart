import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart'; // Add this import
import '../services/firestore_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _errorMessage;
  User? _user;
  UserModel? _userModel; // Use UserModel instead of raw Map

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoggedIn => _user != null;

  // Role-based getters
  UserRole get userRole => _userModel?.role ?? UserRole.citizen;
  bool get isAdmin => _userModel?.isAdmin ?? false;
  bool get isModerator => _userModel?.isModerator ?? false;
  bool get isCitizen => _userModel?.isCitizen ?? true;

  AuthProvider() {
    _auth.authStateChanges().listen((User? user) async {
      _user = user;
      if (user != null) {
        await _loadUserModel(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  // Load user model from Firestore
  Future<void> _loadUserModel(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userModel = UserModel.fromFirestore(doc.data()!, uid);
      } else {
        // Do not auto-create user documents on sign-in; leave as-is if missing.
        // This avoids unexpected writes that could interfere with login.
      }
    } catch (e) {
      print('❌ Error loading user model: $e');
    }
  }

  // Create default user model
  Future<void> _createUserModel(String uid) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        _userModel = UserModel(
          uid: uid,
          email: user.email,
          displayName: user.displayName ?? 'User',
          phoneNumber: user.phoneNumber ?? '',
          photoURL: user.photoURL,
          role: UserRole.citizen,
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(uid)
            .set(_userModel!.toFirestore());
      }
    } catch (e) {
      print('❌ Error creating user model: $e');
    }
  }

  // Sign in with email
  Future<bool> signInWithEmail(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      print('🔐 Attempting to sign in with email: $email');

      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('✅ Sign in successful for user: ${result.user?.uid}');

      _user = result.user;
      await _loadUserModel(result.user!.uid);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      print('❌ FirebaseAuthException: ${e.code}');
      print('❌ Error message: ${e.message}');

      switch (e.code) {
        case 'user-not-found':
          _errorMessage = 'No user found with this email.';
          break;
        case 'wrong-password':
          _errorMessage = 'Incorrect password. Please try again.';
          break;
        case 'invalid-email':
          _errorMessage = 'Invalid email address format.';
          break;
        case 'user-disabled':
          _errorMessage = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          _errorMessage = 'Too many failed attempts. Try again later.';
          break;
        case 'network-request-failed':
          _errorMessage = 'Network error. Check your internet connection.';
          break;
        case 'invalid-credential':
          _errorMessage = 'Invalid email or password.';
          break;
        default:
          _errorMessage = 'Login failed: ${e.message ?? "Unknown error"}';
      }

      notifyListeners();
      return false;
    } catch (e, st) {
      _isLoading = false;
      print('❌ Unexpected error: $e');
      print(st);
      _errorMessage = 'An unexpected error occurred. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // Sign up with email
  Future<bool> signUpWithEmail(
      String name, String email, String password, String phone) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await result.user?.updateDisplayName(name);

      // Create UserModel
      _userModel = UserModel(
        uid: result.user!.uid,
        email: email,
        displayName: name,
        phoneNumber: phone,
        role: UserRole.citizen,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
      );

      // Store in Firestore using FirestoreService helper that writes with auth.uid
      final firestoreService = FirestoreService();
      final created =
          await firestoreService.createUserForCurrentAuth(_userModel!);
      if (!created) {
        print(
            '❌ Failed to create user document for newly signed up user ${result.user!.uid}');
      }

      await result.user?.reload();
      _user = _auth.currentUser;

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      switch (e.code) {
        case 'email-already-in-use':
          _errorMessage = 'Email is already registered.';
          break;
        case 'invalid-email':
          _errorMessage = 'Invalid email address.';
          break;
        case 'weak-password':
          _errorMessage = 'Password is too weak.';
          break;
        default:
          _errorMessage = 'Sign up failed: ${e.message}';
      }

      notifyListeners();
      return false;
    } catch (e, st) {
      _isLoading = false;
      print('❌ Unexpected error (signUp): $e');
      print(st);
      _errorMessage = 'An error occurred. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // Admin sign in (with role check)
  Future<bool> signInAsAdmin(String email, String password) async {
    final success = await signInWithEmail(email, password);

    if (success && !isAdmin) {
      _errorMessage = 'This account does not have admin privileges.';
      await signOut();
      return false;
    }

    return success;
  }

  // Update user role (admin only function)
  Future<bool> updateUserRole(String userId, UserRole newRole) async {
    if (!isAdmin) {
      _errorMessage = 'Only admins can change user roles.';
      notifyListeners();
      return false;
    }

    try {
      await _firestore.collection('users').doc(userId).update({
        'role': UserModel.roleToString(newRole),
      });

      // If updating current user, reload model
      if (userId == _user?.uid) {
        await _loadUserModel(userId);
      }

      return true;
    } catch (e) {
      print('❌ Error updating user role: $e');
      _errorMessage = 'Failed to update user role.';
      notifyListeners();
      return false;
    }
  }

  // Update current user profile for profile / phone / preferences
  Future<bool> updateCurrentUserProfile({
    String? displayName,
    String? phoneNumber,
    Map<String, dynamic>? preferences,
  }) async {
    final uid = _user?.uid;
    if (uid == null) {
      _errorMessage = 'No authenticated user.';
      notifyListeners();
      return false;
    }

    final data = <String, dynamic>{};
    if (displayName != null) data['displayName'] = displayName;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
    if (preferences != null) data['preferences'] = preferences;

    if (data.isEmpty) return false;

    try {
      await _firestore.collection('users').doc(uid).update(data);
      await _loadUserModel(uid);
      if (displayName != null && _user != null) {
        await _user!.updateDisplayName(displayName);
        await _user!.reload();
        _user = _auth.currentUser;
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('❌ Error updating current user profile: $e');
      _errorMessage = 'Failed to update user profile.';
      notifyListeners();
      return false;
    }
  }

  // Toggle user active status (admin only)
  Future<bool> toggleUserStatus(String userId, bool isActive) async {
    if (!isAdmin) {
      _errorMessage = 'Only admins can change user status.';
      notifyListeners();
      return false;
    }

    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': isActive,
      });
      return true;
    } catch (e) {
      print('❌ Error toggling user status: $e');
      return false;
    }
  }

  // Get all users (admin only)
  Future<List<UserModel>> getAllUsers() async {
    if (!isAdmin) {
      print('❌ Non-admin tried to fetch all users');
      return [];
    }

    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.map((doc) {
        return UserModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('❌ Error fetching users: $e');
      return [];
    }
  }

  // Get user statistics (admin only)
  Future<Map<String, dynamic>> getUserStats() async {
    if (!isAdmin) {
      return {};
    }

    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final reportsSnapshot = await _firestore.collection('reports').get();

      final activeUsers = usersSnapshot.docs
          .where((doc) => (doc.data()['isActive'] as bool?) ?? true)
          .length;

      final totalReports = reportsSnapshot.docs.length;
      final pendingReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'pending')
          .length;

      final inProgressReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'in_progress')
          .length;

      final resolvedReports = reportsSnapshot.docs
          .where((doc) => doc.data()['status'] == 'resolved')
          .length;

      return {
        'totalUsers': usersSnapshot.docs.length,
        'activeUsers': activeUsers,
        'totalReports': totalReports,
        'pendingReports': pendingReports,
        'inProgressReports': inProgressReports,
        'resolvedReports': resolvedReports,
      };
    } catch (e) {
      print('❌ Error fetching stats: $e');
      return {};
    }
  }

  // Reset password
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      if (e.code == 'user-not-found') {
        _errorMessage = 'No user found with this email.';
      } else {
        _errorMessage = 'Failed to send reset email.';
      }

      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'An error occurred. Please try again.';
      notifyListeners();
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _user = null;
    _userModel = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Add these getters to your AuthProvider class

  // Add this method to AuthProvider class
  String get displayName {
    if (_userModel?.displayName != null &&
        _userModel!.displayName!.isNotEmpty) {
      return _userModel!.displayName!;
    }
    if (_user?.displayName != null && _user!.displayName!.isNotEmpty) {
      return _user!.displayName!;
    }
    if (_user?.email != null) {
      return _user!.email!.split('@').first;
    }
    return 'User';
  }

  String get initials {
    final name = displayName;
    if (name.isNotEmpty) {
      final parts = name.split(' ');
      if (parts.length > 1) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return name[0].toUpperCase();
    }
    return 'U';
  }
}
