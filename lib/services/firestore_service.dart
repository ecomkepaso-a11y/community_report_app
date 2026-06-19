import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import "../models/report_model.dart";

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // ================= USER OPERATIONS =================

  Stream<UserModel?> userStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      return UserModel.fromFirestore(data, doc.id);
    });
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      return UserModel.fromFirestore(data, doc.id);
    } catch (e) {
      debugPrint("Get user error: $e");
      return null;
    }
  }

  Future<bool> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('users').doc(uid).update(data);
      return true;
    } catch (e) {
      debugPrint("Update user error: $e");
      return false;
    }
  }

  Future<bool> createUser(UserModel user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(user.toFirestore());
      return true;
    } catch (e) {
      debugPrint("Create user error: $e");
      return false;
    }
  }

  /// Create a user document with an auto-generated id (returns the new doc id or null)
  Future<String?> createUserWithAutoId(UserModel user) async {
    try {
      final docRef =
          await _firestore.collection('users').add(user.toFirestore());
      return docRef.id;
    } catch (e) {
      debugPrint("Create user (auto id) error: $e");
      // Provide a clearer hint when permissions are the cause
      if (e.toString().toLowerCase().contains('permission-denied')) {
        debugPrint(
            'Create user failed: permission denied. Server-side admin creation or signup required.');
      }
      return null;
    }
  }

  /// Create a user document using the currently authenticated user's UID.
  /// Returns true on success.
  Future<bool> createUserForCurrentAuth(UserModel user) async {
    final uid = currentUserId;
    if (uid == null) {
      debugPrint('createUserForCurrentAuth: no authenticated user');
      return false;
    }

    try {
      await _firestore.collection('users').doc(uid).set(user.toFirestore());
      return true;
    } catch (e) {
      debugPrint('Create user (for current auth) error: $e');
      if (e.toString().toLowerCase().contains('permission-denied')) {
        debugPrint(
            'Permission denied: ensure rules allow creation for auth.uid == doc id or use server-side admin create.');
      }
      return false;
    }
  }

  Future<bool> deleteUser(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).delete();
      return true;
    } catch (e) {
      debugPrint("Delete user error: $e");
      return false;
    }
  }

  Stream<List<UserModel>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return UserModel.fromFirestore(data, doc.id);
      }).toList();
    });
  }

  // ================= REPORT OPERATIONS =================

  Stream<List<Map<String, dynamic>>> getReportsStream() {
    // Try ordering by createdAt; if the query fails due to index or type issues,
    // fall back to an unordered stream and sort client-side.
    try {
      final stream = _firestore
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        debugPrint('getReportsStream (ordered): docs=${snapshot.docs.length}');
        if (snapshot.docs.isNotEmpty) {
          debugPrint('getReportsStream sample id=${snapshot.docs.first.id}');
        }
        return snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
      });

      return stream;
    } catch (e) {
      debugPrint('getReportsStream ordered query failed: $e — falling back');
      return _firestore.collection('reports').snapshots().map((snapshot) {
        debugPrint('getReportsStream (fallback): docs=${snapshot.docs.length}');
        final list = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();

        // Sort client-side by createdAt if present
        list.sort((a, b) {
          final aTs = a['createdAt'];
          final bTs = b['createdAt'];
          if (aTs is Timestamp && bTs is Timestamp) return bTs.compareTo(aTs);
          return 0;
        });

        return list;
      });
    }
  }

  Stream<List<Map<String, dynamic>>> getFilteredReportsStream(String status) {
    Query query =
        _firestore.collection('reports').orderBy('createdAt', descending: true);

    if (status != 'All') {
      query = query.where('status', isEqualTo: status.toLowerCase());
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<Map<String, dynamic>?> getReport(String reportId) async {
    try {
      final doc = await _firestore.collection('reports').doc(reportId).get();

      if (!doc.exists) return null;

      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;

      return data;
    } catch (e) {
      debugPrint("Get report error: $e");
      return null;
    }
  }

  Future<String?> createReport(Map<String, dynamic> reportData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      final userData = userDoc.data();
      final userName = userData?['name'] ?? user.email ?? "Anonymous";

      final docRef = await _firestore.collection('reports').add({
        ...reportData,
        "userId": user.uid,
        "userName": userName,
        "createdAt": FieldValue.serverTimestamp(),
        "votes": 0,
        "comments": 0,
        "status": "pending",
      });

      return docRef.id;
    } catch (e) {
      debugPrint("Create report error: $e");
      return null;
    }
  }

  Future<bool> updateReport(String reportId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('reports').doc(reportId).update(data);
      return true;
    } catch (e) {
      debugPrint("Update report error: $e");
      return false;
    }
  }

  Future<bool> upvoteReport(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).update({
        "votes": FieldValue.increment(1),
      });

      return true;
    } catch (e) {
      debugPrint("Upvote error: $e");
      return false;
    }
  }

  Future<bool> deleteReport(String reportId) async {
    try {
      await _firestore.collection('reports').doc(reportId).delete();
      return true;
    } catch (e) {
      debugPrint("Delete report error: $e");
      return false;
    }
  }

  // ================= COMMENTS =================

  Stream<List<Map<String, dynamic>>> getCommentsStream(String reportId) {
    return _firestore
        .collection('reports')
        .doc(reportId)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<bool> addComment(String reportId, String text) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDocRef = _firestore.collection('users').doc(user.uid);
      final userDoc = await userDocRef.get();

      final userData = userDoc.data();
      final userName =
          userData?['name'] ?? user.displayName ?? user.email ?? "Anonymous";

      debugPrint(
          '📝 addComment: user=${user.uid}, report=$reportId, userName=$userName');

      final docRef = await _firestore
          .collection('reports')
          .doc(reportId)
          .collection('comments')
          .add({
        "text": text,
        "userId": user.uid,
        "userName": userName,
        "createdAt": FieldValue.serverTimestamp(),
      });

      debugPrint('📝 addComment: comment created id=${docRef.id}');

      await _firestore.collection('reports').doc(reportId).update({
        "comments": FieldValue.increment(1),
      });

      return true;
    } catch (e) {
      debugPrint("Add comment error: $e");
      return false;
    }
  }

  // Add this method to FirestoreService class

