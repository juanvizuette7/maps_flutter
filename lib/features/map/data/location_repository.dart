import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/saved_location.dart';

class LocationRepository {
  final SupabaseClient _client;
  LocationRepository(this._client);

  Future<void> saveLocation({
    required double lat,
    required double lng,
    double? accuracy,
    String source = 'gps',
    String? label,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw StateError('No hay usuario autenticado');

    final payload = <String, dynamic>{
      'user_id': userId,
      'lat': lat,
      'lng': lng,
      'accuracy': accuracy,
      'source': source,
    };
    if (label != null) payload['label'] = label;

    try {
      await _client.from('locations').insert(payload);
    } on PostgrestException catch (e) {
      // If the backend hasn't been migrated yet (no 'label' column), retry without it
      final code = e.code?.toUpperCase();
      if (code == 'PGRST204' && payload.containsKey('label')) {
        final retry = Map<String, dynamic>.from(payload)..remove('label');
        await _client.from('locations').insert(retry);
      } else {
        rethrow;
      }
    }
  }

  Future<List<SavedLocation>> fetchRecent({int limit = 20}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    final rows = await _client
        .from('locations')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(SavedLocation.fromMap)
        .toList();
  }

  Future<void> deleteLocation(String id) async {
    await _client.from('locations').delete().eq('id', id);
  }
}
