import 'package:bluewell/ui/nearby_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('Nearby map coordinate helpers', () {
    const origin = LatLng(4.4, 113.99);

    test('offset north increases latitude by the requested distance', () {
      final north = offsetLatLng(origin, 400, 0);
      expect(north.latitude, greaterThan(origin.latitude));
      expect(north.longitude, closeTo(origin.longitude, 0.000001));
      expect(calculateDistanceMeters(origin, north), closeTo(400, 1));
    });

    test('offset east increases longitude by the requested distance', () {
      final east = offsetLatLng(origin, 800, 90);
      expect(east.longitude, greaterThan(origin.longitude));
      expect(east.latitude, closeTo(origin.latitude, 0.000001));
      expect(calculateDistanceMeters(origin, east), closeTo(800, 1));
    });

    test('distance between identical coordinates is zero', () {
      expect(calculateDistanceMeters(origin, origin), closeTo(0, 0.001));
    });
  });
}
