import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class RouteGuard {
  static Widget protect({
    required BuildContext context,
    required Widget child,
    List<UserRole> allowedRoles = const [UserRole.citizen],
    Widget? fallback,
  }) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    if (!authProvider.isLoggedIn) {
      // Not logged in - redirect to login
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return fallback ?? const SizedBox.shrink();
    }
    
    if (!allowedRoles.contains(authProvider.userModel?.role)) {
      // Role not authorized - show access denied or redirect
      return fallback ?? const AccessDeniedScreen();
    }
    
    return child;
  }

  static Widget protectAdmin({
    required BuildContext context,
    required Widget child,
    Widget? fallback,
  }) {
    return protect(
      context: context,
      child: child,
      allowedRoles: const [UserRole.admin],
      fallback: fallback,
    );
  }

  static Widget protectModerator({
    required BuildContext context,
    required Widget child,
    Widget? fallback,
  }) {
    return protect(
      context: context,
      child: child,
      allowedRoles: const [UserRole.admin, UserRole.moderator],
      fallback: fallback,
    );
  }
}

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 80,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 24),
            const Text(
              'Access Denied',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'You do not have permission to access this page.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/home');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }
}