// Delete comment
  Future<bool> deleteComment(String reportId, String commentId) async {
    try {
      await _firestore
          .collection('reports')
          .doc(reportId)
          .collection('comments')
          .doc(commentId)
          .delete();

      // Decrement comment count
      await _firestore.collection('reports').doc(reportId).update({
        'comments': FieldValue.increment(-1),
      });

      return true;
    } catch (e) {
      print('❌ Error deleting comment: $e');
      return false;
    }
  }

// Add this method to FirestoreService class

// Get user's reports
  Future<List<ReportModel>> getUserReports(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('reports')
          .where('userId', isEqualTo: userId)
          .get();

      final reports = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ReportModel.fromFirestore(data, doc.id);
      }).toList();

      // Sort client-side to avoid composite index requirements.
      reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return reports;
    } catch (e) {
      print('❌ Error getting user reports: $e');
      return [];
    }
  }

  // ================= NOTIFICATIONS =================

  Stream<List<Map<String, dynamic>>> getUserNotifications(String userId) {
    return _firestore
        .collection("notifications")
        .where("userId", isEqualTo: userId)
        // Avoid requiring a composite index for a simple userId filter.
        // We'll sort locally by createdAt to keep newest first.
        .snapshots()
        .map((snapshot) {
      final notifications = snapshot.docs.map((doc) {
        final data = doc.data();
        data["id"] = doc.id;
        return data;
      }).toList();

      notifications.sort((a, b) {
        final aTs = a['createdAt'];
        final bTs = b['createdAt'];

        if (aTs is Timestamp && bTs is Timestamp) {
          return bTs.compareTo(aTs);
        }
        if (aTs is DateTime && bTs is DateTime) {
          return bTs.compareTo(aTs);
        }
        return 0;
      });

      return notifications;
    });
  }

  Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection("notifications").doc(notificationId).update({
        "isRead": true,
      });

      return true;
    } catch (e) {
      debugPrint("Notification read error: $e");
      return false;
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection("notifications").doc(notificationId).delete();
      return true;
    } catch (e) {
      debugPrint("Delete notification error: $e");
      return false;
    }
  }

  Future<bool> createNotification({
    required String userId,
    required String title,
    required String body,
    String? reportId,
  }) async {
    try {
      await _firestore.collection("notifications").add({
        "userId": userId,
        "title": title,
        "body": body,
        "reportId": reportId,
        "isRead": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint("Create notification error: $e");
      return false;
    }
  }

  /// Send notification documents to target users (admin-only action expected)
  /// target: 'all' | 'active' | 'citizen' | 'moderator' | 'admin' | specific role
  Future<bool> sendNotificationToTargets({
    required String target,
    required String title,
    required String body,
    String? specificUserId,
  }) async {
    try {
      final batch = _firestore.batch();

      if (target == 'user') {
        // Send to a specific user id when provided
        if (specificUserId == null || specificUserId.isEmpty) {
          debugPrint(
              'sendNotificationToTargets: specificUserId required for target=user');
          return false;
        }

        final notifRef = _firestore.collection('notifications').doc();
        batch.set(notifRef, {
          'userId': specificUserId,
          'title': title,
          'body': body,
          'isRead': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        Query usersQuery = _firestore.collection('users');

        if (target == 'citizen') {
          usersQuery = usersQuery.where('role', isEqualTo: 'citizen');
        } else if (target == 'moderator') {
          usersQuery = usersQuery.where('role', isEqualTo: 'moderator');
        } else if (target == 'admin') {
          usersQuery = usersQuery.where('role', isEqualTo: 'admin');
        } // 'all' or other -> no filter (send to all)

        final usersSnapshot = await usersQuery.get();

        for (final doc in usersSnapshot.docs) {
          final userId = doc.id;
          final notifRef = _firestore.collection('notifications').doc();
          batch.set(notifRef, {
            'userId': userId,
            'title': title,
            'body': body,
            'isRead': false,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      }

      await batch.commit();
      return true;
    } catch (e) {
      debugPrint('Send notification to targets error: $e');
      return false;
    }
  }

  // ================= CATEGORIES =================

  Stream<List<Map<String, dynamic>>> getCategoriesStream() {
    return _firestore.collection("categories").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data["id"] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<bool> addCategory(String name, Color color) async {
    try {
      await _firestore.collection("categories").add({
        "name": name,
        "color": color.value,
        "count": 0,
        "createdAt": FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint("Add category error: $e");
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection("categories").doc(categoryId).delete();
      return true;
    } catch (e) {
      debugPrint("Delete category error: $e");
      return false;
    }
  }

  // ================= ADMIN DASHBOARD =================

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final reportsSnapshot = await _firestore.collection("reports").get();
      final usersSnapshot = await _firestore.collection("users").get();

      final totalReports = reportsSnapshot.docs.length;
      final totalUsers = usersSnapshot.docs.length;

      final pendingReports = reportsSnapshot.docs
          .where((doc) => doc.data()["status"] == "pending")
          .length;

      final resolvedReports = reportsSnapshot.docs
          .where((doc) => doc.data()["status"] == "resolved")
          .length;

      final inProgressReports = reportsSnapshot.docs
          .where((doc) => doc.data()["status"] == "in_progress")
          .length;

      return {
        "totalReports": totalReports,
        "totalUsers": totalUsers,
        "pendingReports": pendingReports,
        "resolvedReports": resolvedReports,
        "inProgressReports": inProgressReports,
      };
    } catch (e) {
      debugPrint("Dashboard stats error: $e");
      return {};
    }
  }
}
