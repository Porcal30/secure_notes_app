// lib/widgets/note_card.dart
// This is a STATELESS widget - just displays data

import 'package:flutter/material.dart';
import '../models/note.dart';


class NoteCard extends StatelessWidget {
  final Note note;
  final bool isRevealed;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  
  const NoteCard({
    super.key,
    required this.note,
    required this.isRevealed,
    required this.onTap,
    required this.onDelete,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: note.isPrivate ? Colors.amber[50] : Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (note.isPrivate)
                    Icon(
                      isRevealed ? Icons.lock_open : Icons.lock,
                      size: 18,
                      color: Colors.amber[700],
                    ),
                  if (note.isPrivate) const SizedBox(width: 8),
                  Expanded(
                    child: Text(note.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                note.isPrivate && !isRevealed
                    ? note.maskedContent
                    : note.content,
                style: TextStyle(
                  color: note.isPrivate && !isRevealed
                      ? Colors.grey
                      : Colors.black87,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                'Created: ${_formatDate(note.createdAt)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
