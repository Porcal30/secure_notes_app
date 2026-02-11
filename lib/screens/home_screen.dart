import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  List<Note> _notes = [];
  Set<String> _revealed = {};
  String _searchQuery = '';
  String? _pin;

  @override
  void initState() {
    super.initState();
    _loadNotes();
    _loadPin();
  }

  List<Note> get _filteredNotes {
    if (_searchQuery.isEmpty) return _notes;
    return _notes
        .where((n) =>
            n.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = _notes.map((n) => jsonEncode(n.toJson())).toList();
    await prefs.setStringList('notes', data);
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('notes') ?? [];
    setState(() {
      _notes =
          data.map((e) => Note.fromJson(jsonDecode(e))).toList();
    });
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    _pin = prefs.getString('pin');
  }

  Future<bool> _verifyPin() async {
    TextEditingController controller = TextEditingController();
    bool success = false;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Enter PIN'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text == _pin) success = true;
              Navigator.pop(context);
            },
            child: const Text('OK'),
          )
        ],
      ),
    );

    return success;
  }

  Future<void> _setPin() async {
    TextEditingController controller = TextEditingController();
    final prefs = await SharedPreferences.getInstance();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Set PIN'),
        content: TextField(
          controller: controller,
          obscureText: true,
          keyboardType: TextInputType.number,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              _pin = controller.text;
              prefs.setString('pin', _pin!);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }

  void _addNote() async {
    final note =
        await showDialog(context: context, builder: (_) => const AddNoteDialog());
    if (note != null) {
      setState(() => _notes.insert(0, note));
      _saveNotes();
    }
  }

  void _editNote(Note note) async {
    final updated = await showDialog(
        context: context,
        builder: (_) => AddNoteDialog(existingNote: note));
    if (updated != null) {
      setState(() {
        int index = _notes.indexWhere((n) => n.id == note.id);
        _notes[index] = updated;
      });
      _saveNotes();
    }
  }

  void _deleteNote(String id) {
    setState(() => _notes.removeWhere((n) => n.id == id));
    _saveNotes();
  }

  void _toggleReveal(Note note) async {
    if (!note.isPrivate) return;

    if (_pin == null) {
      await _setPin();
    } else {
      bool verified = await _verifyPin();
      if (!verified) return;
    }

    setState(() => _revealed.add(note.id));

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _revealed.remove(note.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Notes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
        ),
      ),
      body: _filteredNotes.isEmpty
          ? const EmptyState()
          : ListView.builder(
              itemCount: _filteredNotes.length,
              itemBuilder: (context, index) {
                final note = _filteredNotes[index];
                return NoteCard(
                  note: note,
                  isRevealed: _revealed.contains(note.id),
                  onTap: () => _toggleReveal(note),
                  onDelete: () => _deleteNote(note.id),
                  onEdit: () => _editNote(note),
                );
              },
            ),
      floatingActionButton:
          FloatingActionButton(onPressed: _addNote, child: const Icon(Icons.add)),
    );
  }
}
