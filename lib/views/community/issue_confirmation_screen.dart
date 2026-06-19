import 'package:flutter/material.dart';

class IssueConfirmationScreen extends StatelessWidget {
	const IssueConfirmationScreen({super.key});

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(title: const Text('Issue Confirmation')),
			body: const Center(child: Text('Issue confirmation details go here')),
		);
	}
}

