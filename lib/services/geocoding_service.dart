import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodeResult {
  final String displayName;
  final double lat;
  final double lon;
  GeocodeResult({required this.displayName, required this.lat, required this.lon});
}

class GeocodingService {
  static const _ua = {'User-Agent': 'maps_login/1.0 (contact: example@example.com)'};

  static Future<String?> reverse(LatLng latLng) async {
    final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${latLng.latitude}&lon=${latLng.longitude}&zoom=18&addressdetails=1');
    final res = await http.get(uri, headers: _ua);
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['display_name'] as String?;
  }

  static Future<List<GeocodeResult>> search(String query, {int limit = 10}) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search?format=jsonv2&q=${Uri.encodeQueryComponent(query)}&limit=$limit&addressdetails=1');
    final res = await http.get(uri, headers: _ua);
    if (res.statusCode != 200) return [];
    final list = jsonDecode(res.body) as List<dynamic>;
    return list
        .map((e) => GeocodeResult(
              displayName: e['display_name'] as String? ?? 'Sin nombre',
              lat: double.tryParse(e['lat'] as String? ?? '') ?? 0,
              lon: double.tryParse(e['lon'] as String? ?? '') ?? 0,
            ))
        .where((e) => e.lat != 0 && e.lon != 0)
        .toList();
  }
}
