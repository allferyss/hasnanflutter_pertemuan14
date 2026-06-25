import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;

class Pertemuan14Page extends StatefulWidget {
  const Pertemuan14Page({super.key});

  @override
  State<Pertemuan14Page> createState() => _Pertemuan14PageState();
}

class _Pertemuan14PageState extends State<Pertemuan14Page> {
  final MapController _mapController = MapController();

  // Default: Tangerang Selatan
  final LatLng _currentLocation = const LatLng(-6.2897, 106.6775);
  LatLng? _destinationLocation;

  List<LatLng> _routePoints = [];
  bool _isLoading = false;
  bool _showRouteInfo = false;

  double? _routeDistance;
  double? _routeDuration;
  double? _routeSpeed;
  String _destinationName = '';
  int _routeWaypoints = 0;

  // Controllers
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  // --- Search Place (Nominatim) ---
  Future<void> _searchPlace(String query) async {
    if (query.trim().isEmpty) return;
    setState(() => _isLoading = true);

    final url = Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=5',
    );

    try {
      final response = await http
          .get(url, headers: {'User-Agent': 'FlutterMapApp/1.0'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        if (data.isEmpty) {
          if (mounted) _showSnackBar('Tempat tidak ditemukan', Colors.orange);
          setState(() => _isLoading = false);
          return;
        }

        if (data.length == 1) {
          await _setDestinationFromNominatim(data[0]);
        } else {
          // Show picker
          final selected = await _showPlacePicker(data);
          if (selected != null) await _setDestinationFromNominatim(selected);
        }
      } else {
        _showSnackBar('Gagal mencari tempat', Colors.red);
      }
    } on TimeoutException {
      _showSnackBar(
        'Timeout! Coba lagi atau cek koneksi internet.',
        Colors.red,
      );
    } catch (e) {
      _showSnackBar('Error: $e', Colors.red);
    }
    setState(() => _isLoading = false);
  }

