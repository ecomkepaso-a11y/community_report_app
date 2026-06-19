import 'package:flutter/material.dart';

class IssueCard extends StatelessWidget {
	final Map<String, dynamic> issue;

	const IssueCard({super.key, required this.issue});

	@override
	Widget build(BuildContext context) {
		return Card(
			child: Padding(
				padding: const EdgeInsets.all(12.0),
				child: Column(
					crossAxisAlignment: CrossAxisAlignment.start,
					children: [
						Text(issue['title'] ?? 'No title', style: const TextStyle(fontWeight: FontWeight.bold)),
						const SizedBox(height: 8),
						Text(issue['description'] ?? ''),
					],
				),
			),
		);
	}
}

