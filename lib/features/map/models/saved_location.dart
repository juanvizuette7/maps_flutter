class SavedLocation {
  final String id;
  final String userId;
  final DateTime createdAt;
  final double lat;
  final double lng;
  final double? accuracy;
  final String? source;
  final String? label;

  const SavedLocation({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.lat,
    required this.lng,
    this.accuracy,
    this.source,
    this.label,
  });

  factory SavedLocation.fromMap(Map<String, dynamic> m) => SavedLocation(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        createdAt: DateTime.parse(m['created_at'] as String),
        lat: (m['lat'] as num).toDouble(),
        lng: (m['lng'] as num).toDouble(),
        accuracy: (m['accuracy'] as num?)?.toDouble(),
        source: m['source'] as String?,
        label: m['label'] as String?,
      );
}
