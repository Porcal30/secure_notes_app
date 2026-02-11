import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/encryption_service.dart';

class AddNoteDialog extends StatefulWidget {
  final Note? existingNote;

  const AddNoteDialog({super.key, this.existingNote});

  @override
  State<AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<AddNoteDialog> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isPrivate = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingNote != null) {
      _titleController.text = widget.existingNote!.title;
      _isPrivate = widget.existingNote!.isPrivate;

      if (_isPrivate) {
        _contentController.text =
            EncryptionService.decryptText(widget.existingNote!.content);
      } else {
        _contentController.text = widget.existingNote!.content;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_titleController.text.isEmpty) return;

    String content = _isPrivate
        ? EncryptionService.encryptText(_contentController.text)
        : _contentController.text;

    final note = widget.existingNote != null
        ? widget.existingNote!.copyWith(
            title: _titleController.text,
            content: content,
            isPrivate: _isPrivate,
          )
        : Note(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: _titleController.text,
            content: content,
            isPrivate: _isPrivate,
          );

    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingNote != null ? 'Edit Note' : 'New Note'),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Content'),
            ),
            SwitchListTile(
              title: const Text('Private'),
              value: _isPrivate,
              onChanged: (value) {
                setState(() => _isPrivate = value);
              },
            )
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(onPressed: _saveNote, child: const Text('Save')),
      ],
    );
  }
}
