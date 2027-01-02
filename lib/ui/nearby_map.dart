import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../data/api.dart';
import '../model/wellness_view_model.dart';
import 'design.dart';

/// Fallback map camera position only; it is not a detected device location.
const LatLng bluewellDefaultMapCenter = LatLng(4.3995, 113.9910);

/// Returns a coordinate [distanceMeters] from [origin] at [bearingDegrees].
/// Bearing is measured clockwise from north.
LatLng offsetLatLng(
  LatLng origin,
  double distanceMeters,
  double bearingDegrees,
) {
  const metersPerDegreeLatitude = 111320.0;
  final bearing = bearingDegrees * math.pi / 180.0;
  final northMeters = math.cos(bearing) * distanceMeters;
  final eastMeters = math.sin(bearing) * distanceMeters;
  final latitude = origin.latitude + northMeters / metersPerDegreeLatitude;
  final longitudeScale =
      metersPerDegreeLatitude * math.cos(origin.latitude * math.pi / 180.0);
  final longitude = origin.longitude + eastMeters / longitudeScale;
  return LatLng(latitude, longitude);
}

/// Great-circle distance between two coordinates, in metres.
double calculateDistanceMeters(LatLng from, LatLng to) {
  const earthRadiusMeters = 6371000.0;
  final lat1 = from.latitude * math.pi / 180.0;
  final lat2 = to.latitude * math.pi / 180.0;
  final deltaLat = (to.latitude - from.latitude) * math.pi / 180.0;
  final deltaLng = (to.longitude - from.longitude) * math.pi / 180.0;
  final haversine =
      math.pow(math.sin(deltaLat / 2), 2) +
      math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLng / 2), 2);
  return 2 * earthRadiusMeters * math.asin(math.sqrt(haversine));
}

class NearbyScreen extends StatefulWidget {
  const NearbyScreen(this.vm, {super.key, this.enableMapTiles = true});

  final WellnessViewModel vm;

  /// Disable network tiles in widget tests; keep enabled in the real app.
  final bool enableMapTiles;

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _MapPlace {
  const _MapPlace({
    required this.place,
    required this.position,
    required this.distanceMeters,
  });

  final NearbyPlace place;
  final LatLng position;
  final double distanceMeters;
}

class _NearbyScreenState extends State<NearbyScreen> {
  static const _categories = ['All places', 'Parks', 'Gyms', 'Clinics'];
  static const _bearings = [35.0, 145.0, 265.0];

  String _filter = 'All places';
  bool _locating = false;
  LatLng? _userLocation;
  LatLng _mapCenter = bluewellDefaultMapCenter;
  _MapPlace? _selected;
  String? _locationMessage;
  bool _permissionPermanentlyDenied = false;
  int _mapGeneration = 0;

  // Facilities added in Web Admin. Sample pins are used only without a login
  // (widget tests).
  List<(NearbyPlace, LatLng)> _remote = [];
  final bool _live = Api.token != null;
  String? _loadMessage;

