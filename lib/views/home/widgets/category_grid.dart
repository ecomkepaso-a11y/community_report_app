import 'package:flutter/material.dart';

class CategoryGrid extends StatelessWidget {
	final List<Map<String, dynamic>> categories;

	const CategoryGrid({super.key, required this.categories});

	@override
	Widget build(BuildContext context) {
		return GridView.count(
			crossAxisCount: 2,
			shrinkWrap: true,
			physics: const NeverScrollableScrollPhysics(),
			children: categories.map((c) => Card(child: Center(child: Text(c['name'] ?? '')))).toList(),
		);
	}
}

