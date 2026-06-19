import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/firestore_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  String _selectedFilter = "All";

  List<UserModel> _filteredUsers(List<UserModel> users) {
    List<UserModel> list = List.from(users);

    if (_searchController.text.isNotEmpty) {
      list = list.where((user) {
        final name = user.displayName ?? "";
        final email = user.email ?? "";

        return name
                .toLowerCase()
                .contains(_searchController.text.toLowerCase()) ||
            email.toLowerCase().contains(_searchController.text.toLowerCase());
      }).toList();
    }

    if (_selectedFilter != "All") {
      if (_selectedFilter == "Suspended") {
        list = list.where((u) => !u.isActive).toList();
      } else {
        list = list
            .where((u) =>
                UserModel.roleToString(u.role).toLowerCase() ==
                _selectedFilter.toLowerCase())
            .toList();
      }
    }

    return list;
  }

  void _addUser(String name, String email, UserRole role) async {
    final user = UserModel(
      uid: '',
      displayName: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
      isActive: true,
    );

    final newId = await _firestoreService.createUserWithAutoId(user);

    if (newId != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("User added")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Failed to add user — permission denied. Create users via signup or server-side admin.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deleteUser(UserModel user) async {
    final success = await _firestoreService.deleteUser(user.uid);

    if (success) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("User deleted")));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Failed to delete user")));
    }
  }

  void _toggleStatus(UserModel user) async {
    final success = await _firestoreService
        .updateUser(user.uid, {'isActive': !user.isActive});

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to update status")));
    }
  }

  void _editUser(UserModel user) {
    UserRole selectedRole = user.role;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit ${user.displayName ?? "User"}"),
          content: DropdownButtonFormField<UserRole>(
            value: selectedRole,
            decoration: const InputDecoration(labelText: "Role"),
            items: const [
              DropdownMenuItem(value: UserRole.citizen, child: Text("Citizen")),
              DropdownMenuItem(
                  value: UserRole.moderator, child: Text("Moderator")),
              DropdownMenuItem(value: UserRole.admin, child: Text("Admin")),
            ],
            onChanged: (value) {
              selectedRole = value!;
            },
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                final success = await _firestoreService.updateUser(user.uid, {
                  'role': UserModel.roleToString(selectedRole),
                });

                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(
                          success ? "User updated" : "Failed to update user")),
                );
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create Users"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
                'User documents must be created by the user during signup or by a server-side admin operation.'),
            SizedBox(height: 12),
            Text('Why?'),
            SizedBox(height: 6),
            Text(
                '- Firestore rules require the document id to match the auth uid.'),
            Text(
                '- Creating Auth accounts from the client would sign you in as that user.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              // Show quick instructions to create a user via Admin SDK
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Admin Create (Server)'),
                  content: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                            'Use a server-side Admin SDK (Cloud Function) to create Auth users and user documents.'),
                        SizedBox(height: 8),
                        Text('Example (Node.js Admin SDK):'),
                        SizedBox(height: 8),
                        Text(
                            "const admin = require('firebase-admin');\nadmin.auth().createUser({email, password}).then(user => admin.firestore().collection('users').doc(user.uid).set({...}))"),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close')),
                  ],
                ),
              );
            },
            child: const Text('Show Server Example'),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: _selectedFilter == label,
        onSelected: (_) {
          setState(() {
            _selectedFilter = label;
          });
        },
      ),
    );
  }

  Widget _userCard(UserModel user) {
    Color roleColor;

    switch (user.role) {
      case UserRole.admin:
        roleColor = Colors.purple;
        break;
      case UserRole.moderator:
        roleColor = Colors.blue;
        break;
      default:
        roleColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                    backgroundColor: roleColor.withOpacity(0.2),
                    child: Text((user.displayName ?? "U")[0])),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.displayName ?? "Unknown",
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        Text(user.email ?? "No email"),
                      ]),
                ),
                Text(UserModel.roleToString(user.role).toUpperCase(),
                    style: TextStyle(color: roleColor)),
              ],
            ),
            const SizedBox(height: 10),
            Row(children: [
              Text("${user.reportsCount} reports"),
              const Spacer(),
              Text(user.isActive ? "ACTIVE" : "SUSPENDED",
                  style: TextStyle(
                      color: user.isActive ? Colors.green : Colors.red)),
            ]),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                    onPressed: () => _editUser(user),
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit")),
                TextButton(
                    onPressed: () => _toggleStatus(user),
                    child: Text(user.isActive ? "Suspend" : "Activate")),
                IconButton(
                    onPressed: () => _deleteUser(user),
                    icon: const Icon(Icons.delete, color: Colors.red)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Users"),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                      hintText: "Search users", prefixIcon: Icon(Icons.search)),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      const SizedBox(width: 4),
                      _chip("All"),
                      _chip("Citizen"),
                      _chip("Moderator"),
                      _chip("Admin"),
                      _chip("Suspended"),
                      const SizedBox(width: 4),
                    ],
                  ),
                )
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _firestoreService.getAllUsers(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                      child: Text('Unable to load users: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = _filteredUsers(snapshot.data ?? []);

                if (users.isEmpty) {
                  return const Center(child: Text('No users found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (_, i) => _userCard(users[i]),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
