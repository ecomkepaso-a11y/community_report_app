// 🔥 ONLY UI IMPROVED VERSION (LOGIC UNTOUCHED)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/report_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/report_model.dart';
import '../report/report_details_screen.dart';

import 'manage_users_screen.dart';
import 'all_reports_screen.dart';
import 'categories_screen.dart';
import 'send_notification_screen.dart';
import 'admin_settings_screen.dart';
import '../home/home_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ReportProvider>(context, listen: false).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        // Prevent navigating back to the previous (citizen) view while in admin dashboard
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.green,
          leading: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          title: const Text("Admin Dashboard"),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () => _navigateToNotification(context),
            ),
            IconButton(
              icon: const Icon(Icons.person),
              onPressed: () => _showAdminProfile(context, authProvider),
            ),
          ],
        ),
        drawer: _buildDrawer(context, authProvider),
        body: _selectedIndex == 0
            ? _buildDashboardContent()
            : _buildSelectedContent(),
      ),
    );
  }

  // ================= DRAWER =================

  Widget _buildDrawer(BuildContext context, AuthProvider authProvider) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.green),
            accountName: Text(authProvider.displayName),
            accountEmail: Text(authProvider.user?.email ?? ''),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings, color: Colors.green),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _item(Icons.dashboard, "Dashboard", 0),
                _item(Icons.people, "Manage Users", 1),
                _item(Icons.report, "All Reports", 2),
                _item(Icons.category, "Categories", 3),
                _item(Icons.notifications, "Send Notification", 4),
                _item(Icons.settings, "Settings", 5),
                _item(Icons.switch_account, "User View", 6),
                const Divider(),
                _item(Icons.logout, "Logout", 7, color: Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, int index, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.grey.shade700),
      title: Text(title),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onTap: () {
        Navigator.pop(context);
        _handleDrawerNavigation(context, index);
      },
    );
  }

  // ================= DASHBOARD =================

  Widget _buildDashboardContent() {
    final provider = Provider.of<ReportProvider>(context);
    final reports = provider.reports;

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final total = reports.length;
    final pending = reports.where((r) => r.status == 'pending').length;
    final resolved = reports.where((r) => r.status == 'resolved').length;
    final inProgress = reports.where((r) => r.status == 'in_progress').length;

    final Map<String, int> categories = {};
    for (var r in reports) {
      final cat = (r.category ?? 'Other').toString();
      categories[cat] = (categories[cat] ?? 0) + 1;
    }

    final recent = reports.take(6).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Overview",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AllReportsScreen())),
                    icon: const Icon(Icons.list),
                    label: const Text("View All"),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SendNotificationScreen())),
                    icon: const Icon(Icons.send),
                    label: const Text("Notify"),
                  ),
                ],
              )
            ],
          ),

          const SizedBox(height: 16),

          /// METRICS GRID (FIXED OVERFLOW)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _metricCard(
                  "Total", total.toString(), Icons.report, Colors.indigo),
              _metricCard(
                  "Pending", pending.toString(), Icons.pending, Colors.orange),
              _metricCard("In Progress", inProgress.toString(), Icons.work,
                  Colors.blue),
              _metricCard(
                  "Resolved", resolved.toString(), Icons.check, Colors.green),
            ],
          ),

          const SizedBox(height: 20),

          /// RECENT REPORTS
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Recent Reports",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  ...recent.map((r) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        child: const Icon(Icons.report, color: Colors.green),
                      ),
                      title: Text(r.title ?? "Untitled"),
                      subtitle: Text(r.userName ?? "Unknown"),
                      trailing: Chip(
                        label: Text(r.status ?? ''),
                        backgroundColor: Colors.grey.shade200,
                      ),
                      onTap: () async {
                        final data = await FirestoreService().getReport(r.id);
                        if (data != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReportDetailsScreen(
                                report: ReportModel.fromFirestore(
                                    data, data['id'] ?? r.id),
                              ),
                            ),
                          );
                        }
                      },
                    );
                  }),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// CATEGORIES (IMPROVED)
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.entries
                    .map((e) => Chip(
                          label: Text("${e.key} (${e.value})"),
                          backgroundColor: Colors.green.shade50,
                        ))
                    .toList(),
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// QUICK ACTIONS
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.notifications),
                  label: const Text("Notify Users"),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SendNotificationScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.people),
                  label: const Text("Manage Users"),
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ManageUsersScreen())),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String value, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 6)],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSelectedContent() {
    switch (_selectedIndex) {
      case 1:
        return const ManageUsersScreen();
      case 2:
        return const AllReportsScreen();
      case 3:
        return const CategoriesScreen();
      case 4:
        return const SendNotificationScreen();
      case 5:
        return const AdminSettingsScreen();
      default:
        return _buildDashboardContent();
    }
  }

  void _handleDrawerNavigation(BuildContext context, int index) {
    if (index == 7) {
      _showLogoutDialog(context);
      return;
    }

    if (index == 6) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      return;
    }

    setState(() => _selectedIndex = index);
  }

  void _showAdminProfile(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Admin"),
        content: Text(auth.displayName),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await Provider.of<AuthProvider>(context, listen: false)
                    .signOut();
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text("Logout")),
        ],
      ),
    );
  }

  void _navigateToNotification(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SendNotificationScreen()),
    );
  }
}
