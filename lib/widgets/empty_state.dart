// lib/widgets/empty_state.dart
// Another STATELESS widget - pure display

import 'package:flutter/material.dart';


class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  
  const EmptyState({
    super.key,
    this.message = 'No notes yet. Tap + to create one!',
    this.icon = Icons.note_add,
  });
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(message,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