  @override
  void initState() {
    super.initState();
    if (_live) _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    setState(() => _loadMessage = 'Loading facilities…');
    try {
      final center = bluewellDefaultMapCenter;
      final response = await http
          .get(
            Uri.parse(
              '${Api.base}/places?lat=${center.latitude}&lng=${center.longitude}',
            ),
            headers: {'Authorization': 'Bearer ${Api.token}'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) throw Exception(response.body);
      final places = [
        for (final p in jsonDecode(response.body) as List)
          (
            NearbyPlace(
              p['name'] as String,
              p['category'] as String,
              p['detail'] as String? ?? '',
              0,
              0,
              0,
            ),
            LatLng((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble()),
          ),
      ];
      if (!mounted) return;
      setState(() {
        _remote = places;
        _loadMessage = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _loadMessage = 'Could not load facilities. Check the server.',
        );
      }
    }
  }

  // GPS is intentionally not requested automatically. The user opts in by
  // tapping "Use my current location".
  List<_MapPlace> get _places {
    final origin = _userLocation ?? bluewellDefaultMapCenter;
    final result = <_MapPlace>[];
    final source = _live
        ? _remote
        : [
            for (var i = 0; i < samplePlaces.length; i++)
              (
                samplePlaces[i],
                offsetLatLng(
                  origin,
                  samplePlaces[i].distance * 1000,
                  _bearings[i],
                ),
              ),
          ];
    for (final (place, point) in source) {
      if (_filter != 'All places' && place.category != _filter) continue;
      result.add(
        _MapPlace(
          place: place,
          position: point,
          distanceMeters: calculateDistanceMeters(origin, point),
        ),
      );
    }
    result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
    return result;
  }

  Future<void> _locateUser() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _locationMessage = null;
      _permissionPermanentlyDenied = false;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setMessage(
          'Location services are off. Enable GPS to show your position.',
        );
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _permissionPermanentlyDenied = true;
            _locationMessage =
                'Location permission is blocked. Enable it in app settings to use GPS.';
          });
        }
        return;
      }
      if (permission == LocationPermission.denied) {
        _setMessage(
          'Location permission was not granted. The map remains available in demo mode.',
        );
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      final current = LatLng(position.latitude, position.longitude);
      setState(() {
        _userLocation = current;
        _mapCenter = current;
        _selected = null;
        _mapGeneration++;
        _locationMessage =
            'Your device location is shown.';
      });
    } on LocationServiceDisabledException {
      _setMessage('Location services are off. Enable GPS and try again.');
    } on PermissionDeniedException {
      _setMessage(
        'Location permission was denied. The map remains available in demo mode.',
      );
    } catch (_) {
      _setMessage('Could not retrieve your location. Check GPS and try again.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _setMessage(String message) {
    if (mounted) setState(() => _locationMessage = message);
  }

  IconData _iconFor(NearbyPlace place) => switch (place.category) {
    'Parks' => Icons.park_outlined,
    'Gyms' => Icons.fitness_center,
    _ => Icons.local_hospital_outlined,
  };

  Color _colorFor(NearbyPlace place) => switch (place.category) {
    'Parks' => const Color(0xFF278052),
    'Gyms' => blue,
    _ => const Color(0xFFB34F7D),
  };

  void _selectPlace(_MapPlace place) {
    setState(() {
      _selected = place;
      _mapCenter = place.position;
      _mapGeneration++;
    });
  }

  String _distanceLabel(double meters) => meters < 1000
      ? '${meters.round()} m'
      : '${(meters / 1000).toStringAsFixed(1)} km';

  @override
  Widget build(BuildContext context) {
    final places = _places;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Header(
          kicker: 'Explore locally',
          title: 'Nearby',
          subtitle: 'Find places that support your routine.',
          back: widget.vm.back,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final category in _categories)
              ChoicePill(
                category,
                selected: _filter == category,
                onTap: () => setState(() {
                  _filter = category;
                  _selected = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: ActionRow(
            icon: Icons.my_location_outlined,
            title: _userLocation == null
                ? 'Use my current location'
                : 'Current location enabled',
            subtitle: _locating
                ? 'Getting GPS position…'
                : _locationMessage ?? 'Tap to centre the map on your device.',
            trailing: _locating
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location, color: blue),
            onTap: _locating ? null : _locateUser,
          ),
        ),
        if (_permissionPermanentlyDenied)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: Geolocator.openAppSettings,
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Open app settings'),
            ),
          ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 280,
            child: Stack(
              children: [
                FlutterMap(
                  key: ValueKey(_mapGeneration),
                  options: MapOptions(
                    initialCenter: _mapCenter,
                    initialZoom: _userLocation == null ? 13 : 15,
                    minZoom: 3,
                    maxZoom: 19,
                    onTap: (_, __) => setState(() => _selected = null),
                  ),
                  children: [
                    if (widget.enableMapTiles)
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.group16.bluewell',
                        maxNativeZoom: 19,
                      )
                    else
                      const ColoredBox(
                        color: Color(0xFFE3EAF0),
                        child: Center(
                          child: Text(
                            'Map tiles disabled in widget test',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ),
                      ),
                    if (_userLocation != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _userLocation!,
                            width: 28,
                            height: 28,
                            child: Container(
                              decoration: BoxDecoration(
                                color: blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x55000000),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        for (final place in places)
                          Marker(
                            point: place.position,
                            width: 46,
                            height: 48,
                            alignment: Alignment.bottomCenter,
                            child: GestureDetector(
                              onTap: () => _selectPlace(place),
                              child: Icon(
                                Icons.location_on,
                                size: _selected == place ? 42 : 36,
                                color: _selected == place
                                    ? blueDark
                                    : _colorFor(place.place),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    elevation: 2,
                    child: IconButton(
                      tooltip: 'Centre on my location',
                      onPressed: _userLocation == null
                          ? _locateUser
                          : () {
                              setState(() {
                                _mapCenter = _userLocation!;
                                _selected = null;
                                _mapGeneration++;
                              });
                            },
                      icon: const Icon(Icons.my_location, color: blue),
                    ),
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .92),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      child: Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(
                          color: ink,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        CaptionText(
          _userLocation == null
              ? 'Default map area · Enable location to centre on your device.'
              : 'Distances are calculated from your current GPS position.',
        ),
        const SizedBox(height: 12),
        if (_selected != null)
          Panel(
            color: pale,
            child: ActionRow(
              icon: _iconFor(_selected!.place),
              iconColor: _colorFor(_selected!.place),
              title: _selected!.place.name,
              subtitle: _selected!.place.detail,
              trailing: Text(
                _distanceLabel(_selected!.distanceMeters),
                style: const TextStyle(
                  color: blueDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        const SizedBox(height: 10),
        CaptionText('$_filter · Sorted by distance'),
        const SizedBox(height: 8),
        const SectionTitle('Closest to you'),
        if (_loadMessage != null) CaptionText(_loadMessage!),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: places.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CaptionText('No facilities in this category.'),
                )
              : Column(
                  children: [
                    for (var i = 0; i < places.length; i++) ...[
                      if (i > 0)
                        const Divider(height: 1, color: Color(0xFFE0E8F2)),
                      ActionRow(
                        icon: _iconFor(places[i].place),
                        iconColor: _colorFor(places[i].place),
                        iconBg: places[i].place.category == 'Parks'
                            ? green
                            : places[i].place.category == 'Gyms'
                            ? pale
                            : pink,
                        title: places[i].place.name,
                        subtitle: places[i].place.detail,
                        trailing: Text(
                          _distanceLabel(places[i].distanceMeters),
                          style: const TextStyle(
                            color: blueDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        onTap: () => _selectPlace(places[i]),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
