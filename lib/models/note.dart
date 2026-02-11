// lib/models/note.dart

class Note {
  final String id;
  final String title;
  final String content;
  final bool isPrivate;
  final DateTime createdAt;
  
  Note({
    required this.id,
    required this.title,
    required this.content,
    this.isPrivate = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  // Masked content for private notes
  String get maskedContent {
    if (!isPrivate) return content;
    return '••••••••••••••••';
  }
  
  // Copy with method for immutable updates
  Note copyWith({
    String? title,
    String? content,
    bool? isPrivate,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      isPrivate: isPrivate ?? this.isPrivate,
      createdAt: createdAt,
    );
  }
}
