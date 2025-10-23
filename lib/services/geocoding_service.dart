import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class GeocodingService {
  static const _base = 'https://nominatim.openstreetmap.org/reverse';

  static Future<String?> reverse(LatLng latLng) async {
    final uri = Uri.parse(
        '$_base?format=jsonv2&lat=${latLng.latitude}&lon=${latLng.longitude}&zoom=18&addressdetails=1');
    final res = await http.get(
      uri,
      headers: const {
        // Nominatim usage policy: use a valid, descriptive UA with contact
        'User-Agent': 'maps_login/1.0 (contact: example@example.com)'
      },
    );
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['display_name'] as String?;
  }
}

