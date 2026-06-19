// seed_script.dart
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'lib/firebase_options.dart';

void main() async {
  print('🚀 Starting Firebase seeding process...');
  print('====================================');
  
  try {
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase initialized successfully');

    // Run seeders
    await seedCategories();
    await seedReports();
    
    print('====================================');
    print('🎉 ALL DATA SEEDED SUCCESSFULLY!');
    print('====================================');
  } catch (e) {
    print('❌ Error during seeding: $e');
  }
}

Future<void> seedCategories() async {
  print('\n📁 Seeding categories...');
  final firestore = FirebaseFirestore.instance;
  
  // Check if categories already exist
  final existingCategories = await firestore.collection('categories').limit(1).get();
  if (existingCategories.docs.isNotEmpty) {
    print('⚠️ Categories already exist. Skipping...');
    return;
  }

  final categories = [
    {'name': 'Road Infrastructure', 'color': Colors.orange.value, 'count': 0},
    {'name': 'Water Supply', 'color': Colors.blue.value, 'count': 0},
    {'name': 'Street Lighting', 'color': Colors.green.value, 'count': 0},
    {'name': 'Waste Management', 'color': Colors.brown.value, 'count': 0},
    {'name': 'Public Safety', 'color': Colors.red.value, 'count': 0},
    {'name': 'Noise Pollution', 'color': Colors.purple.value, 'count': 0},
    {'name': 'Air Pollution', 'color': Colors.teal.value, 'count': 0},
    {'name': 'Public Health', 'color': Colors.pink.value, 'count': 0},
  ];

  for (var category in categories) {
    await firestore.collection('categories').add({
      ...category,
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('  ✅ Added category: ${category['name']}');
  }
  print('✅ Categories seeding complete (${categories.length} categories)');
}

Future<void> seedReports() async {
  print('\n📝 Seeding reports...');
  final firestore = FirebaseFirestore.instance;
  
  // IMPORTANT: You need to replace this with a REAL user ID from your Firebase Auth
  // Go to Firebase Console → Authentication → Copy a user UID
  final String userId = 'YOUR_USER_ID_HERE'; // <-- REPLACE THIS!
  final String userName = 'Demo User'; // <-- You can change this
  
  if (userId == 'YOUR_USER_ID_HERE') {
    print('❌ ERROR: You must replace YOUR_USER_ID_HERE with a real user UID');
    print('  1. Go to Firebase Console');
    print('  2. Click on "Authentication"');
    print('  3. Find a user and copy their UID');
    print('  4. Replace "YOUR_USER_ID_HERE" in this script');
    return;
  }

  // Check if reports already exist
  final existingReports = await firestore.collection('reports').limit(1).get();
  if (existingReports.docs.isNotEmpty) {
    print('⚠️ Reports already exist. Skipping...');
    return;
  }

  final reports = [
    {
      'title': 'Pothole on Main Street',
      'description':
          'Large pothole causing traffic issues near the roundabout. It has been there for 2 weeks and is getting worse with the rain.',
      'location': 'Main Street, Douala',
      'category': 'Road Infrastructure',
      'status': 'pending',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 12,
      'comments': 3,
      'imageUrls': [],
      'latitude': 4.0511,
      'longitude': 9.7679,
    },
    {
      'title': 'Water Supply Disruption',
      'description':
          'No water supply in the neighborhood for the past 3 days. Many families are affected.',
      'location': 'Bastos Quarter, Yaoundé',
      'category': 'Water Supply',
      'status': 'in_progress',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 25,
      'comments': 7,
      'imageUrls': [],
      'latitude': 3.8667,
      'longitude': 11.5167,
    },
    {
      'title': 'Street Light Not Working',
      'description':
          'Street lights on Avenue Kennedy have been off for a week, making the area unsafe at night.',
      'location': 'Avenue Kennedy, Douala',
      'category': 'Street Lighting',
      'status': 'resolved',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 8,
      'comments': 1,
      'imageUrls': [],
      'latitude': 4.0511,
      'longitude': 9.7679,
    },
    {
      'title': 'Broken Sewage Pipe',
      'description':
          'Sewage pipe burst on Rue de la Paix, causing foul smell and health hazard.',
      'location': 'Rue de la Paix, Douala',
      'category': 'Waste Management',
      'status': 'pending',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 5,
      'comments': 2,
      'imageUrls': [],
      'latitude': 4.0411,
      'longitude': 9.6879,
    },
    {
      'title': 'Noise Pollution from Bar',
      'description':
          'Bar plays loud music until 4am every weekend, disturbing residents.',
      'location': 'Bonanjo, Douala',
      'category': 'Noise Pollution',
      'status': 'in_progress',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 15,
      'comments': 4,
      'imageUrls': [],
      'latitude': 4.0444,
      'longitude': 9.6844,
    },
    {
      'title': 'Abandoned Vehicle',
      'description':
          'Abandoned car on side of road for over a month, collecting trash and breeding mosquitoes.',
      'location': 'Mvog-Mbi, Yaoundé',
      'category': 'Waste Management',
      'status': 'pending',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 3,
      'comments': 0,
      'imageUrls': [],
      'latitude': 3.8617,
      'longitude': 11.5217,
    },
    {
      'title': 'Fallen Tree Blocking Road',
      'description':
          'Large tree fell across road after storm, blocking access to neighborhood.',
      'location': 'Bonaberi, Douala',
      'category': 'Road Infrastructure',
      'status': 'resolved',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 18,
      'comments': 5,
      'imageUrls': [],
      'latitude': 4.0811,
      'longitude': 9.6679,
    },
    {
      'title': 'Illegal Dumping Site',
      'description':
          'People dumping trash in empty lot, causing health hazard and bad smell.',
      'location': 'Nkolbisson, Yaoundé',
      'category': 'Waste Management',
      'status': 'pending',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 21,
      'comments': 6,
      'imageUrls': [],
      'latitude': 3.8917,
      'longitude': 11.5017,
    },
    {
      'title': 'Broken Traffic Light',
      'description':
          'Traffic light at busy intersection not working, causing accidents and traffic jams.',
      'location': 'Mfoundi, Yaoundé',
      'category': 'Road Infrastructure',
      'status': 'in_progress',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 32,
      'comments': 8,
      'imageUrls': [],
      'latitude': 3.8767,
      'longitude': 11.5267,
    },
    {
      'title': 'Open Manhole Cover',
      'description':
          'Manhole cover missing on sidewalk, dangerous for pedestrians especially at night.',
      'location': 'Bonapriso, Douala',
      'category': 'Public Safety',
      'status': 'resolved',
      'userId': userId,
      'userName': userName,
      'createdAt': FieldValue.serverTimestamp(),
      'votes': 14,
      'comments': 2,
      'imageUrls': [],
      'latitude': 4.0611,
      'longitude': 9.7179,
    },
  ];

  print('  Adding ${reports.length} reports...');
  
  for (var report in reports) {
    await firestore.collection('reports').add(report);
    print('  ✅ Added report: ${report['title']}');
  }
  
  print('✅ Reports seeding complete (${reports.length} reports)');
}