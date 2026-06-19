import 'package:flutter/material.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _categoryController = TextEditingController();
  final List<Map<String, dynamic>> _categories = [
    {'id': '1', 'name': 'Road Infrastructure', 'count': 45, 'color': Colors.orange},
    {'id': '2', 'name': 'Water Supply', 'count': 30, 'color': Colors.blue},
    {'id': '3', 'name': 'Street Lighting', 'count': 25, 'color': Colors.green},
    {'id': '4', 'name': 'Waste Management', 'count': 20, 'color': Colors.brown},
    {'id': '5', 'name': 'Public Safety', 'count': 15, 'color': Colors.red},
    {'id': '6', 'name': 'Noise Pollution', 'count': 12, 'color': Colors.purple},
    {'id': '7', 'name': 'Air Pollution', 'count': 8, 'color': Colors.teal},
    {'id': '8', 'name': 'Public Health', 'count': 10, 'color': Colors.pink},
  ];

  int? _editingIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green,
        title: const Text("Manage Categories"),
      ),
      body: Column(
        children: [
          // Add Category Form
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      hintText: 'Enter category name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(_editingIndex != null ? 'Update' : 'Add'),
                ),
              ],
            ),
          ),

          // Categories List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return _buildCategoryCard(category, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(Map<String, dynamic> category, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category['color'].withOpacity(0.2),
          child: Icon(
            _getCategoryIcon(category['name']),
            color: category['color'],
            size: 20,
          ),
        ),
        title: Text(
          category['name'],
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${category['count']} reports'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blue),
              onPressed: () => _editCategory(category['name'], index),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteCategory(index),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoryName) {
    if (categoryName.contains('Road')) return Icons.drive_eta; // Changed from Icons.road
    if (categoryName.contains('Water')) return Icons.water_drop;
    if (categoryName.contains('Light')) return Icons.emoji_objects; // Changed from Icons.lightbulb
    if (categoryName.contains('Waste')) return Icons.delete_outline;
    if (categoryName.contains('Safety')) return Icons.shield_outlined; // Changed from Icons.security
    if (categoryName.contains('Noise')) return Icons.volume_up;
    if (categoryName.contains('Air')) return Icons.cloud;
    if (categoryName.contains('Health')) return Icons.local_hospital;
    return Icons.category_outlined;
  }

  void _addCategory() {
    if (_categoryController.text.isNotEmpty) {
      setState(() {
        if (_editingIndex != null) {
          // Update existing
          _categories[_editingIndex!]['name'] = _categoryController.text;
          _editingIndex = null;
        } else {
          // Add new
          _categories.add({
            'id': DateTime.now().toString(),
            'name': _categoryController.text,
            'count': 0,
            'color': Colors.grey,
          });
        }
        _categoryController.clear();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editingIndex != null ? 'Category updated' : 'Category added'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _editCategory(String name, int index) {
    setState(() {
      _categoryController.text = name;
      _editingIndex = index;
    });
  }

  void _deleteCategory(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${_categories[index]['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _categories.removeAt(index);
                if (_editingIndex == index) {
                  _editingIndex = null;
                  _categoryController.clear();
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Category deleted'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}