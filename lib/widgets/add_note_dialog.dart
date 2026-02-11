import 'package:flutter/material.dart';
import '../models/note.dart';


class AddNoteDialog extends StatefulWidget {
  const AddNoteDialog({super.key});
  
  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}


class _AddNoteDialogState extends State<AddNoteDialog> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isPrivate = false;
  
  // 🔒 SECURE: Clean up controllers
  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }
    
    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      content: _contentController.text,
      isPrivate: _isPrivate,
    );
    
    // 🔒 Clear private content before closing
    if (_isPrivate) {
      _contentController.clear();
    }
    
    Navigator.of(context).pop(note);
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New Note'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'Content',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            // Private toggle - uses setState!
            SwitchListTile(
              title: const Text('Private Note'),
              subtitle: const Text('Content will be hidden'),
              value: _isPrivate,
              onChanged: (value) {
                setState(() => _isPrivate = value);
              },
              secondary: Icon(
                _isPrivate ? Icons.lock : Icons.lock_open,
                color: _isPrivate ? Colors.amber : Colors.grey,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveNote,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
