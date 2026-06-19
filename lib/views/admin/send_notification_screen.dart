import 'package:flutter/material.dart';
import '../../services/notification_service.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedTarget = 'all';
  String? _selectedUserId;
  String _selectedPriority = 'normal';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: const Text("Send Notification"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Target Selection
              const Text(
                'Send to',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildTargetChips(),

              const SizedBox(height: 24),

              // Priority Selection
              const Text(
                'Priority',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildPriorityChips(),

              const SizedBox(height: 24),

              // Title Field
              const Text(
                'Notification Title',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'e.g., System Update',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Message Field
              const Text(
                'Notification Message',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Enter your notification message here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a message';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Preview Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Preview',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _getPriorityColor().withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications,
                            color: _getPriorityColor(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _titleController.text.isEmpty
                                    ? 'Notification Title'
                                    : _titleController.text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _messageController.text.isEmpty
                                    ? 'Your notification message will appear here'
                                    : _messageController.text,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (_selectedTarget == 'user') const SizedBox(height: 16),
              if (_selectedTarget == 'user')
                StreamBuilder<List<UserModel>>(
                  stream: FirestoreService().getAllUsers(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const SizedBox();
                    if (!snapshot.hasData)
                      return const Center(child: CircularProgressIndicator());
                    final users = snapshot.data!;

                    // Filter out users without a valid uid and map to items
                    final validUsers =
                        users.where((u) => (u.uid ?? '').isNotEmpty).toList();

                    if (validUsers.isEmpty) {
                      return const Text('No users available');
                    }

                    final items = validUsers.map((u) {
                      final id = u.uid!;
                      final name = u.displayName ?? u.email ?? id;
                      return DropdownMenuItem<String>(
                          value: id, child: Text(name));
                    }).toList();

                    // Ensure the current selected value exists in the items list
                    final effectiveValue =
                        items.any((it) => it.value == _selectedUserId)
                            ? _selectedUserId
                            : null;

                    return DropdownButtonFormField<String>(
                      value: effectiveValue,
                      decoration: const InputDecoration(
                          labelText: 'Select user to notify'),
                      items: items,
                      onChanged: (v) => setState(() => _selectedUserId = v),
                      validator: (v) {
                        if (_selectedTarget == 'user' &&
                            (v == null || v.isEmpty)) {
                          return 'Please select a user';
                        }
                        return null;
                      },
                    );
                  },
                ),

              const SizedBox(height: 32),

              // Send Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _sendNotification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Send Notification',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTargetChips() {
    return Wrap(
      spacing: 8,
      children: [
        _buildTargetChip('All Users', 'all', Icons.people),
        _buildTargetChip('Specific User', 'user', Icons.person),
        _buildTargetChip('Active Users', 'active', Icons.person),
        _buildTargetChip('Citizens', 'citizen', Icons.person_outline),
        _buildTargetChip('Moderators', 'moderator', Icons.security),
        _buildTargetChip('Admins', 'admin', Icons.admin_panel_settings),
      ],
    );
  }

  Widget _buildTargetChip(String label, String value, IconData icon) {
    return FilterChip(
      label: Text(label),
      avatar: Icon(icon, size: 18),
      selected: _selectedTarget == value,
      onSelected: (selected) {
        setState(() => _selectedTarget = value);
      },
      selectedColor: Colors.green.withOpacity(0.2),
      checkmarkColor: Colors.green,
    );
  }

  Widget _buildPriorityChips() {
    return Wrap(
      spacing: 8,
      children: [
        _buildPriorityChip('Normal', 'normal', Colors.blue),
        _buildPriorityChip('High', 'high', Colors.orange),
        _buildPriorityChip('Urgent', 'urgent', Colors.red),
      ],
    );
  }

  Widget _buildPriorityChip(String label, String value, Color color) {
    return FilterChip(
      label: Text(label),
      selected: _selectedPriority == value,
      onSelected: (selected) {
        setState(() => _selectedPriority = value);
      },
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
    );
  }

  Color _getPriorityColor() {
    switch (_selectedPriority) {
      case 'high':
        return Colors.orange;
      case 'urgent':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  Future<void> _sendNotification() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // Create server-side notification documents for target users.
        final firestoreService = FirestoreService();
        final sent = await firestoreService.sendNotificationToTargets(
          target: _selectedTarget,
          title: _titleController.text.trim(),
          body: _messageController.text.trim(),
          specificUserId: _selectedTarget == 'user' ? _selectedUserId : null,
        );

        if (mounted) {
          if (sent) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Notification queued for ${_selectedTarget.replaceAll('_', ' ')}'),
                backgroundColor: Colors.green,
              ),
            );
            // Clear form
            _titleController.clear();
            _messageController.clear();
            setState(() {
              _selectedTarget = 'all';
              _selectedPriority = 'normal';
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to queue notifications'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error sending notification: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }
}
