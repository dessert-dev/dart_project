import 'package:equatable/equatable.dart';

/// One photo of the journal (LAB 13): picture + caption + where/when.
/// Immutable; saved as JSON in shared_preferences.
class JournalEntry extends Equatable {
  final String id;

  /// Path of the picture (a copy inside the app documents folder on mobile).
  final String imagePath;
  final String caption;
  final double? latitude;
  final double? longitude;

  /// Accuracy of the GPS fix in metres.
  final double? accuracy;
  final DateTime createdAt;

  const JournalEntry({
    required this.id,
    required this.imagePath,
    required this.caption,
    this.latitude,
    this.longitude,
    this.accuracy,
    required this.createdAt,
  });

  bool get hasLocation => latitude != null && longitude != null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'caption': caption,
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': accuracy,
        'createdAt': createdAt.toIso8601String(),
      };

  /// Null-safe: a missing or wrongly typed field gets a fallback.
  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
        id: json['id']?.toString() ?? '',
        imagePath: json['imagePath']?.toString() ?? '',
        caption: json['caption']?.toString() ?? '',
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        accuracy: (json['accuracy'] as num?)?.toDouble(),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  @override
  List<Object?> get props =>
      [id, imagePath, caption, latitude, longitude, accuracy, createdAt];
}
