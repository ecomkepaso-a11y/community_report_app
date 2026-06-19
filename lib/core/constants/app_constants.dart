class AppConstants {
  static const String appName = 'Community Report';
  static const String appVersion = '1.0.0';

  // Shared Preferences Keys
  static const String prefUser = 'user';
  static const String prefToken = 'token';
  static const String prefTheme = 'theme_mode';
  static const String prefNotifications = 'notifications_enabled';
  static const String prefOnboardingCompleted = 'onboarding_completed';

  // Report Status
  static const String statusPending = 'pending';
  static const String statusUnderReview = 'under_review';
  static const String statusInProgress = 'in_progress';
  static const String statusResolved = 'resolved';
  static const String statusRejected = 'rejected';

  // Report Status Colors
  static const Map<String, dynamic> statusConfig = {
    'pending': {
      'label': 'Pending',
      'color': 0xFFFFA000, // Amber
      'icon': 'pending'
    },
    'under_review': {
      'label': 'Under Review',
      'color': 0xFF1976D2, // Blue
      'icon': 'visibility'
    },
    'in_progress': {
      'label': 'In Progress',
      'color': 0xFF2E7D32, // Green
      'icon': 'build'
    },
    'resolved': {
      'label': 'Resolved',
      'color': 0xFF388E3C, // Dark Green
      'icon': 'check_circle'
    },
    'rejected': {
      'label': 'Rejected',
      'color': 0xFFD32F2F, // Red
      'icon': 'cancel'
    }
  };

  // Report Categories
  static const List<Map<String, dynamic>> reportCategories = [
    {
      'id': 'road',
      'name': 'Road Infrastructure',
      'icon': 'road',
      'color': 0xFF2E7D32
    },
    {
      'id': 'waste',
      'name': 'Waste Management',
      'icon': 'delete',
      'color': 0xFF1976D2
    },
    {
      'id': 'lighting',
      'name': 'Street Lighting',
      'icon': 'lightbulb',
      'color': 0xFFFFC107
    },
    {
      'id': 'water',
      'name': 'Water Supply',
      'icon': 'water_drop',
      'color': 0xFF00ACC1
    },
    {
      'id': 'safety',
      'name': 'Public Safety',
      'icon': 'security',
      'color': 0xFFD32F2F
    },
    {
      'id': 'noise',
      'name': 'Noise Pollution',
      'icon': 'volume_up',
      'color': 0xFF7B1FA2
    },
    {
      'id': 'air',
      'name': 'Air Pollution',
      'icon': 'cloud',
      'color': 0xFF546E7A
    },
    {
      'id': 'health',
      'name': 'Public Health',
      'icon': 'local_hospital',
      'color': 0xFFC2185B
    },
    {
      'id': 'education',
      'name': 'Education',
      'icon': 'school',
      'color': 0xFFF57C00
    },
    {
      'id': 'other',
      'name': 'Other',
      'icon': 'more_horiz',
      'color': 0xFF757575
    }
  ];

  // Issue Priorities
  static const List<Map<String, dynamic>> priorities = [
    {
      'id': 'low',
      'name': 'Low',
      'color': 0xFF4CAF50,
      'icon': 'arrow_downward'
    },
    {
      'id': 'medium',
      'name': 'Medium',
      'color': 0xFFFFC107,
      'icon': 'remove'
    },
    {
      'id': 'high',
      'name': 'High',
      'color': 0xFFFF9800,
      'icon': 'arrow_upward'
    },
    {
      'id': 'critical',
      'name': 'Critical',
      'color': 0xFFF44336,
      'icon': 'warning'
    }
  ];

  // API Endpoints
  static const String baseUrl = 'https://api.communityreport.com/v1';
}

