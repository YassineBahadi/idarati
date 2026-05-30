import 'package:flutter/services.dart';

class GpsPosition {
  const GpsPosition({required this.lat, required this.lng});

  final double lat;
  final double lng;
}

class GpsLocation {
  static const _channel = MethodChannel('idarati/location');

  static Future<GpsPosition?> current() async {
    final result = await _channel.invokeMethod<Map<dynamic, dynamic>?>(
      'currentLocation',
    );
    if (result == null) return null;
    final lat = result['lat'];
    final lng = result['lng'];
    if (lat is! num || lng is! num) return null;
    return GpsPosition(lat: lat.toDouble(), lng: lng.toDouble());
  }
}
