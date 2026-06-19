import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final String category;
  final String status;
  final String userId;
  final String userName;
  final DateTime createdAt;
  final int votes;
  final int comments;
  final List<String>? imageUrls;
  final double? latitude;
  final double? longitude;

  ReportModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.category,
    required this.status,
    required this.userId,
    required this.userName,
    required this.createdAt,
    required this.votes,
    required this.comments,
    this.imageUrls,
    this.latitude,
    this.longitude,
  });

  factory ReportModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ReportModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      location: data['location'] ?? '',
      category: data['category'] ?? 'Other',
      status: data['status'] ?? 'pending',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      votes: data['votes'] ?? 0,
      comments: data['comments'] ?? 0,
      imageUrls: data['imageUrls'] != null ? List<String>.from(data['imageUrls']) : null,
      latitude: data['latitude']?.toDouble(),
      longitude: data['longitude']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'category': category,
      'status': status,
      'userId': userId,
      'userName': userName,
      'createdAt': Timestamp.fromDate(createdAt),
      'votes': votes,
      'comments': comments,
      'imageUrls': imageUrls,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'resolved':
        return 'Resolved';
      default:
        return status;
    }
  }
}