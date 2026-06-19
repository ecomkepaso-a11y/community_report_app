import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _allowGuestReports = true;
  bool _requireApproval = false;
  bool _autoResolveAfterDays = true;
  double _autoResolveDays = 30;
  String _defaultLanguage = 'English';
  String _defaultRegion = 'All Cameroon';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: const Text("Admin Settings"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Settings
            _buildSection(
              title: 'General Settings',
              icon: Icons.settings,
              children: [
                _buildSwitchTile(
                  title: 'Allow Guest Reports',
                  subtitle: 'Users can report without logging in',
                  value: _allowGuestReports,
                  onChanged: (value) => setState(() => _allowGuestReports = value),
                ),
                _buildSwitchTile(
                  title: 'Require Approval',
                  subtitle: 'Reports need admin approval before publishing',
                  value: _requireApproval,
                  onChanged: (value) => setState(() => _requireApproval = value),
                ),
                _buildSwitchTile(
                  title: 'Auto-resolve after days',
                  subtitle: 'Automatically resolve inactive reports',
                  value: _autoResolveAfterDays,
                  onChanged: (value) => setState(() => _autoResolveAfterDays = value),
                ),
                if (_autoResolveAfterDays)
                  Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Days: ${_autoResolveDays.round()}'),
                        Slider(
                          value: _autoResolveDays,
                          min: 7,
                          max: 90,
                          divisions: 83,
                          onChanged: (value) => setState(() => _autoResolveDays = value),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 16),

            // Notification Settings
            _buildSection(
              title: 'Notification Settings',
              icon: Icons.notifications,
              children: [
                _buildSwitchTile(
                  title: 'Email Notifications',
                  subtitle: 'Send email updates to admins',
                  value: true,
                  onChanged: (value) {},
                ),
                _buildSwitchTile(
                  title: 'Push Notifications',
                  subtitle: 'Send push notifications to users',
                  value: true,
                  onChanged: (value) {},
                ),
                _buildSwitchTile(
                  title: 'Daily Summary',
                  subtitle: 'Receive daily activity summary',
                  value: false,
                  onChanged: (value) {},
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Regional Settings
            _buildSection(
              title: 'Regional Settings',
              icon: Icons.public,
              children: [
                ListTile(
                  leading: const Icon(Icons.language, color: Colors.green),
                  title: const Text('Default Language'),
                  subtitle: Text(_defaultLanguage),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _showLanguageDialog(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.green),
                  title: const Text('Default Region'),
                  subtitle: Text(_defaultRegion),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => _showRegionDialog(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Danger Zone
            _buildSection(
              title: 'Danger Zone',
              icon: Icons.warning,
              iconColor: Colors.red,
              children: [
                ListTile(
                  leading: const Icon(Icons.backup, color: Colors.orange),
                  title: const Text('Backup Database'),
                  subtitle: const Text('Create a backup of all data'),
                  trailing: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Backup'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep, color: Colors.red),
                  title: const Text('Clear Old Data'),
                  subtitle: const Text('Remove reports older than 1 year'),
                  trailing: ElevatedButton(
                    onPressed: () => _showClearDataDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Clear'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.factory, color: Colors.red),
                  title: const Text('Reset to Factory'),
                  subtitle: const Text('Reset all settings to default'),
                  trailing: ElevatedButton(
                    onPressed: () => _showResetDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Reset'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Settings saved successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Settings',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
    Color iconColor = Colors.green,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.green,
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              onTap: () {
                setState(() => _defaultLanguage = 'English');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('French'),
              onTap: () {
                setState(() => _defaultLanguage = 'French');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Pidgin'),
              onTap: () {
                setState(() => _defaultLanguage = 'Pidgin');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRegionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Region'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Cameroon'),
              onTap: () {
                setState(() => _defaultRegion = 'All Cameroon');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Douala'),
              onTap: () {
                setState(() => _defaultRegion = 'Douala');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Yaoundé'),
              onTap: () {
                setState(() => _defaultRegion = 'Yaoundé');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Bafoussam'),
              onTap: () {
                setState(() => _defaultRegion = 'Bafoussam');
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Old Data'),
        content: const Text('Are you sure you want to delete all reports older than 1 year? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Old data cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text('Are you sure you want to reset all settings to default? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allowGuestReports = true;
                _requireApproval = false;
                _autoResolveAfterDays = true;
                _autoResolveDays = 30;
                _defaultLanguage = 'English';
                _defaultRegion = 'All Cameroon';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings reset to default'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}