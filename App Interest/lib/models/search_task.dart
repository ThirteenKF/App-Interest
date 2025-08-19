/// Search task describes an intent like "Photographer within 500m until 18:00".
class SearchTask {
  final String id;
  final String query;
  final double radiusMeters;
  final DateTime? activeUntil;
  final double? centerLat;
  final double? centerLng;
  final bool geofenced;

  const SearchTask({
    required this.id,
    required this.query,
    required this.radiusMeters,
    required this.activeUntil,
    required this.centerLat,
    required this.centerLng,
    required this.geofenced,
  });

  Map<String, dynamic> toMap() {
    return {
      'query': query,
      'radiusMeters': radiusMeters,
      'activeUntil': activeUntil?.toIso8601String(),
      'centerLat': centerLat,
      'centerLng': centerLng,
      'geofenced': geofenced,
    };
  }

  static SearchTask fromMap(String id, Map<String, dynamic> data) {
    return SearchTask(
      id: id,
      query: (data['query'] as String?)?.trim() ?? '',
      radiusMeters: (data['radiusMeters'] is num) ? (data['radiusMeters'] as num).toDouble() : 100.0,
      activeUntil: _parseIso(data['activeUntil'] as String?),
      centerLat: (data['centerLat'] is num) ? (data['centerLat'] as num).toDouble() : null,
      centerLng: (data['centerLng'] is num) ? (data['centerLng'] as num).toDouble() : null,
      geofenced: (data['geofenced'] as bool?) ?? false,
    );
  }

  static DateTime? _parseIso(String? v) {
    if (v == null || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }
}


