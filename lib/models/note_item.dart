/// One note of the "Profile & Notes" screen (LAB 11).
class NoteItem {
  final String id;
  final String title;
  final String dateText;
  final bool isCompleted;

  const NoteItem({
    required this.id,
    required this.title,
    required this.dateText,
    this.isCompleted = false,
  });

  /// Prefs store only primitives, so the note becomes a plain Map first.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateText': dateText,
        'isCompleted': isCompleted,
      };

  /// Null-safe: a missing or wrongly typed field gets a fallback.
  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        dateText: json['dateText']?.toString() ?? '',
        isCompleted: json['isCompleted'] == true,
      );

  NoteItem copyWith({bool? isCompleted}) => NoteItem(
        id: id,
        title: title,
        dateText: dateText,
        isCompleted: isCompleted ?? this.isCompleted,
      );
}
