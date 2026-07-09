import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../utils/hex_utils.dart';

const Color kBackgroundColor = Color(0xFF070B13);
const Color kNeonBlue = Color(0xFF00D4FF);
const Color kWhite = Color(0xFFFFFFFF);
const Color kLightGray = Color(0xFFB0BEC5);

class WarMapScreen extends StatefulWidget {
  const WarMapScreen({super.key});

  @override
  State<WarMapScreen> createState() => _WarMapScreenState();
}

class _WarMapScreenState extends State<WarMapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentPosition;

  final Set<Polygon> _territories = {};
  String _selectedTerritoryName = "Nenhum território selecionado";

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) return;

    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
    );

    setState(() {
      _currentPosition = LatLng(pos.latitude, pos.longitude);
    });

    await _generateHexGrid();

    if (_mapController != null && _currentPosition != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition!, 17),
      );
    }
  }

  Future<void> _generateHexGrid() async {
    if (_currentPosition == null) return;

    const double radius = 200; // 200m por hexágono
    final LatLng center = _currentPosition!;

    _territories.clear();

    // Hexágono central
    _territories.add(
      _createHex(
        center: center,
        id: "hex_center",
      ),
    );

    // 6 vizinhos ao redor (raio ~1.75x)
    for (int i = 0; i < 6; i++) {
      double angle = (pi / 3) * i;
      double distMeters = radius * 1.75;

      double dx = HexUtils.metersToDegrees(distMeters) * cos(angle);
      double dy = HexUtils.metersToDegrees(distMeters) * sin(angle);

      LatLng neighborCenter = LatLng(center.latitude + dy, center.longitude + dx);

      _territories.add(
        _createHex(
          center: neighborCenter,
          id: "hex_$i",
        ),
      );
    }

    setState(() {});
  }

  Polygon _createHex({
    required LatLng center,
    required String id,
  }) {
    final List<LatLng> points = HexUtils.generateHexagon(center, 200);

    return Polygon(
      polygonId: PolygonId(id),
      points: points,
      fillColor: Colors.blueAccent.withOpacity(0.25),
      strokeColor: Colors.blueAccent,
      strokeWidth: 2,
      consumeTapEvents: true,
      onTap: () async {
        String name = await _getLocationName(center);
        setState(() {
          _selectedTerritoryName = name;
        });
      },
    );
  }

  Future<String> _getLocationName(LatLng center) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        center.latitude,
        center.longitude,
      );

      final p = placemarks.first;

      String street = p.street ?? "";
      String neighborhood = p.subLocality ?? "";
      int sector =
          (center.latitude * center.longitude * 100000).abs().toInt() % 10 + 1;

      if (street.isNotEmpty) {
        return "$street — Setor $sector";
      }

      if (neighborhood.isNotEmpty) {
        return "$neighborhood — Setor $sector";
      }

      return "Território — Setor $sector";
    } catch (e) {
      return "Território Desconhecido";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            _currentPosition == null
                ? const Center(
                    child: CircularProgressIndicator(color: kNeonBlue),
                  )
                : GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _currentPosition!,
                      zoom: 17,
                    ),
                    onMapCreated: (controller) {
                      _mapController = controller;
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    zoomControlsEnabled: false,
                    polygons: _territories,
                  ),

            Positioned(
              top: 20,
              left: 20,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: kNeonBlue),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    "WAR MAP",
                    style: TextStyle(
                      color: kWhite,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Mapa de Guerra Ativo",
                      style: TextStyle(
                        color: kWhite,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Território selecionado:",
                      style: TextStyle(
                        color: kLightGray,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedTerritoryName,
                      style: const TextStyle(
                        color: kWhite,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Toque em um hexágono para ver o nome baseado na localização.\nPróxima fase: domínio, XP e guerra real.",
                      style: TextStyle(
                        color: kLightGray,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
