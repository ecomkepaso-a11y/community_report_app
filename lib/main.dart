import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Add this import
import 'firebase_options.dart';

import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/report_provider.dart';
import 'providers/notification_provider.dart';

import 'views/profile/profile_screen.dart';
import 'views/splash/splash_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/signup_screen.dart';
import 'views/auth/forgot_password_screen.dart';
import 'views/home/home_screen.dart';
import 'views/report/report_details_screen.dart';
import 'views/profile/change_phone_screen.dart';
import 'views/profile/edit_profile_screen.dart';
import 'views/profile/preferences_screen.dart';

import 'services/notification_service.dart';
import 'services/firestore_service.dart';
import 'views/notifications/notifications_screen.dart';
import 'views/admin/admin_dashboard.dart';
import '../../models/report_model.dart'; // Add this import

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // App Check activation removed to restore original login behavior during development.

  // Initialize Notification Service
  final notificationService = NotificationService();

  await notificationService.initialize(
    onTap: (response) async {
      print('🔔 Notification tapped: ${response.payload}');

      if (response.payload != null && response.payload!.isNotEmpty) {
        // FIXED: Fetch the report from Firestore instead of passing a map
        final firestoreService = FirestoreService();
        final reportData = await firestoreService.getReport(response.payload!);

        if (reportData != null && navigatorKey.currentContext != null) {
          // Create ReportModel from the data
          final report = ReportModel.fromFirestore(
              reportData, reportData['id'] ?? response.payload!);

          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => ReportDetailsScreen(report: report),
            ),
          );
        } else {
          // Fallback if report not found
          ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
            const SnackBar(
              content: Text('Report not found'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    },
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ReportProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        // Removed duplicate ReportProvider
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            navigatorKey: navigatorKey,
            title: 'Community Report',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              primarySwatch: Colors.green,
              scaffoldBackgroundColor: Colors.white,
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              '/login': (_) => const LoginScreen(),
              '/signup': (_) => const SignupScreen(),
              '/forgot-password': (_) => const ForgotPasswordScreen(),
              '/home': (_) => const HomeScreen(),
              '/profile': (_) => const ProfileScreen(),
              '/edit-profile': (_) => const EditProfileScreen(),
              '/notifications': (_) => const NotificationsScreen(),
              '/change-phone': (_) => const ChangePhoneScreen(),
              '/preference-screen': (_) => const PreferencesScreen(),
              '/admin': (_) => const AdminDashboard(),
            },
          );
        },
      ),
    );
  }
}
