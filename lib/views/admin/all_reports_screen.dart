import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../providers/auth_provider.dart';
import 'admin_dashboard.dart';

class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';
  final FirestoreService _firestoreService = FirestoreService();

  final List<String> _allowedStatuses = ['pending', 'in_progress', 'resolved'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _applyFilters(List<Map<String, dynamic>> reports) {
    List<Map<String, dynamic>> filtered = List.from(reports);

    if (_searchController.text.isNotEmpty) {
      final q = _searchController.text.toLowerCase();
      filtered = filtered.where((r) {
        final title = (r['title'] ?? '').toString().toLowerCase();
        final user =
            (r['userName'] ?? r['user'] ?? '').toString().toLowerCase();
        return title.contains(q) || user.contains(q);
      }).toList();
    }

    if (_selectedStatus != 'All') {
      filtered = filtered.where((r) => r['status'] == _selectedStatus).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return WillPopScope(
      onWillPop: () async {
        if (auth.isAdmin) {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const AdminDashboard()));
          return false;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: Colors.green,
          title: const Text("All Reports"),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (auth.isAdmin) {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const AdminDashboard()));
              } else {
                Navigator.pop(context);
              }
            },
          ),
        ),
        body: Column(
          children: [
            /// 🔍 SEARCH
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search reports...',
                  prefixIcon: const Icon(Icons.search, color: Colors.green),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            /// 🏷 FILTER CHIPS
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.white,
              child: Wrap(
                spacing: 8,
                children: [
                  _chip('All'),
                  _chip('pending'),
                  _chip('in_progress'),
                  _chip('resolved'),
                ],
              ),
            ),

            /// 📄 LIST
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _firestoreService.getReportsStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final reports = _applyFilters(snapshot.data!);

                  if (reports.isEmpty) {
                    return const Center(child: Text("No reports found"));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: reports.length,
                    itemBuilder: (_, i) => _card(reports[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    final selected = _selectedStatus == label;

    return ChoiceChip(
      label: Text(label.replaceAll('_', ' ').toUpperCase()),
      selected: selected,
      onSelected: (_) {
        setState(() => _selectedStatus = label);
      },
      selectedColor: Colors.green.withOpacity(0.2),
    );
  }

  Widget _card(Map<String, dynamic> report) {
    final id = report['id'];
    final status = (report['status'] ?? 'pending').toString();

    final safeStatus = _allowedStatuses.contains(status) ? status : 'pending';

    final title = report['title'] ?? 'Untitled';
    final user = report['userName'] ?? report['user'] ?? 'Unknown';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            /// TITLE
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                _statusDropdown(id, safeStatus),
              ],
            ),

            const SizedBox(height: 8),

            /// USER
            Row(
              children: [
                const Icon(Icons.person, size: 14),
                const SizedBox(width: 4),
                Text(user, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusDropdown(dynamic id, String status) {
    return DropdownButton<String>(
      value: status,
      underline: const SizedBox(),
      items: _allowedStatuses.map((s) {
        return DropdownMenuItem(
          value: s,
          child: Text(
            s.replaceAll('_', ' ').toUpperCase(),
            style: const TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
      onChanged: (value) async {
        if (value == null || id == null) return;

        try {
          await _firestoreService.updateReport(id, {'status': value});

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Updated to $value"),
              backgroundColor: Colors.green,
            ),
          );

          setState(() {});
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Update failed: $e")),
          );
        }
      },
    );
  }
}
