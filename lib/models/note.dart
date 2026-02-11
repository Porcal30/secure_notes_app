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

  String get maskedContent {
    if (!isPrivate) return content;
    return '••••••••••••••••';
  }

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'isPrivate': isPrivate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'],
        title: json['title'],
        content: json['content'],
        isPrivate: json['isPrivate'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}
