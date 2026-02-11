import 'package:flutter/material.dart';
import '../models/note.dart';
import '../widgets/note_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/add_note_dialog.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}


class _HomeScreenState extends State<HomeScreen> {
  // State variables
  List<Note> _notes = [];
  Set<String> _revealedNoteIds = {};  // Track which private notes are revealed
  
  // Add a new note
  void _addNote() async {
    final note = await showDialog<Note>(
      context: context,
      builder: (context) => const AddNoteDialog(),
    );
    
    if (note != null) {
      setState(() {
        _notes.insert(0, note);  // Add to beginning
      });
    }
  }
  
  // Delete a note
  void _deleteNote(String id) {
    setState(() {
      _notes.removeWhere((note) => note.id == id);
      _revealedNoteIds.remove(id);
    });
  }
  
  // Toggle reveal for private note
  void _toggleReveal(Note note) {
    if (!note.isPrivate) return;
    
    setState(() {
      if (_revealedNoteIds.contains(note.id)) {
        _revealedNoteIds.remove(note.id);
      } else {
        _revealedNoteIds.add(note.id);
        
        // 🔒 SECURE: Auto-hide after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _revealedNoteIds.remove(note.id);
            });
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Notes'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          // Show note count
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('${_notes.length} notes'),
            ),
          ),
        ],
      ),
      body: _notes.isEmpty
          ? const EmptyState()  // STATELESS widget
          : ListView.builder(
              itemCount: _notes.length,
              itemBuilder: (context, index) {
                final note = _notes[index];
                return NoteCard(  // STATELESS widget
                  note: note,
                  isRevealed: _revealedNoteIds.contains(note.id),
                  onTap: () => _toggleReveal(note),
                  onDelete: () => _deleteNote(note.id),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
