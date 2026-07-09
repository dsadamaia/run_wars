import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HexUtils {
  // Converte metros para graus aproximados
  static double metersToDegrees(double meters) {
    return meters / 111320.0;
  }

  // Gera os 6 vértices de um hexágono com raio em metros
  static List<LatLng> generateHexagon(LatLng center, double radiusMeters) {
    final double radiusDeg = metersToDegrees(radiusMeters);
    final List<LatLng> points = [];

    for (int i = 0; i < 6; i++) {
      double angle = (pi / 3) * i;
      double dx = radiusDeg * cos(angle);
      double dy = radiusDeg * sin(angle);

      points.add(
        LatLng(center.latitude + dy, center.longitude + dx),
      );
    }

    return points;
  }
}