  Future<dynamic> _showPlacePicker(List data) async {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'Pilih Lokasi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          ...data.map(
            (item) => ListTile(
              leading: const Icon(Icons.place, color: Color(0xFF4CAF50)),
              title: Text(
                item['display_name'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13),
              ),
              onTap: () => Navigator.pop(ctx, item),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _setDestinationFromNominatim(dynamic item) async {
    final lat = double.tryParse(item['lat'].toString());
    final lon = double.tryParse(item['lon'].toString());
    if (lat == null || lon == null) return;

    final dest = LatLng(lat, lon);
    setState(() {
      _destinationLocation = dest;
      _destinationName = item['display_name'] ?? '';
    });

    _mapController.move(dest, 12);
    await _fetchRoute();
  }

  // --- Set Destination by Coordinate ---
  void _showCoordinateDialog() {
    _latController.clear();
    _lngController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.gps_fixed, color: Color(0xFF2196F3)),
            SizedBox(width: 8),
            Text('Input Koordinat'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _latController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Latitude',
                hintText: 'Contoh: -6.2088',
                prefixIcon: const Icon(Icons.swap_vert),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _lngController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Longitude',
                hintText: 'Contoh: 106.8456',
                prefixIcon: const Icon(Icons.swap_horiz),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2196F3),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final lat = double.tryParse(_latController.text.trim());
              final lng = double.tryParse(_lngController.text.trim());
              if (lat == null || lng == null) {
                _showSnackBar('Koordinat tidak valid', Colors.red);
                return;
              }
              Navigator.pop(ctx);
              setState(() {
                _destinationLocation = LatLng(lat, lng);
                _destinationName =
                    'Koordinat: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
              });
              _mapController.move(LatLng(lat, lng), 12);
              await _fetchRoute();
            },
            child: const Text('Tampilkan Rute'),
          ),
        ],
      ),
    );
  }

  // --- Fetch Route from OSRM ---
  Future<void> _fetchRoute() async {
    if (_destinationLocation == null) return;
    setState(() {
      _isLoading = true;
      _showRouteInfo = false;
    });

    final origin = _currentLocation;
    final dest = _destinationLocation!;

    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${origin.longitude},${origin.latitude};${dest.longitude},${dest.latitude}'
      '?overview=full&geometries=geojson&steps=true',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final routes = data['routes'] as List;
        if (routes.isEmpty) {
          _showSnackBar('Rute tidak ditemukan', Colors.orange);
          setState(() => _isLoading = false);
          return;
        }

        final route = routes[0];
        final geometry = route['geometry']['coordinates'] as List;
        final legs = route['legs'] as List;

        // Distance in km
        final distanceM = (route['distance'] as num).toDouble();
        final durationS = (route['duration'] as num).toDouble();
        final distanceKm = distanceM / 1000;
        final durationMin = durationS / 60;
        final speedKmh = distanceKm / (durationMin / 60);

        // Waypoints count
        int waypoints = 0;
        for (final leg in legs) {
          waypoints += (leg['steps'] as List).length;
        }

        final points = geometry
            .map((c) => LatLng(c[1].toDouble(), c[0].toDouble()))
            .toList();

        setState(() {
          _routePoints = points;
          _routeDistance = distanceKm;
          _routeDuration = durationMin;
          _routeSpeed = speedKmh;
          _routeWaypoints = waypoints;
          _showRouteInfo = true;
          _isLoading = false;
        });

        // Fit bounds
        if (points.isNotEmpty) {
          final bounds = LatLngBounds.fromPoints(points);
          _mapController.fitCamera(
            CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(60)),
          );
        }
      } else {
        _showSnackBar('Gagal mendapatkan rute', Colors.red);
        setState(() => _isLoading = false);
      }
    } on TimeoutException {
      _showSnackBar('Timeout! Koneksi terlalu lambat, coba lagi.', Colors.red);
      setState(() => _isLoading = false);
    } catch (e) {
      _showSnackBar('Error koneksi: $e', Colors.red);
      setState(() => _isLoading = false);
    }
  }

  // --- Clear Route ---
  void _clearRoute() {
    setState(() {
      _destinationLocation = null;
      _routePoints = [];
      _showRouteInfo = false;
      _destinationName = '';
      _routeDistance = null;
      _routeDuration = null;
      _routeSpeed = null;
      _routeWaypoints = 0;
    });
    _searchController.clear();
    _mapController.move(_currentLocation, 11);
  }

  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        title: const Text(
          'Pertemuan 14 - Navigasi OpenStreetMap',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.gps_fixed),
            tooltip: 'Ke Lokasi Saya',
            onPressed: () {
              _mapController.move(_currentLocation, 12);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // --- Route Info Panel ---
          if (_showRouteInfo) _buildRouteInfoPanel(),

          // --- Map ---
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentLocation,
                    initialZoom: 11.0,
                    minZoom: 4,
                    maxZoom: 18,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.hasnan.flutter',
                      maxZoom: 18,
                    ),
                    // Route Polyline
                    if (_routePoints.isNotEmpty)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: _routePoints,
                            color: const Color(0xFF1565C0),
                            strokeWidth: 5.0,
                          ),
                        ],
                      ),
                    // Markers
                    MarkerLayer(
                      markers: [
                        // Current location marker (blue)
                        Marker(
                          point: _currentLocation,
                          width: 48,
                          height: 48,
                          child: _buildCurrentLocationMarker(),
                        ),
                        // Destination marker (red)
                        if (_destinationLocation != null)
                          Marker(
                            point: _destinationLocation!,
                            width: 48,
                            height: 48,
                            child: _buildDestinationMarker(),
                          ),
                      ],
                    ),
                  ],
                ),

                // Back button overlay (top-left)
                Positioned(
                  top: 10,
                  left: 10,
                  child: _buildMapOverlayButton(
                    icon: Icons.arrow_back,
                    label: 'Back',
                    onTap: () => Navigator.pop(context),
                  ),
                ),

                // Locate me button (bottom-right)
                Positioned(
                  bottom: 20,
                  right: 16,
                  child: _buildCircleButton(
                    icon: Icons.gps_fixed,
                    color: Colors.white,
                    iconColor: const Color(0xFF4CAF50),
                    onTap: () => _mapController.move(_currentLocation, 12),
                  ),
                ),

                // Fullscreen hint (bottom-left) when route active
                if (_showRouteInfo)
                  Positioned(
                    bottom: 20,
                    left: 16,
                    child: _buildCircleButton(
                      icon: Icons.fullscreen,
                      color: Colors.white,
                      iconColor: Colors.blueGrey,
                      onTap: () {
                        if (_routePoints.isNotEmpty) {
                          final bounds = LatLngBounds.fromPoints(_routePoints);
                          _mapController.fitCamera(
                            CameraFit.bounds(
                              bounds: bounds,
                              padding: const EdgeInsets.all(60),
                            ),
                          );
                        }
                      },
                    ),
                  ),

                // Loading overlay
                if (_isLoading)
                  Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: const Center(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: Color(0xFF4CAF50),
                              ),
                              SizedBox(height: 12),
                              Text('Mencari rute...'),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // --- Bottom Action Buttons ---
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildRouteInfoPanel() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Destination title
          Text(
            'Tujuan: $_destinationName',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Stats row
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  icon: Icons.straighten,
                  iconColor: const Color(0xFF4CAF50),
                  value: '${_routeDistance?.toStringAsFixed(1) ?? '-'} km',
                  label: 'Jarak',
                ),
              ),
              Container(width: 1, height: 48, color: Colors.grey.shade200),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.timer,
                  iconColor: const Color(0xFF4CAF50),
                  value: '${_routeDuration?.toStringAsFixed(0) ?? '-'} menit',
                  label: 'Estimasi Waktu',
                ),
              ),
              Container(width: 1, height: 48, color: Colors.grey.shade200),
              Expanded(
                child: _buildStatItem(
                  icon: Icons.speed,
                  iconColor: const Color(0xFF4CAF50),
                  value: '${_routeSpeed?.toStringAsFixed(0) ?? '-'} km/jam',
                  label: 'Kecepatan',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Waypoints info
          Row(
            children: [
              const Icon(Icons.route, color: Color(0xFF4CAF50), size: 16),
              const SizedBox(width: 4),
              Text(
                'Rute via jalan ($_routeWaypoints titik)',
                style: const TextStyle(
                  color: Color(0xFF4CAF50),
                  fontSize: 12.5,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: Colors.grey.shade200, height: 1),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.black54),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        children: [
          // Cari Tempat
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9800),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.search, size: 18),
              label: const Text(
                'Cari Tempat',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onPressed: () => _showSearchDialog(),
            ),
          ),
          const SizedBox(width: 8),
          // Koordinat
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.location_on, size: 18),
              label: const Text(
                'Koordinat',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onPressed: _showCoordinateDialog,
            ),
          ),
          const SizedBox(width: 8),
          // Hapus
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF44336),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.close, size: 18),
              label: const Text(
                'Hapus',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              onPressed: _clearRoute,
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    _searchController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.search, color: Color(0xFFFF9800)),
            SizedBox(width: 8),
            Text('Cari Tempat'),
          ],
        ),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Masukkan nama tempat...',
            prefixIcon: const Icon(Icons.place),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onSubmitted: (val) {
            Navigator.pop(ctx);
            _searchPlace(val);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF9800),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              final query = _searchController.text;
              Navigator.pop(ctx);
              _searchPlace(query);
            },
            child: const Text('Cari'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapOverlayButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.black87),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }

  Widget _buildCurrentLocationMarker() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF1565C0).withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: const Color(0xFF1976D2),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1976D2).withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.navigation, color: Colors.white, size: 14),
        ),
      ),
    );
  }

  Widget _buildDestinationMarker() {
    return const Column(
      children: [
        Icon(
          Icons.location_pin,
          color: Color(0xFFE53935),
          size: 42,
          shadows: [
            Shadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
      ],
    );
  }
}
