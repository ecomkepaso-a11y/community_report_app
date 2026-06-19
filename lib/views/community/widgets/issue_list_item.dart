import 'package:flutter/material.dart';

class IssueListItem extends StatelessWidget {
	final Map<String, dynamic> issue;

	const IssueListItem({super.key, required this.issue});

	@override
	Widget build(BuildContext context) {
		return ListTile(
			title: Text(issue['title']?.toString() ?? 'Untitled'),
			subtitle: Text(issue['status']?.toString() ?? ''),
		);
	}
}

